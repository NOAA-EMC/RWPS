#!/bin/bash

# --------------------------------------------------------------------------- #
#                                                                             #
# Launches scripts to retrieve and process wind, currents, ice, and           #
# waterlevel for an rwps forecast. Command line inputs are date cyc and       #
# meshID. After binary forcing is prepared ww3 is run and postprocessed for   #
# field and point output/                                                     #
# For example, run:                                                           #
#                                                                             #
# $./prepare_forcing_and_run_ww3.sh 20260904 00 oc_500m_10km                  #
#                                                                             #
# to generate forcing for mesh rwps.oc_500m_10km.msh and run ww3 from the     #
# forcing for September 4 2026 cycle 00.                                      #
#                                                                             #
# Last Changed : 12-15-2026                                        Dec 2026   #
#                                                                             #
# --------------------------------------------------------------------------- #


echo ' Start of prepare_forcing_and_run_ww3.sh at: '
date

set -x
# Use LOUD variable to turn on/off trace.  Defaults to YES (on).
export LOUD=${LOUD:-YES}; [[ $LOUD = yes ]] && export LOUD=YES
[[ "$LOUD" != YES ]] && set +x

# directory containt archived mod_def.ww3 file for each mesh
# TODO: copy mod_def.ww3 files to RWPS/fix directory for each mesh
export mod_def_dir=/lfs/h2/emc/couple/noscrub/keston.smith/rwps_mod_def/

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
source ${HOMErwps}/ush/module-setup.sh

export MACHINE_ID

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
export RUNDIR=${COMROOT}/rwps/$rwps_ver_minor/rwps.$PDY/$cyc/run

# directory to troute qsub output
OUTPUT=${COMOUT}/logs

export DATAROOT=${OPSROOT}/tmp

mkdir -p ${RUNDIR}
mkdir -p ${COMOUT}
mkdir -p ${OUTPUT}

#Retrieve current and process for forecast cycle
j1=$(qsub -V -o ${OUTPUT}/prep_current.${PDY}.${cyc}.${meshID}.out ${HOMErwps}/ecf/jrwps_prep_current.ecf)
j2=$(qsub -V -o ${OUTPUT}/prep_ice.${PDY}.${cyc}.${meshID}.out ${HOMErwps}/ecf/jrwps_prep_ice.ecf)
j3=$(qsub -V -o ${OUTPUT}/prep_waterlevel.${PDY}.${cyc}.${meshID}.out ${HOMErwps}/ecf/jrwps_prep_waterlevel.ecf)
j4=$(qsub -V -o ${OUTPUT}/prep_wind.${PDY}.${cyc}.${meshID}.out ${HOMErwps}/ecf/jrwps_prep_wind.ecf)

# 2. Wait until none of the 4 jobs show up as Running (R), Queued (Q), or Held (H)
while qstat "$j1" "$j2" "$j3" "$j4" 2>/dev/null | grep -qE " [RQH] "; do
    sleep 10
done

# run ww3 and output post processing to netcdf files  
${HOMErwps}/ush/run_ww3_rwps.sh $PDY $cyc $meshID

# remove binary .ww3 files except for PDY plus 1 day for restart
${HOMErwps}/ush/clean_up_ww3_run.sh $PDY $cyc $meshID

set +x
echo ' '
echo 'End of prepare_forcing.sh at'
date
