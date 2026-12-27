# Card #30: the failing B4_TH=newton channel steps solved with NonlinearSolve.jl, against the
# hand-written solver on the same residual and the same initial iterate (the old state).
#   julia --project=test/nls_env -t 1 test/nls_env/nls_solve.jl <outdir> [fail|conv|all]
# fail: the four saved failing steps at their own dt (0.01 s).
# conv: the same inputs at dt x 0.01 and x 0.001 (1e-4 s, 1e-5 s), which the hand-written solver
#       converges without sub-stepping (nls_identity.jl), for the agreement check.
# No tolerance, closure or model setting is changed: abstol is the hand-written tol (1e-9 on the
# inf-norm of the residual as resid! scales it).
include(joinpath(@__DIR__, "nls_common.jl"))
using NonlinearSolve, LineSearch, ADTypes, SparseMatrixColorings, SparseArrays

outdir = ARGS[1]; mkpath(outdir)
mode = length(ARGS) > 1 ? ARGS[2] : "all"
const MAXIT = 200          # (hand-written: 40)
const FD = AutoFiniteDiff()

"""The hand-written band (cells j-1, j, j+1) as a jac_prototype: NonlinearSolve colours it
(SparseMatrixColorings) and differences coloured groups of columns."""
function bandproto(P)
    I, J = band_pattern(P)
    sparse(I, J, ones(length(I)), P.n, P.n)
end

algs(P) = [
    ("NewtonRaphson+BackTracking", NewtonRaphson(; linesearch=BackTracking(; autodiff=FD), autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD), false),
    ("NewtonRaphson (no LS)", NewtonRaphson(; autodiff=FD), false),
    ("TrustRegion", TrustRegion(; autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD), false),
    ("LevenbergMarquardt", LevenbergMarquardt(; autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD), false),
    ("NewtonRaphson+BT, banded FD", NewtonRaphson(; linesearch=BackTracking(; autodiff=FD), autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD), true),
    ("TrustRegion, banded FD", TrustRegion(; autodiff=FD, vjp_autodiff=FD, jvp_autodiff=FD), true),
]

function run_pkg(P, alg; maxiters=MAXIT, banded=false)
    f!, cnt = residual_fn(P)
    nf = banded ? NonlinearFunction(f!; jac_prototype=bandproto(P)) : NonlinearFunction(f!)
    prob = NonlinearProblem(nf, copy(P.x0), nothing)
    t = @elapsed sol = try
        solve(prob, alg; abstol=P.tol, reltol=0.0, maxiters,
              termination_condition=AbsNormTerminationMode(Base.Fix1(maximum, abs)))
    catch e
        e
    end
    sol isa Exception && return (; err=sprint(showerror, sol)[1:min(end, 200)], nf=cnt[], t)
    r = evalF(P, sol.u)                                # independent re-evaluation at the returned u
    (; err=nothing, retcode=string(sol.retcode), u=copy(sol.u), r, nr=norm(r, Inf), acc=accept(P, r),
     nsteps=sol.stats === nothing ? -1 : sol.stats.nsteps, njacs=sol.stats === nothing ? -1 : sol.stats.njacs,
     nf=cnt[], t)
end

cases = Tuple{String,String,Float64}[]
for (lbl, f) in DUMPS
    mode in ("fail", "all") && push!(cases, (lbl, f, 1.0))
    mode in ("conv", "all") && (push!(cases, (lbl, f, 0.01)); push!(cases, (lbl, f, 0.001)))
end

# warm-up (compilation out of the timings): every algorithm, 2 iterations, on the first case
let d = deserialize(cases[1][2]); P = problem(step(d; dt=d.dt * 0.001))
    for (_, a, b) in algs(P); run_pkg(P, a; maxiters=2, banded=b); end
    handwritten(step(d; dt=d.dt * 0.001))
end

io = open(joinpath(outdir, "results_$(mode).txt"), "w")
pr(a...) = (print(io, a...); print(a...); flush(io))
results = Dict{Any,Any}()
for (lbl, f, fac) in cases
    d = deserialize(f); S = step(d; dt=d.dt * fac); P = problem(S)
    pr(@sprintf("\n== %s  dt %.0e s  (n = %d unknowns, %d cells; |r(x0)| = %.3e)\n", lbl, S.dt, P.n, P.N, norm(P.r0, Inf)))
    pr(@sprintf("  %-30s %-8s %-6s %-6s %10s %6s %6s %7s %8s\n", "method", "retcode", "tight", "floor", "|r|_inf", "iters", "jacs", "F evals", "wall s"))
    res, st, t = handwritten(S)
    xh = res isa COLFAILURE ? st[:x] : st[:x]
    rh = evalF(P, xh); ah = accept(P, rh)
    best_h = minimum(last, st[:hist])
    pr(@sprintf("  %-30s %-8s %-6s %-6s %10.3e %6d %6d %7d %8.2f   %s\n", "hand-written (1 level)",
                res isa COLFAILURE ? "fail" : "ok", ah.tight, ah.floor, norm(rh, Inf), get(st, :its, 0), get(st, :nbuild, 0),
                get(st, :nres, 0), t, res isa COLFAILURE ? first(res.msg, 60) * " ...; best |r| $(round(best_h; sigdigits=3))" : ""))
    results[(lbl, fac, "hand")] = (; x=xh, r=rh, hist=st[:hist], dx=get(st, :dx, nothing), ok=!(res isa COLFAILURE))
    for (name, a, b) in algs(P)
        o = run_pkg(P, a; banded=b)
        if o.err !== nothing
            pr(@sprintf("  %-30s ERROR after %d F evals, %.1f s: %s\n", name, o.nf, o.t, o.err))
            continue
        end
        line = @sprintf("  %-30s %-8s %-6s %-6s %10.3e %6d %6d %7d %8.2f", name, first(o.retcode, 8), o.acc.tight, o.acc.floor,
                        o.nr, o.nsteps, o.njacs, o.nf, o.t)
        if res isa COLFAILURE || !all(isfinite, o.r)
            pr(line, "\n")
        else
            a1 = hpg(P, o.u); b1 = hpg(P, xh)
            pr(line, @sprintf("   max|dh| %.2e J/kg  max|dp| %.2e Pa  max|dG| %.2e kg/m2s\n",
                              maximum(abs, a1.h .- b1.h), maximum(abs, a1.p .- b1.p), maximum(abs, a1.G .- b1.G)))
        end
        results[(lbl, fac, name)] = o
    end
end
close(io)
serialize(joinpath(outdir, "results_$(mode).jls"), results)
