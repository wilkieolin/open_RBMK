# Card #30: the residual along a line through the failing steps' iterates, independent of any solver.
#   julia --project=test/nls_env -t 1 test/nls_env/nls_scan.jl <outdir> [npts]
# For each saved failing step (its own dt): run the hand-written solver (1 level) with `stats`,
# then scan r(x + lam dx) along (a) its last Newton direction dx, lam in [0, 1], and (b) the
# segment between its two best accepted iterates (lam in [-0.25, 1.25]).  Each residual component
# is checked for jumps (a first difference far above the component's median that survives 40
# bisections, i.e. a discontinuity, not a steep slope) and kinks (a second-difference spike), and at
# each jump the regime switches that change across it are listed: the sign of a face flux (upwind
# switches hinflow / hout / hbin), the drift-flux floor branch max(|G|, rhol vgj) (patch 0015;
# rhol saturated, as hlavg = hlsat when x > 0), the wall regime kwa, x = 0 <-> x > 0, an
# inadmissible iterate.

outdir = ARGS[1]; mkpath(outdir)
npts = length(ARGS) > 1 ? parse(Int, ARGS[2]) : 2001
io = open(joinpath(outdir, "scan.txt"), "w")
pr(a...) = (print(io, a...); print(a...); flush(io))
include(joinpath(@__DIR__, "nls_scanlib.jl"))

out = Dict{String,Any}()
for (lbl, f) in DUMPS
    d = deserialize(f); S = step(d); P = problem(S)
    res, st, t = handwritten(S)
    hist = st[:hist]
    pr(@sprintf("\n== %s (dt %.0e s): hand-written %s, %d accepted iterates, |r| %s\n", lbl, S.dt,
                res isa COLFAILURE ? "FAILED" : "converged", length(hist) - 1,
                join([@sprintf("%.2e", h[2]) for h in hist], " ")))
    xb = st[:x]; rb = evalF(P, xb)
    big = sortperm(abs.(rb); rev=true)[1:4]
    pr("  largest residual rows at the final iterate: ", join([@sprintf("%s %.2e", rowname(P, j), rb[j]) for j in big], "; "), "\n")
    sb = regime(P, xb)
    G = [xb[1]; [xb[P.ix(j, 3)] for j in 1:P.N]]
    pr(@sprintf("  face fluxes (Gin, then top of each cell) min %.1f max %.1f; cells with drift floor active: %s; reversed faces: %s\n",
                minimum(G), maximum(G), string(P.kmin .+ findall(sb.drift) .- 1), string(findall(.!sb.sgn) .+ P.kmin .- 2)))
    o = Dict{String,Any}()
    if haskey(st, :dx)
        o["newton_dir"] = scan_line(P, xb, st[:dx], range(0.0, 1.0; length=npts), "last Newton direction")
    else
        pr("  (no line-search failure: no last direction recorded)\n")
    end
    srt = sort(hist; by=last)
    x1, x2 = srt[1][1], srt[2][1]
    pr(@sprintf("  two best iterates: |r| %.3e and %.3e, |x1-x2| scaled max %.2e\n", srt[1][2], srt[2][2],
                maximum(abs.(x1 .- x2) ./ (abs.(x1) .+ 1.0))))
    o["best_pair"] = scan_line(P, x1, x2 .- x1, range(-0.25, 1.25; length=npts), "two best iterates (x1 at 0, x2 at 1)")
    out[lbl] = o
end
close(io)
serialize(joinpath(outdir, "scan.jls"), out)
