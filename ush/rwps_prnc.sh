#!/bin/bash

# --------------------------------------------------------------------------- #
#                                                                             #
# Launches scripts to createbinary foricing files for ww3                     #
# As setup now this should be run after completion of processes launched      #
# by prepare_forcing.sh.                                                      #
# For example, run:                                                           #
#                                                                             #
# $./rwps_prnc.sh 20260904 00 oc_500m_10km                                    #
#                                                                             #  
# to generate forcing for mesh rwps.oc_500m_10km.msh                          #
#                                                                             #
# Last Changed : 11-23-2026                                        Nov 2026   #
# --------------------------------------------------------------------------- #


echo ' Start of prepare_forcing.sh at: '
date

set -x
# Use LOUD variable to turn on/off trace.  Defaults to YES (on).
export LOUD=${LOUD:-YES}; [[ $LOUD = yes ]] && export LOUD=YES
[[ "$LOUD" != YES ]] && set +x

export PDY=${1}
export cyc=${2}
export meshID=${3}

export NET="rwps"
export KEEPDATA="YES"

# presently defined here for ecf job submit
readonly HOMErwps=$(cd "$(dirname "$(readlink -f -n "${BASH_SOURCE[0]}")")" && git rev-parse --show-toplevel)
export HOMErwps

export RWPSush=${HOMErwps}/ush

source ${HOMErwps}/ush/detect_machine.sh
source ${HOMErwps}/versions/run.${MACHINE_ID}.ver

##################################
export mesh="${HOMErwps}/fix/${meshID}/rwps.${meshID}.msh"
meshname="${mesh##*/}"
export meshname="${meshname: 0: -4}"
##################################

# TODO: OPSROOT=/lfs/$FS/ops/$envir
export OPSROOT=/lfs/h2/emc/ptmp/${USER}/rwps/${rwps_ver}/JRWPS_PREP

# set DATA and create path for ecf output files
export COMROOT=${OPSROOT}/com

rwps_ver_minor="${rwps_ver%.*}"
export COMOUT=${COMROOT}/rwps/$rwps_ver_minor/rwps.$PDY/$cyc/prep

# directory to troute qsub output
OUTPUT=${COMOUT}/logs

export DATAROOT=${OPSROOT}/tmp

# TODO: $jobid is not set if this is run directly
export DATA=${DATAROOT}/${jobid}

mkdir -p ${DATA}
mkdir -p ${COMOUT}
mkdir -p ${OUTPUT}

#Retrieve current and process for forecast cycle
qsub -V -o ${OUTPUT}/prnc.${PDY}.${cyc}.${meshID}.out ${HOMErwps}/ecf/jrwps_prnc.ecf

set +x
echo ' '
echo 'End of prepare_forcing.sh at'
date
