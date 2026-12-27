# Card #30: residual line scans (jump / kink detection and the regime switches across them),
# shared by nls_scan.jl and nls_path.jl.  `pr` must be defined by the includer.
include(joinpath(@__DIR__, "nls_common.jl"))
using Statistics
const Ch = RBMKCore.Channel

function regime(P, x)
    r = evalF(P, x)
    ok = all(isfinite, r)
    G = [x[1]; [x[P.ix(j, 3)] for j in 1:P.N]]            # G[1] = Gin, G[j+1] = top face of cell j
    drift = zeros(Bool, P.N); kwa = zeros(Int, P.N); boil = zeros(Bool, P.N)
    for j in 1:P.N
        p = x[P.ix(j, 2)]
        ts = Ch.tsat(p); L = Ch.prop_Tx(ts, 0.0); V = Ch.prop_Tx(ts, 1.0)
        pr_ = p / 1e6; sig = -7.2391e-6 * pr_^3 + 2.8345e-4 * pr_^2 - 5.1566e-3 * pr_ + 4.2324e-2
        vgj = 1.18 * ((sig * 9.81 * (L.rho - V.rho)) / L.rho^2)^0.25
        drift[j] = abs(G[j+1]) < L.rho * vgj               # floor active (approximate: saturated rhol)
        if ok
            kwa[j] = P.ces[j].kwa; boil[j] = P.ces[j].xfl > 0.0
        end
    end
    (; r, ok, sgn=G .>= 0.0, drift, kwa, boil)
end

function describe_switch(P, a, b)
    s = String[]
    a.ok != b.ok && push!(s, "admissible $(a.ok)->$(b.ok)")
    for i in findall(a.sgn .!= b.sgn); push!(s, i == 1 ? "sign(Gin)" : "sign(G top of cell $(P.kmin + i - 2))"); end
    for j in findall(a.drift .!= b.drift); push!(s, "drift floor cell $(P.kmin + j - 1)"); end
    if a.ok && b.ok
        for j in findall(a.kwa .!= b.kwa); push!(s, "kwa cell $(P.kmin + j - 1) $(a.kwa[j])->$(b.kwa[j])"); end
        for j in findall(a.boil .!= b.boil); push!(s, "x>0 cell $(P.kmin + j - 1)"); end
    end
    isempty(s) ? "no listed switch" : join(s, ", ")
end

rowname(P, i) = i == 1 ? "Gin row" : i == P.n ? "p closure row" :
                "cell $(P.kmin + (i - 2) ÷ 3) $(("mass", "energy", "pressure")[(i - 2) % 3 + 1])"

function scan_line(P, x0, dx, lams, tag)
    R = zeros(P.n, length(lams)); okv = trues(length(lams))
    for (k, l) in enumerate(lams)
        r = evalF(P, x0 .+ l .* dx); R[:, k] = r; okv[k] = all(isfinite, r)
    end
    nr = [okv[k] ? norm(R[:, k], Inf) : NaN for k in eachindex(lams)]
    kmin_ = argmin(replace(nr, NaN => Inf))
    pr(@sprintf("  [%s] %d points, lam %.3f..%.3f: inadmissible at %d points; |r|_inf: at lam=%.3f %.3e, at lam=%.3f %.3e, min %.3e at lam=%.4f\n",
                tag, length(lams), first(lams), last(lams), count(!, okv), lams[1], nr[1], lams[end], nr[end], nr[kmin_], lams[kmin_]))
    # jumps: per component, first differences far above the component's own median
    cand = Tuple{Float64,Int,Int}[]
    for i in 1:P.n
        d = [okv[k] && okv[k+1] ? abs(R[i, k+1] - R[i, k]) : NaN for k in 1:length(lams)-1]
        dd = filter(isfinite, d); isempty(dd) && continue
        med = median(dd)
        for k in eachindex(d)
            isfinite(d[k]) && d[k] > max(50 * med, 1e-7) && push!(cand, (d[k], i, k))
        end
    end
    sort!(cand; rev=true)
    njump = 0; seen = Set{Int}()
    for (dk, i, k) in cand
        k in seen && continue
        push!(seen, k)
        # bisect the interval towards the larger change of component i
        a, b = lams[k], lams[k+1]
        ra = R[i, k]; rb = R[i, k+1]
        for _ in 1:40
            m = 0.5 * (a + b); rm = evalF(P, x0 .+ m .* dx)[i]
            isfinite(rm) || break
            abs(rm - ra) > abs(rb - rm) ? (b = m; rb = rm) : (a = m; ra = rm)
        end
        jump = abs(rb - ra)
        kind = jump > 0.5 * dk ? "JUMP" : "steep (shrinks to $(round(jump; sigdigits=2)) on bisection)"
        sa = regime(P, x0 .+ a .* dx); sb = regime(P, x0 .+ b .* dx)
        pr(@sprintf("    %s at lam %.10f (width %.1e): %s, |dr| %.3e (largest component); switches: %s\n", kind, a, b - a,
                    rowname(P, i), jump, describe_switch(P, sa, sb)))
        if kind == "JUMP" && sa.ok && sb.ok
            big = sortperm(abs.(sb.r .- sa.r); rev=true)[1:3]
            pr("      largest component jumps: ", join([@sprintf("%s %.2e", rowname(P, j), sb.r[j] - sa.r[j]) for j in big], "; "), "\n")
        end
        njump += 1
        njump >= 16 && break
    end
    njump == 0 && pr("    no jump candidates (every first difference within 50x its component's median)\n")
    # kinks in |r|_inf's dominant component: second differences
    i = argmax(abs.(R[:, kmin_]))
    d2 = [all(okv[k-1:k+1]) ? abs(R[i, k+1] - 2R[i, k] + R[i, k-1]) : NaN for k in 2:length(lams)-1]
    dd = filter(isfinite, d2)
    if !isempty(dd)
        km = argmax(replace(d2, NaN => -1.0)) + 1
        pr(@sprintf("    dominant component at the minimum: %s; its largest 2nd difference %.2e (median %.2e) at lam %.4f, switches there: %s\n",
                    rowname(P, i), maximum(dd), median(dd), lams[km],
                    describe_switch(P, regime(P, x0 .+ lams[km-1] .* dx), regime(P, x0 .+ lams[km+1] .* dx))))
    end
    (; lams, R, okv, nr)
end

