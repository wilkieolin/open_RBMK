# Card #30: where the roots are and what lies between the hand-written solver's stall and them.
#   julia --project=test/nls_env -t 1 test/nls_env/nls_path.jl <ablation outdir> <outdir> [npts]
# For each failing step with a root found by nls_ablation.jl (roots.jls):
#   1. the |r| history of plain Newton (dense FD) from the old state: |r|_inf per iteration, the
#      number of reversed faces and min G per iterate (NewtonRaphson re-run with maxiters = k);
#   2. Jacobians at the old state and at the hand-written final iterate: dense FD (FiniteDiff
#      default), the hand-written replica (coloured, its increments), the hand-written increments
#      one column at a time; max differences on the band, and the Newton steps they give;
#   3. the residual along the segments (hand-written final iterate -> root) and (old state ->
#      root), with jump / kink detection and the switches across each jump (nls_scanlib.jl).
using NonlinearSolve, ADTypes, FiniteDiff
abldir = ARGS[1]; outdir = ARGS[2]; mkpath(outdir)
npts = length(ARGS) > 2 ? parse(Int, ARGS[3]) : 4001
solvedir = length(ARGS) > 3 ? ARGS[4] : nothing     # nls_solve.jl's results_all.jls: the no-root cases
io = open(joinpath(outdir, "path.txt"), "w")
pr(a...) = (print(io, a...); print(a...); flush(io))
include(joinpath(@__DIR__, "nls_scanlib.jl"))

roots = deserialize(joinpath(abldir, "roots.jls"))
const FD = AutoFiniteDiff()

function nr_iterate(P, k)
    f!, _ = residual_fn(P)
    sol = solve(NonlinearProblem(NonlinearFunction(f!), copy(P.x0), nothing), NewtonRaphson(; autodiff=FD);
                abstol=P.tol, reltol=0.0, maxiters=k, termination_condition=AbsNormTerminationMode(Base.Fix1(maximum, abs)))
    sol.u
end

function dense_fd(P, x)
    f!, _ = residual_fn(P)
    J = zeros(P.n, P.n)
    FiniteDiff.finite_difference_jacobian!(J, (r, x) -> f!(r, x, nothing), x)
    J
end

"""A point where a package solver stalled with |r| > 0: is it a local minimum of |r|_2 (J'r = 0,
J nearly singular) or does it sit on a jump?"""
function analyse_stall(P, xb, xh, nm)
    rb = evalF(P, xb)
    Jd = dense_fd(P, xb); F = svd(Jd)
    pr(@sprintf("  stall point of %s: |r|_inf %.3e, |r|_2 %.3e; sigma_min(J) %.2e, sigma_max %.2e, |J'r|_inf %.2e\n",
                nm, norm(rb, Inf), norm(rb), F.S[end], F.S[1], norm(Jd' * rb, Inf)))
    big = sortperm(abs.(rb); rev=true)[1:4]
    pr("    largest rows there: ", join([@sprintf("%s %.2e", rowname(P, j), rb[j]) for j in big], "; "), "\n")
    sb = regime(P, xb)
    pr("    G there: ", join([@sprintf("%.0f", gg) for gg in hpg(P, xb).G], " "), "; drift floor active in cells ",
       string(P.kmin .+ findall(sb.drift) .- 1), "\n")
    scan_line(P, xh, xb .- xh, range(0.0, 1.0; length=npts), "hand-written final iterate (0) -> stall point (1)")
    for q in 0:1
        v = F.V[:, end-q]
        sc = 1e-3 / maximum(abs.(v) ./ (abs.(xb) .+ 1.0))
        scan_line(P, xb, sc .* v, range(-1.0, 1.0; length=801),
                  "stall point +- right singular vector $(P.n - q) (sigma $(round(F.S[end-q]; sigdigits=3)), max relative change 1e-3)")
    end
end

for (lbl, f) in DUMPS
    d = deserialize(f); S = step(d); P = problem(S)
    pr("\n== $lbl\n")
    xh = haskey(roots, lbl) ? roots[lbl].xh : handwritten(S)[2][:x]
    if solvedir !== nothing
        # the lowest-|r| point of the package runs that did NOT converge (TrustRegion / LM stalls)
        res = deserialize(joinpath(solvedir, "results_all.jls"))
        cands = [(k[3], v) for (k, v) in res if k[1] == lbl && k[2] == 1.0 && k[3] != "hand" && v.err === nothing &&
                 all(isfinite, v.r) && !v.acc.floor && !occursin("banded", k[3])]
        if !isempty(cands)
            nm, best = cands[argmin([v.nr for (_, v) in cands])]
            analyse_stall(P, best.u, xh, nm)
        end
    end
    if !haskey(roots, lbl)
        pr("  no root found by any variant in nls_ablation.jl\n"); continue
    end
    u = roots[lbl].u
    nrev(x) = count(<(0.0), hpg(P, x).G)
    # 1. plain Newton's path
    hist = String[]
    for k in 0:40
        xk = k == 0 ? copy(P.x0) : nr_iterate(P, k)
        rk = evalF(P, xk); nk = all(isfinite, rk) ? norm(rk, Inf) : NaN
        push!(hist, @sprintf("%d:%.1e(rev %d, Gmin %.0f)", k, nk, nrev(xk), minimum(hpg(P, xk).G)))
        nk < P.tol && break
    end
    pr("  plain Newton from the old state, |r|_inf per iterate: ", join(hist, " "), "\n")
    # 2. Jacobians
    for (tag, x) in (("old state", P.x0), ("hand-written final iterate", xh))
        Jd = dense_fd(P, x)
        Jc = zeros(P.n, P.n); hw_jac_col(P)(Jc, x, nothing)
        J1 = zeros(P.n, P.n); hw_jac(P; band=true)(J1, x, nothing)
        Jdb = copy(Jd)
        for i in 1:P.n, j in 1:P.n
            abs(blkof(P, i) - blkof(P, j)) <= 1 || (Jdb[i, j] = 0.0)
        end
        Jdb[P.n, :] .= 0.0; Jdb[P.n, P.ix(1, 2)] = 1.0 / P.sp
        r = evalF(P, x)
        step_of(J) = -(J \ r)
        sd = step_of(Jd); sc = step_of(Jc); s1 = step_of(J1)
        outb = maximum(abs(Jd[i, j]) for i in 1:P.n, j in 1:P.n if abs(blkof(P, i) - blkof(P, j)) > 1; init=0.0)
        pr(@sprintf("  Jacobians at the %s: max|J_dense| %.2e, largest out-of-band |J_dense| %.2e; on the band max|J_replica - J_dense| %.2e, max|J_1col - J_dense| %.2e, max|J_replica - J_1col| %.2e\n",
                    tag, maximum(abs, Jd), outb, maximum(abs, Jc .- Jdb), maximum(abs, J1 .- Jdb), maximum(abs, Jc .- J1)))
        rel(a, b) = norm(a .- b, Inf) / norm(b, Inf)
        pr(@sprintf("    Newton steps: |dx_replica - dx_dense|/|dx_dense| %.2e, |dx_1col - dx_dense|/|dx_dense| %.2e; |r| after a full step: dense %.2e, replica %.2e, 1col %.2e; cond(J_dense) %.1e\n",
                    rel(sc, sd), rel(s1, sd), norm(evalF(P, x .+ sd), Inf), norm(evalF(P, x .+ sc), Inf), norm(evalF(P, x .+ s1), Inf), cond(Jd)))
        sw = describe_switch(P, regime(P, x), regime(P, x .+ sd))
        pr("    switches crossed by the full dense Newton step: ", sw, "\n")
    end
    # 3. scans
    scan_line(P, xh, u .- xh, range(0.0, 1.0; length=npts), "hand-written final iterate (0) -> root (1)")
    scan_line(P, P.x0, u .- P.x0, range(0.0, 1.0; length=npts), "old state (0) -> root (1)")
end
close(io)
