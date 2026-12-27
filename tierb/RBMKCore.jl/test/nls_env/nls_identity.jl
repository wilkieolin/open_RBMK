# Card #30: identity check of the additive `expose`/`stats` keywords in Column.Lines.col_step_newton1.
# Uses only the public col_step_newton_flux (unchanged signature), so it runs on the code before
# and after the change; writes every converged step's full ColState to <outdir>/<label>.jls and a
# text summary.  Run before and after the change and `cmp` the outputs.
#   julia --project=test/nls_env -t 1 test/nls_env/nls_identity.jl <outdir>
include(joinpath(@__DIR__, "nls_common.jl"))
outdir = ARGS[1]; mkpath(outdir)
io = open(joinpath(outdir, "summary.txt"), "w")
for (lbl, f) in DUMPS
    d = deserialize(f)
    cells = findall(!=(0.0), d.pow)
    @printf(io, "%s: ch %d dt %g Gin %.3f (old %.3f) ncells %d pow %.4f MW pout %.1f postchf %s\n", lbl, d.ich, d.dt,
            d.Gin, d.s0.Gin, length(cells), sum(d.pow) / 1e6, d.s0.pout, d.o.postchf)
    for fac in (1.0, 0.1, 0.01, 0.001)
        S = step(d; dt=d.dt * fac)
        res = try
            LN.col_step_newton_flux(S.g, S.o, S.s0, S.pow, S.burn, S.Gin, S.tin, S.dt; cache=nothing, depth=8)
        catch e
            e isa COLFAILURE || rethrow(); e
        end
        if res isa COLFAILURE
            @printf(io, "  dt x %g: FAIL %s\n", fac, first(res.msg, 120))
        else
            @printf(io, "  dt x %g: converged in %d iterations; h[cells] sum %.17g\n", fac, res.sweeps, sum(res.h[cells]))
            serialize(joinpath(outdir, "$(lbl)_dt$(fac).jls"),
                      [getfield(res, k) for k in fieldnames(typeof(res))])
        end
        flush(io)
    end
end
close(io)
print(read(joinpath(outdir, "summary.txt"), String))
