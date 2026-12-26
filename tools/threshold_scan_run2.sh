#!/bin/bash
# Card #47 run 2: member K + VA combined (Karpan VK Fig. 3 rod depths AND void-worth bracket A),
# a full re-conditioning from the Fig. 11 nominal as in run 1 (tools/threshold_scan_run1.sh):
#   (27) Fig. II-9 refit -> POWER-CHAN -> band-B deck -> t = 0 dump -> newton B4 to 7 s (B4_CLAMP=1)
#   -> static AZ-5 ramp.  DONJON steps run one at a time; the newton run goes to the background.
#
# The band-B generator environment (run 1 sourced a scratchpad envB.sh that is gone) is reconstructed
# from the stem suffixes; on 2026-12-25 it regenerated the nominal
#   rbmk_unit4_a7_acco668_pc9f6a01_dev_ax980df8_kin700v40g12shvdfr025fi60cc01dt001_vB65c86e_cB4af83e_rt9f0a8f
# and run 1's K and VA decks byte-identical (cmp, in a temp copy of the tree).  U4_DEVQ is left at its
# default (1): the existing decks are quantised to the 25 cm planes.
#   acco668 -> U4_THM=1 U4_TH=acc U4_POUT=66.8 (U4_FLOW=prop)   pc...  -> U4_PCHAN
#   dev -> U4_DEV=1   ax... -> U4_AXBURN=file:<absolute path>
#   kin700v40g12shvdfr025fi60cc01dt001 -> U4_KIN=700 U4_VROD=40 U4_MOVGRP=12 U4_KINSHAPE=1,2,3,4,5,6,7
#       U4_KINVOID=1 U4_FRLX=0.25 U4_FLOWIT=60 U4_CYCCAP=0.1 U4_DT=0.01
#   vB65c86e -> U4_VOIDB=1 (absent here: VA)   cB4af83e -> U4_CPSB=1   rd... -> U4_RODDEPTH   rt9f0a8f -> U4_RODTYPE=fig11
set -u
R=/home/wilkie/code/RBMK
cd $R
W=/home/wilkie/rbmk_logs/run2          # work dir (fit iterates, logs)
D=$R/sources/derived
G=$D/insag7_fig_II9_t0_axburn_fit_cB.txt
KD=$D/karpan_vk_fig3_roddepth.txt
TAG=kvvA
F=$D/insag7_fig_II9_t0_axburn_fit_f11$TAG.txt
PC=$D/a8_fit_pchan_f11$TAG.txt
DESC="Karpan VK Fig. 3 rod depths AND void-worth bracket A (DRAGON void worth, no OpenMC correction)"
EXTRA="U4_RODDEPTH=$KD U4_VOIDB=0"
JULIA=/home/wilkie/.juliaup/bin/julia
# the interactive python3 (miniconda: numpy for a8_axinvert); /usr/bin/python3 has no numpy
export PATH=/home/wilkie/miniconda3/bin:$PATH
mkdir -p $W
clean(){ for v in $(env | grep ^U4_ | cut -d= -f1); do unset $v; done; unset A8_DEPTH A8_USP A8_TILT; }
memok(){ until [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -ge 25 ] && \
               [ $(pgrep -ax julia | grep -c 'b4_coupled.jl') -lt 4 ]; do echo "waiting for memory / run slots"; sleep 120; done; }
nodonjon(){ if pgrep -x rdonjon >/dev/null || pgrep -f 'a8_axinvert|a8_ramp|tierb_kinref' >/dev/null; then echo "another DONJON is running: abort"; exit 1; fi; }

echo "=== member $TAG: $EXTRA   $(date '+%F %T')"
nodonjon
# (1) the (27) Fig. II-9 refit under the member's inputs
for f in $F $PC; do [ -e $f ] && { echo "$f exists: refusing to overwrite"; exit 1; }; done
( clean; export U4_CPSB=1 U4_VOIDB=0 U4_RODTYPE=fig11 U4_RODDEPTH=$KD
  python3 tools/a8_axinvert.py $W/fit 8 6 $G ) > $W/fit.log 2>&1 || { echo "FAIL fit"; exit 1; }
[ -f $W/fit/g_best.txt ] || { echo "FAIL fit: no g_best"; exit 1; }
# NOTE (2026-12-26): this parse takes the FIRST line at the lowest printed rms, not the accepted iterate, so the
# header k can be wrong when rms ties at 4 digits (run 2 wrote k 1.027189; the accepted fit is "best: k 1.027234"
# in fit.log). Kept as run; read k from fit.log.
best=$(grep " rms " $W/fit/log.txt | awk '{for(i=1;i<=NF;i++){if($i=="rms")r=$(i+1); if($i=="k")k=$(i+1)}; print r, k}' | sort -n | head -1)
st=$(grep "^start" $W/fit/log.txt | tail -1 | awk '{for(i=1;i<=NF;i++) if($i=="rms") print $(i+1)}')
ns=$(grep -c " rms " $W/fit/log.txt)
{ echo "# B5 threshold scan (card #47, run 2, member K+VA): the Fig. II-9 t=0 inversion on the re-typed map with $DESC (U4_RODTYPE=fig11 U4_CPSB=1 U4_VOIDB=0 U4_RODDEPTH=karpan_vk_fig3_roddepth.txt)."
  echo "# tools/a8_axinvert.py, N=6, start from insag7_fig_II9_t0_axburn_fit_cB.txt (rms $st on this build); rms ${best% *}, k ${best#* }, $ns solves. Bottom bundle first."
  cat $W/fit/g_best.txt; } > $F
echo "fit: rms/k $best ($ns solves)  $(date +%T)"

# (2) POWER-CHAN of the fitted static state
nodonjon
N=$(cd decks/Donjon/data && clean && env U4_DEV=1 U4_RODS=wat U4_PBUND=1 U4_CPSB=1 U4_VOIDB=0 U4_RODTYPE=fig11 U4_RODDEPTH=$KD U4_AXBURN=file:$F python3 gen_rbmk_unit4.py | head -1 | sed 's/.*wrote decks\/Donjon\/data\///')
tools/link_decks.sh >/dev/null
rm -f 5.1/Donjon/Linux_aarch64/$N.result
(cd 5.1/Donjon && ./rdonjon $N >/dev/null 2>&1)
RES=5.1/Donjon/Linux_aarch64/$N.result
[ -f $RES ] || { echo "FAIL static"; exit 1; }
echo "static $N: $(grep -o 'KEFF *[0-9.]*e[-+][0-9]*' $RES | tail -1)"
{ echo "# Channel powers (kW, channel order) of the static device-model core in the INSAG-7 Fig. II-9 fitted state,"
  echo "# card #47 run 2 member K+VA ($DESC): U4_DEV=1 U4_RODS=wat U4_RODTYPE=fig11 U4_CPSB=1 U4_VOIDB=0 U4_RODDEPTH=$KD,"
  echo "# U4_AXBURN=file: $(basename $F). From its POWER-CHAN block; U4_FLOW=prop uses only the ratios."
  awk "/CONTENT OF BLOCK 'POWER-CHAN/{p=1;print;next} p&&/CONTENT OF BLOCK|DRVUTL|LEAVING/{exit} p" $RES; } > $PC

# (3) band-B deck and t = 0 dump
S=$(cd decks/Donjon/data && clean && env U4_THM=1 U4_TH=acc U4_POUT=66.8 U4_FLOW=prop U4_DEV=1 \
      U4_KIN=700 U4_VROD=40 U4_MOVGRP=12 U4_KINSHAPE=1,2,3,4,5,6,7 U4_KINVOID=1 U4_FRLX=0.25 U4_FLOWIT=60 \
      U4_CYCCAP=0.1 U4_DT=0.01 U4_CPSB=1 U4_VOIDB=0 U4_RODTYPE=fig11 U4_RODDEPTH=$KD \
      U4_PCHAN=$PC U4_AXBURN=file:$F python3 gen_rbmk_unit4.py | head -1 | sed 's/.*wrote decks\/Donjon\/data\///; s/\.don.*//')
echo "STEM $TAG $S"
case $S in *cB4af83e*) ;; *) echo "FAIL: stem lacks cB4af83e"; exit 1;; esac
case $S in *vB65c86e*) echo "FAIL: stem carries vB65c86e (VA must not)"; exit 1;; esac
nodonjon
( clean; python3 tools/tierb_kinref.py $S --dual --t0only ) > $W/t0.log 2>&1
[ -f tierb/xs/${S}_tbd0/fmap0.asc ] || { echo "FAIL t0"; exit 1; }
echo "t0 dump done $(date +%T)"

# (4) newton B4 to 7 s with B4_CLAMP=1
memok
( cd tierb/RBMKCore.jl && clean && JULIA_CUDA_HARD_MEMORY_LIMIT=8GiB B4_TH=newton B4_CLAMP=1 \
    setsid nohup $JULIA --project=. -t 5 test/b4_coupled.jl $S $R/tierb/xs/${S}_tbd0 700 0.01 \
    > /home/wilkie/rbmk_logs/card47_run2_newton.log 2>&1 < /dev/null & echo $! > $W/pid_newton )
echo "newton launched pid $(cat $W/pid_newton)  $(date +%T)  log ~/rbmk_logs/card47_run2_newton.log"

# (5) static AZ-5 ramp (A8_DEPTH carries the Karpan base depths: a8_ramp overwrites U4_RODDEPTH)
nodonjon
( clean; export U4_CPSB=1 U4_VOIDB=0 A8_USP=0 U4_RODTYPE=fig11 A8_DEPTH=$KD U4_AXBURN=file:$F
  python3 tools/a8_ramp.py 0 10 25 40 80 160 240 280 ) > $W/ramp.log 2>&1
echo "ramp:"; cat $W/ramp.log
echo "=== DONJON part done $(date '+%F %T')"
