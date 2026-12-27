# Where the CPU kinetics step (DualKinetics.dual_kin_step!, b4_coupled.jl's B4_KIN=cpu) spends its
# time, on a deck's t = 0 state with the rods moving as in the AZ-5 transient (no TH feedback: the
# fuel map stays at DONJON's t = 0).  Per step: the cross-section build (element_base, problem_at,
# dual_kin_xs, as b4_coupled.jl's "build"), then dual_kin_step!'s own split -- setup (the two
# sparse Cholesky factorisations of A M and the explicit half), amg (the smoothed-aggregation
# hierarchies, rebuilt every 20 steps), solve (FGMRES with the AMG-CG block preconditioner).
#
#   julia --project=. -t <n> test/kin_cpu_bench.jl <stem> <t=0 dump dir> [nsteps] [blas threads]
using RBMKCore.XS, RBMKCore.CoreModel, RBMKCore.Diffusion, RBMKCore.Mixed, RBMKCore.DualKinetics, RBMKCore.LcmAscii
using Printf, HDF5, LinearAlgebra, SparseArrays

const ROOT = joinpath(@__DIR__, "..", "..", "..")
const LAMBDA = [1.333600E-02, 3.273900E-02, 1.207800E-01, 3.027800E-01, 8.494900E-01, 2.853000E+00]
stem = ARGS[1]; dumpdir = ARGS[2]; nsteps = parse(Int, get(ARGS, 3, "25"))
length(ARGS) >= 4 && BLAS.set_num_threads(parse(Int, ARGS[4]))
@printf("julia threads %d, BLAS threads %d (%s)\n", Threads.nthreads(), BLAS.get_num_threads(), BLAS.get_config())
deckpath = joinpath(ROOT, "decks", "Donjon", "data", stem * ".don")
d = read_deck(deckpath); haskey(d.fuelstate, "TG") || (d.fuelstate["TG"] = 750.0)
xsf = joinpath(ROOT, "tierb", "xs", occursin("vB65c86e", stem) ? "tierb_xs_af4c362b.h5" : "tierb_xs_664b244a.h5")
ncrclamp = true                                   # as B4_CLAMP=1
fuel = load_fuel(xsf); ref = load_ref(xsf)
mesh = Mesh(d.nx, d.ny, d.nz, diff(d.meshx), diff(d.meshy), diff(d.meshz), [m > 0 ? e : 0 for (e, m) in enumerate(d.mix)])
rf = lcm_read(joinpath(dumpdir, "fmap0.asc")); par = lcm_params(rf)
tf = copy(par["T-FUEL"]); dca = copy(par["D-COOL"])
function problem_at(base, shift)                  # as b4_coupled.jl
    r = apply_rods(base, d, ref, rod_boxes(d; shift))
    p = build_dual(mesh, r.ntot, 1 ./ r.invd, r.scat, base.fiss, r.hfac)
    cells = p.cell; vol = p.vol
    ng, nd, ni = 2, length(LAMBDA), size(base.nud, 4)
    Pd = [vol .* base.nud[cells, g, dd, i] for g in 1:ng, dd in 1:nd, i in 1:ni]
    chid = [base.chid[cells, g, dd, i] for g in 1:ng, dd in 1:nd, i in 1:ni]
    Fd = [sum(chid[g, dd, i] .* Pd[gp, dd, i] for i in 1:ni) for g in 1:ng, gp in 1:ng, dd in 1:nd]
    p, Fd, Pd, chid, base.overv[cells, :]
end
base = element_base(d, fuel, ref; tf, dca, clamp=ncrclamp)
p0, Fd0, Pd0, chid0, ov0 = problem_at(base, Dict{Int,Float64}())
@printf("cells %d, faces %d, nnz K %d, nnz A M %d\n", length(p0.cell), size(p0.K[1], 1), nnz(p0.K[1]),
        nnz(p0.K[1] - p0.Dp' * spdiagm(0 => 1 ./ p0.R[1]) * p0.Dp))
key = string(hash((p0.K, p0.R, p0.S, p0.F)); base=16)
cache = joinpath(ROOT, "tierb", "xs", "cache", "dual_k_" * key * "_w.h5")
isfile(cache) || (cache = replace(cache, "_w.h5" => "_wcpu.h5"))
k0, phi = h5open(h -> (read(h["k"]), [read(h["phi$g"]) for g in 1:2]), cache)
println("eigenpair ", basename(cache))
x0 = dual_kin_xs(p0, Fd0, Pd0, chid0, ov0, k0); s = dual_kin_init(x0, phi, LAMBDA, k0)
movers = vcat(get(d.groups, 1, Int[]), get(d.groups, 2, Int[]))
kc = DualStepCache(); tim = NamedTuple[]
for n in 1:nsteps
    tt = n * 0.01
    tb = @elapsed begin
        b = element_base(d, fuel, ref; tf, dca, clamp=ncrclamp)
        p, Fd, Pd, chid, ov = problem_at(b, Dict(id => 40.0 * tt for id in movers))
        x = dual_kin_xs(p, Fd, Pd, chid, ov, k0)
    end
    tchol = @elapsed [cholesky(Symmetric(A)) for A in x.AM]
    tk = @elapsed (nit = dual_kin_step!(s, x, LAMBDA, 0.01; cache=kc, timing=tim))
    @printf("step %3d build %.2f  kin %.2f (setup %.2f [chol alone %.2f] amg %.2f solve %.2f, %d fgmres)\n",
            n, tb, tk, tim[end].setup, tchol, tim[end].amg, tim[end].solve, nit)
end
