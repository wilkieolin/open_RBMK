# Fuel and cladding state against failure criteria (PROGRESS (47)), per step of a coupled run.
#   fuel enthalpy  H(T) = int_298^T cp dT with THM's own UO2 cp (Channel.thmccd: the model's
#                  temperatures and this enthalpy are consistent), pellet-averaged over the
#                  equal-area rings, per axial cell (bundle-average; the OpenMC pin peaking
#                  1.02-1.05 is NOT applied here; see fuel_hot below).  All thresholds are peak radial-average enthalpy:
#     120 cal/g  dispersal of irradiated fuel by PCMI failure, burnup > 40 MWd/kgU, not VVER-type
#                Zr-Nb ([NEA10] Ch. 7; a lower bound only: Unit 4 averaged ~10 MWd/kgU)
#     160        Zr-1%Nb cladding ballooning failure, lower boundary, fresh and irradiated, pulse
#                widths to 950 ms, no pulse-width effect ([HOZ] Sec. 2.3, IGR/BIGR/GIDRA)
#     193        Vitanza/KAERI correlations at 10 MWd/kgU, 10 um oxide ([HOZ] eqs 4, 5)
#     220        "begin to disintegrate" (INSAG-7 p. 67, NSRR fresh fuel)
#     240, 270   fresh-rod fragmentation, 1005-1130 J/g; IGR VVER: clad failure = fragmentation
#                at 1130 ([NEA10] Table 12)
#     285, 325   molten-fuel expulsion, violent FCI and pressure pulses, 1190-1360 J/g ([NEA10]
#                Sec. 7.1.2; INSAG-7: 285 "rupture", 320 "explode and disperse")
#   cladding       max over the cladding nodes; 700 C (operational mechanical integrity) and
#                  1200 C (design-basis limit), TECDOC-722 Table 1 (Smolensk-3)
#   mass           nfuel x pi rc^2 x hz x (1 - poros) 10970 kg/m3 (= 10420; [ALM98] 10400)
const CALG = 4184.0
const H_THR = (120.0, 160.0, 193.0, 220.0, 240.0, 270.0, 285.0, 325.0)   # cal/g
const TCLAD_THR = (700.0 + 273.15, 1200.0 + 273.15)        # K
_fuo2(T) = 193.238T + 325.7294T^2 / 2000 - 312.0042T^3 / 3e6 + 116.8224T^4 / 4e9 - 9.7535T^5 / 5e12 + 2.6441e6 / T
h_uo2(T) = _fuo2(T) - _fuo2(298.15)                        # J/kg

"""items: an iterable of (geometry, column state, fuel planes).  Returns a NamedTuple."""
function fuel_diag(items; poros=0.05)
    Tcl = 0.0; Hmax = 0.0; mtot = 0.0
    mH = zeros(length(H_THR)); mT = zeros(length(TCLAD_THR))
    ndry = 0; mdry = 0.0                                   # past CHF (kwa 4 transition, 5 film; ThmOpts.postchf)
    for (g, s, planes) in items
        nfd = g.nfd; nd = g.ndtot; rc = g.rad[nfd]
        for k in planes
            m = g.fnfu * pi * rc^2 * g.hz[k] * (1 - poros) * 10970.0
            hs = [h_uo2(s.temps[i, k]) for i in 1:nfd]
            h = sum(0.5 * (hs[i] + hs[i+1]) for i in 1:nfd-1) / (nfd - 1)      # equal-area rings
            tc = maximum(s.temps[i, k] for i in nfd+1:nd)
            mtot += m; Hmax = max(Hmax, h); Tcl = max(Tcl, tc)
            for (j, thr) in enumerate(H_THR); h >= thr * CALG && (mH[j] += m); end
            for (j, thr) in enumerate(TCLAD_THR); tc >= thr && (mT[j] += m); end
            s.kwa[k] >= 4 && (ndry += 1; mdry += m)
        end
    end
    (; Tcl, Hmax=Hmax / CALG, mtot, mH, mT, ndry, mdry)
end
fuel_header() = "# t_s Tclad_max_C m_clad>700C_t m_clad>1200C_t Hmax_cal/g " *
                join(["m_H>$(Int(t))_t" for t in H_THR], " ") * " n_dry m_dry_t   (bundle-average enthalpy; total fuel mass in line 2; dry = past CHF)"
fuel_line(t, d) = @sprintf("%.4f %.1f %.4f %.4f %.2f ", t, d.Tcl - 273.15, d.mT[1] / 1e3, d.mT[2] / 1e3, d.Hmax) *
                  join([@sprintf("%.4f", m / 1e3) for m in d.mH], " ") * @sprintf(" %d %.4f", d.ndry, d.mdry / 1e3)

# ---------------------------------------------------------------- the hottest-rod basis (card #34)
# THM (and the Newton column) model a channel as ONE average rod, so `fuel_diag`'s enthalpy is a
# bundle average.  The criteria above are the peak radial-average enthalpy of a ROD.  The OpenMC
# rod-to-rod peaking (openmc/pin_peaking.json, PROGRESS (37)): the 12 outer rods carry
# f_out = (P_outer/12)/(P/18) of the bundle-average rod power, the 6 inner f_in = (18 - 12 f_out)/6,
# at burnup 0 and 10 MWd/kg x coolant density 0.72 and 0.15 g/cm3.  Here f is interpolated
# bilinearly in the node's burnup (BURN-INST, MWd/t / 1000) and its current coolant density
# (s.rho, the D-COOL the neutronics sees), held at the table's ends outside it (an ASSUMPTION:
# the table has no points beyond them; most of the core is 5-13.5 MWd/kg, density > 0.72 at inlet).
# Radial profile: the rod mesh already resolves the pellet's radial temperature profile (THMROD's
# nfd rings, its conduction and the fast-pulse heat storage); the reported quantity is that
# profile's radial (equal-area ring) average, as the criteria are defined.  What the mesh does not
# carry is the profile's SHAPE change from the rod-to-rod factor: the ring's enthalpy rise above
# the coolant is scaled by f, H_rod = H_c + f (H - H_c), H_c = H(T_coolant) -- exact for linear
# conduction in steady state and for adiabatic heating from a common start (an ASSUMPTION
# between them).  The upper estimate f H (the whole enthalpy scaled) is given as Hup.
# Masses are ring-resolved: a node's 12/18 outer-rod mass counts where its outer rod passes a
# threshold, its 6/18 inner-rod mass where the inner rod does.
const PINPEAK_FILE = joinpath(@__DIR__, "..", "..", "..", "openmc", "pin_peaking.json")
const PINPEAK = let txt = read(PINPEAK_FILE, String)
    tab = Dict{Tuple{Float64,Float64},Float64}()
    for m in eachmatch(r"\"case\":\s*\"bu([0-9.]+)_d([0-9.]+)\"[^}]*?\"f_out\":\s*([0-9.eE+-]+)", txt)
        tab[(parse(Float64, m.captures[1]), parse(Float64, m.captures[2]))] = parse(Float64, m.captures[3])
    end
    bus = sort(unique(first.(keys(tab)))); ds = sort(unique(last.(keys(tab))))
    @assert length(bus) == 2 && length(ds) == 2 && length(tab) == 4 "pin_peaking.json: expected a 2 x 2 table"
    (; bus, ds, tab)
end
const PINPEAK_NOTE = "hottest rod: OpenMC f_out(bu, D-COOL) from openmc/pin_peaking.json " *
    "($(join(["bu$(Int(k[1]))/d$(k[2]) $(round(v; digits=4))" for (k, v) in sort(collect(PINPEAK.tab))], ", "))), " *
    "bilinear, held at the table ends; H_rod = H_c + f (H - H_c), H_c = H(T_coolant); Hup = f_out H; masses ring-resolved " *
    "(12/18 outer at f_out, 6/18 inner at f_in = (18 - 12 f_out)/6); radial average of the rod mesh's own profile"
function f_out(bu_mwdkg, dca)
    (b0, b1), (d0, d1) = PINPEAK.bus, PINPEAK.ds
    u = clamp((bu_mwdkg - b0) / (b1 - b0), 0.0, 1.0); v = clamp((dca - d0) / (d1 - d0), 0.0, 1.0)
    t = PINPEAK.tab
    (1 - u) * (1 - v) * t[(b0, d0)] + u * (1 - v) * t[(b1, d0)] + (1 - u) * v * t[(b0, d1)] + u * v * t[(b1, d1)]
end

"""items: (geometry, column state, fuel planes, burnup per axial cell in MWd/t).  Returns a NamedTuple."""
function fuel_hot(items; poros=0.05)
    Hb = 0.0; Hrod = 0.0; Hup = 0.0; fmax = 0.0; mtot = 0.0
    mH = zeros(length(H_THR))
    for (g, s, planes, bu) in items
        nfd = g.nfd; rc = g.rad[nfd]
        for k in planes
            m = g.fnfu * pi * rc^2 * g.hz[k] * (1 - poros) * 10970.0
            hs = [h_uo2(s.temps[i, k]) for i in 1:nfd]
            h = sum(0.5 * (hs[i] + hs[i+1]) for i in 1:nfd-1) / (nfd - 1)      # as fuel_diag
            hc = h_uo2(s.tcool[k])
            fo = f_out(bu[k] / 1e3, s.rho[k] / 1e3); fi = (18 - 12fo) / 6
            ho = hc + fo * (h - hc); hi = hc + fi * (h - hc)
            mtot += m; Hb = max(Hb, h); Hup = max(Hup, fo * h)
            ho > Hrod && (Hrod = ho; fmax = fo)
            for (j, thr) in enumerate(H_THR)
                ho >= thr * CALG && (mH[j] += m * 12 / 18)
                hi >= thr * CALG && (mH[j] += m * 6 / 18)
            end
        end
    end
    (; Hb=Hb / CALG, Hrod=Hrod / CALG, Hup=Hup / CALG, fmax, mtot, mH)
end
fuel_hot_header() = "# t_s Hmax_bundle_cal/g Hmax_rod_cal/g f_out_there Hup_cal/g " *
                    join(["m_Hrod>$(Int(t))_t" for t in H_THR], " ") * "   (hottest-rod basis, card #34; see line 2)"
fuel_hot_line(t, d) = @sprintf("%.4f %.2f %.2f %.4f %.2f ", t, d.Hb, d.Hrod, d.fmax, d.Hup) *
                      join([@sprintf("%.4f", m / 1e3) for m in d.mH], " ")
