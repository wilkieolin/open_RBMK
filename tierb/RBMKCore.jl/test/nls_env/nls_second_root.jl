# Card #30: is a package method's floor-accepted but not tight point a second root?  Plain Newton
# (dense FD) from each such point of nls_solve.jl's failing-step runs; where it converges, compare
# the root with nls_ablation.jl's.
#   julia --project=test/nls_env -t 1 test/nls_env/nls_second_root.jl <solve outdir> <ablation outdir>
include(joinpath(@__DIR__, "nls_common.jl"))
using NonlinearSolve, ADTypes
res = deserialize(joinpath(ARGS[1], "results_all.jls")); roots = deserialize(joinpath(ARGS[2], "roots.jls"))
for (lbl, f) in DUMPS
    d = deserialize(f); P = problem(step(d))
    for ((l, fac, nm), v) in res
        (l == lbl && fac == 1.0 && nm != "hand" && v.err === nothing && all(isfinite, v.r) && v.acc.floor && !v.acc.tight) || continue
        f!, cnt = residual_fn(P)
        sol = solve(NonlinearProblem(NonlinearFunction(f!), copy(v.u), nothing), NewtonRaphson(; autodiff=AutoFiniteDiff());
                    abstol=P.tol, reltol=0.0, maxiters=100, termination_condition=AbsNormTerminationMode(Base.Fix1(maximum, abs)))
        r = evalF(P, sol.u); a = hpg(P, sol.u); b = hpg(P, roots[lbl].u); c = hpg(P, v.u)
        @printf("%s  %s point (|r| %.2e, reversed faces %d): Newton from it -> |r| %.2e in %d iterations, reversed faces %d; vs the NR root: max|dh| %.2e J/kg, |dG| %.2e kg/m2s\n",
                lbl, nm, v.nr, count(<(0.0), c.G), norm(r, Inf), sol.stats.nsteps, count(<(0.0), a.G),
                maximum(abs, a.h .- b.h), maximum(abs, a.G .- b.G))
        println("   G (point): ", join([@sprintf("%.0f", g) for g in c.G], " "))
        println("   G (after): ", join([@sprintf("%.0f", g) for g in a.G], " "))
    end
end
