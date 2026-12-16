#!/bin/sh
###############################################################################
# This script retrieves forecasts for current for a forecast date and cycle
# and processes the current forecasts for a particular RWPS mesh.
# Binary forcing file level.ww3 and forcing time record times.LEV are
# written to the DATA directory.
###############################################################################

set -x

cd ${COMOUT}

# retrieve global STOFS water level forecast as netcdf file
${USHrwps}/preprocess/stofs/get_stofs.sh ${PDY} ${cyc} waterlevel 
export err=$?; err_chk

${HOMErwps}/ush/preprocess/process_waterlevel.sh
export err=$?; err_chk

#move forcing files from $DATA to $COMOUT and rename 
mkdir -p ${COMOUT}

N=7
PDYstop=$(finddate.sh $PDY d+$N) 
PDYplus1=$(finddate.sh $PDY d+1)
PDYminus1=$(finddate.sh $PDY d-1)

cp $mesh $COMOUT/

cp $PARMrwps/switch_PDLIB $COMOUT/
cp ${PARMrwps}/ww3_grid.inp.tmpl  ${COMOUT}/ww3_grid.inp
cp ${PARMrwps}/ww3_shel.inp.tmpl  ${COMOUT}/ww3_shel.inp
cp ${PARMrwps}/ww3_ounf.inp.tmpl  ${COMOUT}/ww3_ounf.inp
cp ${PARMrwps}/ww3_outp.inp.tmpl  ${COMOUT}/ww3_outp.inp
cp ${PARMrwps}/ww3_ounp.inp.tmpl  ${COMOUT}/ww3_ounp.inp


###############################################################################
# make .inp file for ww3 run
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
    Nnodes=20
    Nprocs=2560
fi

sed -i "s|DELTAT|$dt|g" $COMOUT/ww3_*.inp


###############################################################################
# copy hotstart file to current run directory

ww3_restart_file=$RWPSarchive/rwps.$meshID.$PDYminus1.t${cyc}z/work/$PDY.000000.restart.ww3
if [ -f "$ww3_restart_file" ]; then
    echo "coping $ww3_restart_file to $HOMErwps/sorc/ww3.fd/regtests/rwps/work/restart.ww3"
    cp $ww3_restart_file ${COMOUT}/restart.ww3
else
    echo "ww3 restart file not found"
fi

cp $mesh $COMOUT/rwps.msh

mod_def_dir=/lfs/h2/emc/couple/noscrub/keston.smith/rwps_mod_def/
cp ${mod_def_dir}/rwps.${meshID}.mod_def.ww3 $COMOUT/mod_def.ww3
export err=$?; err_chk


###############################################################################
# run ww3 grid, shel, and post processing
cd $COMOUT

###############################################################################
# run ww3_grid 
$HOMErwps/exec/wavegrid
export err=$?; err_chk

###############################################################################
# run ww3_grid 
mpiexec -n $Nprocs ${EXECrwps}/ww3_shel
export err=$?; err_chk

###############################################################################
# run ww3_ounf
$HOMErwps/exec/wavefldn
export err=$?; err_chk

###############################################################################
# run ww3_outp 
$HOMErwps/exec/wavespnc
export err=$?; err_chk

