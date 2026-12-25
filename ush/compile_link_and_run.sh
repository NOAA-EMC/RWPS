#!/bin/bash

# ---------------------------------------------------------------------------#
# Update, build, link, preprocess and run WW3 for current day with forcing   #
# from cycle 00. Currently setup for rwps mesh oc_1500m_30km                 #
#                                                                            #
# Last Changed : 12-174-2026                                        Dec 2026 #
# ---------------------------------------------------------------------------#

PDY=$(date +%Y%m%d)
cyc=00
meshID=oc_1500m_30km

# presently defined here for ecf job submit
readonly HOMErwps=$(cd "$(dirname "$(readlink -f -n "${BASH_SOURCE[0]}")")" && git rev-parse --show-toplevel)
export HOMErwps

cd $HOMErwps
git submodule update --init --recursive

cd $HOMErwps/sorc
./build_all.sh >& rwps.compile.log

cd $HOMErwps/sorc
./link_workflow.sh 

cd $HOMErwps/ush
./prepare_forcing_and_run_ww3.sh $PDY $cyc $meshID
