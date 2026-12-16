#!/bin/bash

export RWPSarchive=/lfs/h2/emc/couple/noscrub/keston.smith/RWPSarchive
mkdir -p $RWPSarchive

export PDY=${1}
export cyc=${2}
export meshID=${3}

module load prod_util/2.0.14

N=7
PDYstop=$(finddate.sh $PDY d+$N) 
PDYplus1=$(finddate.sh $PDY d+1)
PDYminus1=$(finddate.sh $PDY d-1)

echo "simulation start date = $PDY"
echo "simulation start date = $PDYstop"

export LOUD=${LOUD:-YES}; [[ $LOUD = yes ]] && export LOUD=YES
[[ "$LOUD" != YES ]] && set +x

export NET="rwps"
export KEEPDATA="YES"

# presently defined here for ecf job submit
readonly HOMErwps=$(cd "$(dirname "$(readlink -f -n "${BASH_SOURCE[0]}")")" && git rev-parse --show-toplevel)
export HOMErwps

export PARMrwps=${HOMErwps}/parm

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

dt=900.
Nnodes=2
Nprocs=256
if [[ "$meshID" == "oc_1500m_30km" ]]; then
    dt=900.
    Nnodes=10
    Nprocs=1280
fi
if [[ "$meshID" == "oc_500m_10km" ]]; then
    dt=450.
    Nnodes=20
    Nprocs=2560
fi

qsub -V -l select=${NNODES}:ncpus=128:mpiprocs=128:ompthreads=1:mem=500GB -o $COMOUT/rwps.ww3.${PDY}.${cyc}.${meshID}.out -W block=true $HOMErwps/ecf/jrwps_run_ww3.ecf

archive_dirname=$RWPSarchive/rwps.$meshID.$PDY.t${cyc}z
if [ -d "$archive_dirname" ]; then
    old_archive=${archive_dirname}_old
    mv $archive_dirname $old_archive
fi

mkdir $archive_dirname
cp -r $COMOUT $archive_dirname/work

