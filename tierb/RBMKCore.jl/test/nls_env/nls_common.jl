# Card #30 NonlinearSolve experiment: shared helpers (test/nls_env, CPU only).
# The residual of one backward-Euler channel step comes from the hand-written solver itself
# (Column.Lines.col_step_newton1 with `expose`), so the package solvers see exactly the
# function the hand-written Newton solves.
using RBMKCore, Serialization, Printf, LinearAlgebra, SparseArrays
const LN = RBMKCore.Column.Lines
const COLFAILURE = RBMKCore.Column.ColFailure

const DUMPS = [
    "t5.58_ch583" => "/home/wilkie/code/RBMK-c30/tierb/xs/rbmk_unit4_a7_acco668_pc193dcb_dev_axf527ca_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_bpl2p8_0p4_tbd0/b4_newton_colfail_t5.58_ch583.jls",
    "t6.95_ch1125" => "/home/wilkie/code/RBMK-c30/tierb/xs/rbmk_unit4_a7_acco668_pc09539f_dev_ax05f2bf_kin700v40g12shvdfr025fi60cc01dt001_cB4af83e_rt9f0a8f_tbd0/b4_newton_colfail_t6.95_ch1125.jls",
    "fig7_t0.02_ch1321" => "/home/wilkie/code/RBMK/tierb/xs/rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax980df8_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_rt9f0a8f_tbd0/b4_newton_colfail_t0.02_ch1321.jls",
    "fig7pl_t0.02_ch1321" => "/home/wilkie/code/RBMK/tierb/xs/rbmk_unit4_a7_fig7_acco668_f7ea89d9_dev_ax54124b_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_bpl1p7_0p8_rt9f0a8f_tbd0/b4_newton_colfail_t0.02_ch1321.jls",
]

"""A step: the dump's channel inputs, optionally with another dt / old state / inlet flux."""
step(d; dt=d.dt, s0=d.s0, Gin=d.Gin) = (; g=d.g, o=d.o, s0, pow=d.pow, burn=d.burn, Gin, tin=d.tin, dt)

"""The hand-written solver on the step, one level (no sub-stepping, no cache, loose = 0): the
baseline.  Returns (state or ColFailure, stats Dict, seconds)."""
function handwritten(S; maxit=40)
    st = Dict{Symbol,Any}()
    t = @elapsed res = try
        LN.col_step_newton1(S.g, S.o, S.s0, S.pow, S.burn, (:flux, S.Gin), S.tin, S.dt; tol=1e-9, maxit,
                            localonset=true, cache=nothing, stats=st)
    catch e
        e isa COLFAILURE || rethrow()
        e
    end
    res, st, t
end

"""The step's residual closure, initial iterate and scalings (nothing is iterated)."""
function problem(S)
    ref = Ref{Any}(nothing)
    LN.col_step_newton1(S.g, S.o, S.s0, S.pow, S.burn, (:flux, S.Gin), S.tin, S.dt; tol=1e-9, maxit=40,
                        localonset=true, cache=nothing, expose=ref)
    ref[]
end

"""r = F(x) for a package: the solver's resid! (keep = false, so the rod-temperature guesses stay
those of the initial iterate; cell_eval iterates the rod to a fixed point at 1e-9 K, so F is a
function of x alone).  An inadmissible iterate (resid! returns false: a pressure outside
[PMIN, PMAX], h <= 0, or a closure failing THM*/DomainError) is reported as a NaN residual."""
function residual_fn(P; counter=Ref(0))
    function f!(r, x, p)
        counter[] += 1
        P.resid!(r, x) || fill!(r, NaN)
        nothing
    end
    f!, counter
end

function evalF(P, x)
    r = zeros(P.n)
    ok = P.resid!(r, x)
    ok ? r : fill(NaN, P.n)
end

"""Both of the hand-written solver's acceptance tests on r: |r|_inf < tol (1e-9), and its strict
noise floor (|r_i| < 1e-5 on mass/energy rows, 1e-4 on pressure rows)."""
accept(P, r) = (; tight=all(isfinite, r) && norm(r, Inf) < P.tol, floor=all(isfinite, r) && P.strict(r))

"""(h, p, G) of the fuel cells from an iterate x."""
hpg(P, x) = (h=[x[P.ix(j, 1)] for j in 1:P.N], p=[x[P.ix(j, 2)] for j in 1:P.N], G=[x[P.ix(j, 3)] for j in 1:P.N])

"""Block-tridiagonal sparsity of the Jacobian by cell (the band the hand-written solver keeps),
plus the p-closure entry the hand-written solver sets exactly."""
function band_pattern(P)
    n = P.n; N = P.N
    blk(i) = i == 1 ? 0 : (i == n ? N + 1 : (i - 2) ÷ 3 + 1)
    I = Int[]; J = Int[]
    for i in 1:n, j in 1:n
        abs(blk(i) - blk(j)) <= 1 && (push!(I, i); push!(J, j))
    end
    push!(I, n); push!(J, P.ix(1, 2))     # the flux-mode closure row r[n] = (p_1 - pout)/sp (outside the band)
    I, J
end

"""The hand-written solver's FD increments (Column.jl col_step_newton1, del)."""
hw_del(P, x, i) = i == 1 || (i - 2) % 3 == 2 ? 1e-6 * (abs(x[i]) + 10.0) :
                  (i == P.n || (i - 2) % 3 == 1 ? 10.0 : 1e-6 * abs(x[i]))

blkof(P, i) = i == 1 ? 0 : (i == P.n ? P.N + 1 : (i - 2) ÷ 3 + 1)

"""A forward-difference Jacobian with the hand-written increments, one column at a time
(n + 1 evaluations, counted in cnt), optionally cut to the hand-written band; the p-closure row
set exactly as the hand-written solver sets it.  (jac!(J, x, p) for NonlinearFunction.)"""
function hw_jac(P; band, cnt=Ref(0))
    function jac!(J, x, p)
        r0 = evalF(P, x); xp = copy(x); cnt[] += 1
        fill!(J, 0.0)
        for i in 1:P.n
            xp .= x; di = hw_del(P, x, i); xp[i] += di
            rp = evalF(P, xp); cnt[] += 1
            for row in 1:P.n
                (!band || abs(blkof(P, row) - blkof(P, i)) <= 1) && (J[row, i] = (rp[row] - r0[row]) / di)
            end
        end
        J[P.n, :] .= 0.0; J[P.n, P.ix(1, 2)] = 1.0 / P.sp
        nothing
    end
end

"""A replica of the hand-written Jacobian (Column.jl, the `F === nothing` block of
col_step_newton1, localonset = true): 3 colours of cells x 3 components perturbed together, band
entries kept, full columns for the 'dirty' blocks (a non-boiling wall above a cell with x > 0)."""
function hw_jac_col(P; cnt=Ref(0))
    n, N = P.n, P.N
    function jac!(J, x, p)
        r = evalF(P, x); cnt[] += 1
        ces = copy(P.ces)
        dirty = falses(N + 2)
        for j in 1:N
            j < N && ces[j+1].kwa == 0 && ces[j].xfl > 0.0 && (dirty[j+1] = true)
        end
        fill!(J, 0.0)
        for col in 0:2, c in 1:3
            cols = [i for i in 1:n if !dirty[blkof(P, i)+1] && blkof(P, i) % 3 == col &&
                                      (i == 1 || i == n ? c == 1 : (i - 2) % 3 == c - 1)]
            isempty(cols) && continue
            xp = copy(x)
            for i in cols; xp[i] += hw_del(P, x, i); end
            rp = evalF(P, xp); cnt[] += 1
            for i in cols, row in 1:n
                abs(blkof(P, row) - blkof(P, i)) <= 1 && (J[row, i] = (rp[row] - r[row]) / hw_del(P, x, i))
            end
        end
        for i in 1:n
            dirty[blkof(P, i)+1] || continue
            xp = copy(x); xp[i] += hw_del(P, x, i)
            rp = evalF(P, xp); cnt[] += 1
            for row in 1:n; J[row, i] = (rp[row] - r[row]) / hw_del(P, x, i); end
        end
        J[n, :] .= 0.0; J[n, P.ix(1, 2)] = 1.0 / P.sp
        nothing
    end
end

"""The hand-written band (cells j-1, j, j+1) as a sparse jac_prototype."""
function bandproto(P)
    I, J = band_pattern(P)
    sparse(I, J, ones(length(I)), P.n, P.n)
end
