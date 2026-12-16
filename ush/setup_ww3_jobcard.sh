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

cp $mesh $COMOUT/

cp $PARMrwps/switch_PDLIB $COMOUT/
cp $PARMrwps/jobcard_ww3 $COMOUT/
cp ${PARMrwps}/ww3_grid.inp.tmpl  ${PARMrwps}/ww3_grid.inp
cp ${PARMrwps}/ww3_grib.inp.tmpl  ${PARMrwps}/ww3_grib.inp
cp ${PARMrwps}/ww3_shel.inp.tmpl  ${PARMrwps}/ww3_shel.inp
cp ${PARMrwps}/ww3_ounf.inp.tmpl  ${PARMrwps}/ww3_ounf.inp
cp ${PARMrwps}/ww3_outp.inp.tmpl  ${PARMrwps}/ww3_outp.inp
cp ${PARMrwps}/ww3_ounp.inp.tmpl  ${PARMrwps}/ww3_ounp.inp

#cp $HOMErwps/rwps_input/*.inp $COMOUT

sed -i "s|STARTDATE|$PDY|g" $COMOUT/ww3_*.inp
sed -i "s|STOPDATE|$PDYstop|g" $COMOUT/ww3_*.inp
sed -i "s|STARTTIME|000000|g" $COMOUT/ww3_*.inp
sed -i "s|STOPTIME|000000|g" $COMOUT/ww3_*.inp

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
#    Nnodes=50
#    Nprocs=6400
#this works but slow
    Nnodes=20
    Nprocs=2560
#untested
#    Nnodes=40
#    Nprocs=5120
fi

sed -i "s|DELTAT|$dt|g" $COMOUT/ww3_*.inp

cd $COMOUT

# copy hotstart file to current run directory
#mkdir $HOMErwps/sorc/ww3.fd/regtests/rwps/work

ww3_restart_file=$RWPSarchive/rwps.$meshID.$PDYminus1.t${cyc}z/work/$PDY.000000.restart.ww3
if [ -f "$ww3_restart_file" ]; then
    echo "coping $ww3_restart_file to $HOMErwps/sorc/ww3.fd/regtests/rwps/work/restart.ww3"
    cp $ww3_restart_file ${COMOUT}/restart.ww3
else
    echo "ww3 restart file not found"
fi

cp $mesh $COMOUT/rwps.msh
cp ${PARMrwps}/jobcard_ww3 $COMOUT/

sed -i "s|NNODES|$Nnodes|g" $COMOUT/jobcard_ww3
sed -i "s|NPROCS|$Nprocs|g" $COMOUT/jobcard_ww3


mod_def_dir=/lfs/h2/emc/couple/noscrub/keston.smith/rwps_mod_def/
#rwps.oc_500m_10km.mod_def.ww3
cp ${mod_def_dir}/rwps.${meshID}.mod_def.ww3 $COMOUT/mod_def.ww3

qsub -V -o $COMOUT/rwps.ww3.${PDY}.${cyc}.${meshID}.out -W block=true $COMOUT/jobcard_ww3

#archive_dirname=$RWPSarchive/rwps.$meshID.$PDY.t${cyc}z
#if [ -d "$archive_dirname" ]; then
#    old_archive=${archive_dirname}_old
#    mv $archive_dirname $old_archive
#fi
#mv $HOMErwps/sorc/ww3.fd/regtests/rwps $archive_dirname

