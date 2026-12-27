# LOOP_PSPEED=<variant> (card #50): the run-down pumps' speed history prescribed from [ACC] Fig. 15
# (MCP-13's motor speed, sources/derived/acc_fig15_rundown_speed.csv: nom, trace, lo, hi) instead of
# infer_rundown's fit to the DREG flows.  Used by b4_coupled.jl (B4_TH=loop) and b3b_loop_core.jl;
# unset, neither changes (this file is then not in the loop pre-run's cache key).
const PSPEED_FILE = joinpath(@__DIR__, "..", "..", "..", "sources", "derived", "acc_fig15_rundown_speed.csv")

"""Relative speed a(t) (t s after 01:23:04) of the run-down pumps for a variant of the Fig. 15
table: piecewise linear between its knots, held at the end values outside them.  Returns
(a, knots)."""
function fig15_speed(variant::AbstractString)
    pts = Tuple{Float64,Float64}[]
    for l in eachline(PSPEED_FILE)
        (startswith(l, "#") || startswith(l, "variant") || isempty(strip(l))) && continue
        v, t, _, a = split(l, ",")
        v == variant && push!(pts, (parse(Float64, t), parse(Float64, a)))
    end
    isempty(pts) && error("LOOP_PSPEED=$variant: no such variant in $PSPEED_FILE")
    sort!(pts)
    function a(t)
        t <= pts[1][1] && return pts[1][2]
        t >= pts[end][1] && return pts[end][2]
        k = findlast(x -> x[1] <= t, pts); (t0, a0), (t1, a1) = pts[k], pts[k+1]
        a0 + (a1 - a0) * (t - t0) / (t1 - t0)
    end
    a, pts
end

"""What the prescribed speed adds to the loop pre-run's cache key (empty when unset)."""
pspeed_key(variant) = isempty(variant) ? "" :
    "pspeed=" * variant * read(PSPEED_FILE, String) * read(joinpath(@__DIR__, "pump_speed.jl"), String)
