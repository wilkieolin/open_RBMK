# Card #30: why does a package Newton converge where the hand-written one stalls?  On each saved
# failing step (its own dt), plain Newton (NonlinearSolve.NewtonRaphson, no line search) with
# different Jacobians, to separate the three things the hand-written solver does differently:
#   Jacobian completeness  dense FD (every column) vs the hand-written's band (cells j-1, j, j+1)
#   FD increment           FiniteDiff's default (sqrt(eps) relative) vs the hand-written's del(i)
#                          (1e-6 relative on h and G, 10 Pa on p)
#   globalisation          full steps vs backtracking (BackTracking on 0.5|r|_2^2) / trust region
# plus the roots found: admissibility, |r| re-evaluated, the flow profile, and whether Newton from
# the hand-written solver's final iterate reaches the same root.
#   julia --project=test/nls_env -t 1 test/nls_env/nls_ablation.jl <outdir>
include(joinpath(@__DIR__, "nls_common.jl"))
using NonlinearSolve, LineSearch, ADTypes, SparseMatrixColorings, SparseArrays

outdir = ARGS[1]; mkpath(outdir)
const FD = AutoFiniteDiff()
io = open(joinpath(outdir, "ablation.txt"), "w")
pr(a...) = (print(io, a...); print(a...); flush(io))

function solve_with(P, alg, x0; jac=nothing, proto=nothing, maxiters=200)
    f!, cnt = residual_fn(P)
    jac === nothing || (jac = jac(cnt))
    nf = jac === nothing ? (proto === nothing ? NonlinearFunction(f!) : NonlinearFunction(f!; jac_prototype=proto)) :
                           NonlinearFunction(f!; jac=jac)
    t = @elapsed sol = try
        solve(NonlinearProblem(nf, copy(x0), nothing), alg; abstol=P.tol, reltol=0.0, maxiters,
              termination_condition=AbsNormTerminationMode(Base.Fix1(maximum, abs)))
    catch e
        e
    end
    sol isa Exception && return (; err=first(sprint(showerror, sol), 200), nf=cnt[], t)
    r = evalF(P, sol.u)
    (; err=nothing, retcode=string(sol.retcode), u=copy(sol.u), r, nr=norm(r, Inf), acc=accept(P, r),
     nsteps=sol.stats.nsteps, njacs=sol.stats.njacs, nf=cnt[], t)
end

NR = NewtonRaphson(; autodiff=FD)
NRBT = NewtonRaphson(; linesearch=BackTracking(; autodiff=FD), autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD)
TR = TrustRegion(; autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD)

# warm-up
let d = deserialize(DUMPS[1][2]); P = problem(step(d; dt=d.dt * 0.001))
    solve_with(P, NR, P.x0; maxiters=2); solve_with(P, NR, P.x0; proto=bandproto(P), maxiters=2)
    solve_with(P, NR, P.x0; jac=(c -> hw_jac(P; band=true, cnt=c)), maxiters=2)
    solve_with(P, NRBT, P.x0; proto=bandproto(P), maxiters=2); solve_with(P, TR, P.x0; proto=bandproto(P), maxiters=2)
end

roots = Dict{String,Any}()
for (lbl, f) in DUMPS
    d = deserialize(f); S = step(d); P = problem(S)
    res, st, _ = handwritten(S)
    xh = st[:x]
    pr(@sprintf("\n== %s  dt %.0e s (hand-written: %s at |r| %.3e)\n", lbl, S.dt, res isa COLFAILURE ? "fails" : "converges",
                norm(evalF(P, xh), Inf)))
    pr(@sprintf("  %-58s %-9s %-5s %-5s %10s %5s %5s %7s %7s\n", "variant", "retcode", "tight", "floor", "|r|_inf", "iters", "jacs", "F evals", "wall s"))
    variants = [
        ("NR, dense FD (default increment), from x0", NR, P.x0, nothing, nothing),
        ("NR, banded FD (default increment, coloured), from x0", NR, P.x0, nothing, bandproto(P)),
        ("NR, dense FD (hand-written increments), from x0", NR, P.x0, (c -> hw_jac(P; band=false, cnt=c)), nothing),
        ("NR, banded FD (hand-written increments), from x0", NR, P.x0, (c -> hw_jac(P; band=true, cnt=c)), nothing),
        ("NR, hand-written coloured Jacobian (replica), from x0", NR, P.x0, (c -> hw_jac_col(P; cnt=c)), nothing),
        ("NR+BackTracking, banded FD (coloured), from x0", NRBT, P.x0, nothing, bandproto(P)),
        ("TrustRegion, banded FD (coloured), from x0", TR, P.x0, nothing, bandproto(P)),
        ("NR, dense FD, from the hand-written final iterate", NR, xh, nothing, nothing),
    ]
    sols = Dict{String,Any}()
    for (name, alg, x0, jac, proto) in variants
        o = solve_with(P, alg, x0; jac, proto)
        if o.err !== nothing
            pr(@sprintf("  %-58s ERROR (%d F evals): %s\n", name, o.nf, o.err)); continue
        end
        pr(@sprintf("  %-58s %-9s %-5s %-5s %10.3e %5d %5d %7d %7.2f\n", name, first(o.retcode, 9), o.acc.tight, o.acc.floor,
                    o.nr, o.nsteps, o.njacs, o.nf, o.t))
        o.acc.floor && (sols[name] = o.u)
    end
    # the roots: one or several?
    names = collect(keys(sols))
    if !isempty(names)
        u1 = sols[names[1]]
        for nm in names[2:end]
            a = hpg(P, u1); b = hpg(P, sols[nm])
            pr(@sprintf("  root of '%s' vs '%s': max|dh| %.2e, |dp| %.2e, |dG| %.2e\n", names[1], nm,
                        maximum(abs, a.h .- b.h), maximum(abs, a.p .- b.p), maximum(abs, a.G .- b.G)))
        end
        a = hpg(P, u1); h0 = hpg(P, xh)
        evalF(P, u1)
        pr(@sprintf("  root: Gin %.1f, top-face G %.1f .. %.1f (reversed faces: %d), h %.0f .. %.0f J/kg, eps %.3f .. %.3f; vs the hand-written final iterate: max|dh| %.2e J/kg, |dG| %.2e kg/m2s\n",
                    u1[1], extrema(a.G)..., count(<(0.0), a.G), extrema(a.h)..., extrema([c.eps for c in P.ces])...,
                    maximum(abs, a.h .- h0.h), maximum(abs, a.G .- h0.G)))
        pr("  G (root):  ", join([@sprintf("%.0f", g) for g in a.G], " "), "\n")
        pr("  G (hw fin):", join([@sprintf("%.0f", g) for g in h0.G], " "), "\n")
        roots[lbl] = (; u=u1, xh, sols)
    end
end
close(io)
serialize(joinpath(outdir, "roots.jls"), roots)
