#!/bin/bash
# Cards #45 stage 2 and #48 (2026-12-26): the measured-flow (U4_FLOW=fig7) decks and the new nominal.
#   (a) #45: t = 0 dump of the untilted Fig. 11 deck with U4_FLOW=fig7, then its newton B4 (B4_CLAMP=1)
#       in the background, against the prop deck's b4_*_newton_cl.
#   (b) #48: the planar tilt solved to INSAG-7 Fig. II-7 as printed on the Fig. 11 rod types, with the
#       fig7 flows (tools/a8_tiltfit.py, coupled t = 0 dumps; start at (49)'s pl2p8_0p4).
#   (c) the (27) Fig. II-9 axial refit under that tilt (tools/a8_axinvert.py, static device model).
#   (d) POWER-CHAN of the fitted static state (for a U4_FLOW=prop bracket only: fig7 does not use it).
#   (e) the nominal deck (fig7, tilt, refitted axial, Fig. 11 types) and its t = 0 dump.
# DONJON steps run one at a time.  The B4 runs are launched by hand afterwards (memory check first),
# except (a)'s newton, which starts as soon as its dump exists, behind the memory guard.
set -u
R=$HOME/code/RBMK
cd $R
W=$HOME/rbmk_logs/card48
D=$R/sources/derived
JULIA=$HOME/.juliaup/bin/julia
export PATH=$HOME/miniconda3/bin:$PATH
mkdir -p $W
clean(){ for v in $(env | grep ^U4_ | cut -d= -f1); do unset $v; done; unset A8_DEPTH A8_USP A8_TILT; }
memok(){ until [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -ge 25 ] && \
               [ $(pgrep -ax julia | grep -c 'b4_coupled.jl') -lt 4 ]; do echo "waiting for memory / run slots"; sleep 120; done; }
nodonjon(){ while pgrep -x rdonjon >/dev/null; do echo "another DONJON is running: waiting $(date +%T)"; sleep 60; done; }
BAND="U4_THM=1 U4_TH=acc U4_POUT=66.8 U4_DEV=1 U4_KIN=700 U4_VROD=40 U4_MOVGRP=12 U4_KINSHAPE=1,2,3,4,5,6,7 \
U4_KINVOID=1 U4_FRLX=0.25 U4_FLOWIT=60 U4_CYCCAP=0.1 U4_DT=0.01 U4_CPSB=1 U4_VOIDB=1 U4_RODTYPE=fig11 U4_FLOW=fig7"
G0=$D/insag7_fig_II9_t0_axburn_fit_f11.txt
gen(){ (cd decks/Donjon/data && clean && env "$@" python3 gen_rbmk_unit4.py | head -1 | sed 's/.*wrote decks\/Donjon\/data\///; s/\.don.*//'); }

echo "=== start $(date '+%F %T')"
# (a)
S7=$(gen $BAND U4_AXBURN=file:$G0)
echo "STEM fig7 untilted $S7"
if [ ! -f tierb/xs/${S7}_tbd0/fmap0.asc ]; then
  nodonjon
  ( clean; python3 tools/tierb_kinref.py $S7 --dual --t0only ) > $W/t0_fig7.log 2>&1
fi
[ -f tierb/xs/${S7}_tbd0/fmap0.asc ] || { echo "FAIL t0 fig7"; exit 1; }
echo "t0 fig7 done $(date +%T)"
( memok
  cd tierb/RBMKCore.jl && clean && JULIA_CUDA_HARD_MEMORY_LIMIT=8GiB B4_TH=newton B4_CLAMP=1 \
    setsid nohup $JULIA --project=. -t 5 test/b4_coupled.jl $S7 $R/tierb/xs/${S7}_tbd0 700 0.01 \
    > $HOME/rbmk_logs/card45_fig7_newton.log 2>&1 < /dev/null & echo $! > $W/pid_newton45 ) &

# (b)
nodonjon
( clean; export $BAND U4_AXBURN=file:$G0; python3 tools/a8_tiltfit.py $W/tilt 2.8 0.4 4 ) > $W/tilt.log 2>&1
BM=$(grep "^best:" $W/tilt.log | awk '{print $2}')
[ -n "$BM" ] || { echo "FAIL tilt fit"; cat $W/tilt.log; exit 1; }
echo "tilt: $(tail -1 $W/tilt.log)  $(date +%T)"
BT=${BM#pl}

# (c)
TAG=f11pl$BT
F=$D/insag7_fig_II9_t0_axburn_fit_$TAG.txt
PC=$D/a8_fit_pchan_$TAG.txt
for f in $F $PC; do [ -e $f ] && { echo "$f exists: refusing to overwrite"; exit 1; }; done
nodonjon
( clean; export U4_CPSB=1 U4_VOIDB=1 U4_RODTYPE=fig11 U4_BURNMAP=$BM
  python3 tools/a8_axinvert.py $W/fit 8 6 $G0 ) > $W/fit.log 2>&1 || { echo "FAIL fit"; exit 1; }
[ -f $W/fit/g_best.txt ] || { echo "FAIL fit: no g_best"; exit 1; }
best=$(grep "^best:" $W/fit.log)
st=$(grep "^start" $W/fit/log.txt | tail -1 | awk '{for(i=1;i<=NF;i++) if($i=="rms") print $(i+1)}')
{ echo "# INSAG-7 Fig. II-9 t=0 axial inversion on Unit 4's own rod types under the planar burnup tilt U4_BURNMAP=$BM (card #48: Fig. II-7 as printed, solved by tools/a8_tiltfit.py) with U4_RODTYPE=fig11 U4_CPSB=1 U4_VOIDB=1."
  echo "# tools/a8_axinvert.py, N=6 Legendre, start from insag7_fig_II9_t0_axburn_fit_f11.txt (rms $st under the tilt); $best. Bottom bundle first."
  cat $W/fit/g_best.txt; } > $F
echo "axial fit: $best  $(date +%T)"

# (d)
nodonjon
N=$(cd decks/Donjon/data && clean && env U4_DEV=1 U4_RODS=wat U4_PBUND=1 U4_CPSB=1 U4_VOIDB=1 U4_RODTYPE=fig11 U4_BURNMAP=$BM U4_AXBURN=file:$F python3 gen_rbmk_unit4.py | head -1 | sed 's/.*wrote decks\/Donjon\/data\///')
tools/link_decks.sh >/dev/null
rm -f 5.1/Donjon/Linux_aarch64/$N.result
(cd 5.1/Donjon && ./rdonjon $N >/dev/null 2>&1)
RES=5.1/Donjon/Linux_aarch64/$N.result
[ -f $RES ] || { echo "FAIL static"; exit 1; }
echo "static $N: $(grep -o 'KEFF *[0-9.]*e[-+][0-9]*' $RES | tail -1)"
{ echo "# Channel powers (kW, channel order) of the static device-model core in the INSAG-7 Fig. II-9 fitted state"
  echo "# under the planar tilt U4_BURNMAP=$BM (card #48): U4_DEV=1 U4_RODS=wat U4_RODTYPE=fig11 U4_CPSB=1 U4_VOIDB=1,"
  echo "# U4_AXBURN=file: $(basename $F). From its POWER-CHAN block; only a U4_FLOW=prop bracket uses it (fig7 does not)."
  awk "/CONTENT OF BLOCK 'POWER-CHAN/{p=1;print;next} p&&/CONTENT OF BLOCK|DRVUTL|LEAVING/{exit} p" $RES; } > $PC

# (e)
S=$(gen $BAND U4_BURNMAP=$BM U4_AXBURN=file:$F)
echo "STEM nominal $S"
nodonjon
( clean; python3 tools/tierb_kinref.py $S --dual --t0only ) > $W/t0_nominal.log 2>&1
[ -f tierb/xs/${S}_tbd0/fmap0.asc ] || { echo "FAIL t0 nominal"; exit 1; }
echo "t0 nominal done $(date +%T)"
python3 tools/a8_tiltfit.py --eval tierb/xs/${S}_tbd0 tierb/xs/${S7}_tbd0
echo "=== DONJON part done $(date '+%F %T')"
