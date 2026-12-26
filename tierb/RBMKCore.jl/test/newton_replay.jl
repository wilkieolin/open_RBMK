# Replay a failed B4_TH=newton channel step offline (card #30), from the b4_newton_colfail_*.jls
# that test/b4_coupled.jl writes when its fallback (no cache, then Loop.LOOSE) also fails.
#   julia --project=. test/newton_replay.jl <dump.jls>
# Tries the step as the driver did, then with Column.Lines.NEWTON_LOG on (sub-step messages), and
# reports where the residual stalls.  CPU only.
using RBMKCore, RBMKCore.Column, RBMKCore.Channel, Serialization, Printf
using RBMKCore.Column.Lines: col_step_newton_flux
const LN = RBMKCore.Column.Lines
d = deserialize(ARGS[1])
println("channel ", d.ich, "  dt ", d.dt, "  Gin ", d.Gin, "  tin ", d.tin, "\n  error: ", first(d.err.msg, 300))
cells = findall(!=(0.0), d.pow)
@printf("  power %.3f MW over %d cells (max %.3f MW/cell); old state: h %.0f-%.0f J/kg, eps %.3f-%.3f, Tfuel max %.1f K\n",
        sum(d.pow) / 1e6, length(cells), maximum(d.pow) / 1e6, extrema(d.s0.h[cells])..., extrema(d.s0.eps[cells])...,
        maximum(d.s0.tcomb[cells]))
LN.NEWTON_LOG[] = true
for (lbl, loose, dt) in (("as the driver (no cache, loose = Loop.LOOSE)", RBMKCore.Loop.LOOSE, d.dt),
                         ("loose 1e-2 (diagnostic only)", 1e-2, d.dt))
    println("\n== ", lbl)
    try
        s1 = col_step_newton_flux(d.g, d.o, d.s0, d.pow, d.burn, d.Gin, d.tin, dt; cache=nothing, loose)
        @printf("  converged: substeps %d, worst loose |r| so far %.2e\n", s1.substeps, LN.LOOSE_MAX[])
    catch e
        println("  failed: ", e isa RBMKCore.Column.ColFailure ? first(e.msg, 300) : e)
    end
end
