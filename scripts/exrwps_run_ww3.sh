#!/bin/sh
###############################################################################
# This script runs ww3 forecasts
###############################################################################

set -x

cd ${RUNDIR}

N=7
PDYstop=$(finddate.sh $PDY d+$N) 
PDYplus1=$(finddate.sh $PDY d+1)
PDYminus1=$(finddate.sh $PDY d-1)

mkdir -p $RUNDIR

#cp $COMOUT/* $RUNDIR/
cp $COMOUT/*.ww3 $RUNDIR/
cp $COMOUT/times.* $RUNDIR/
cp $mesh $RUNDIR/rwps.msh


cp ${PARMrwps}/switch_PDLIB ${RUNDIR}/
cp ${PARMrwps}/ww3_grid.inp.tmpl  ${RUNDIR}/ww3_grid.inp
cp ${PARMrwps}/ww3_shel.inp.tmpl  ${RUNDIR}/ww3_shel.inp
cp ${PARMrwps}/ww3_ounf.inp.tmpl  ${RUNDIR}/ww3_ounf.inp
cp ${PARMrwps}/ww3_outp.inp.tmpl  ${RUNDIR}/ww3_outp.inp
cp ${PARMrwps}/ww3_ounp.inp.tmpl  ${RUNDIR}/ww3_ounp.inp



###############################################################################
# make .inp file for ww3 run
sed -i "s|STARTDATE|$PDY|g" $RUNDIR/ww3_*.inp
sed -i "s|STOPDATE|$PDYstop|g" $RUNDIR/ww3_*.inp
sed -i "s|STARTTIME|000000|g" $RUNDIR/ww3_*.inp
sed -i "s|STOPTIME|000000|g" $RUNDIR/ww3_*.inp
sed -i "s|DELTAT|$dt|g" $RUNDIR/ww3_*.inp


###############################################################################
# copy hotstart file to current run directory

ww3_restart_file=$RWPSarchive/rwps.$meshID.$PDYminus1.t${cyc}z/work/$PDY.000000.restart.ww3
if [ -f "$ww3_restart_file" ]; then
    echo "coping $ww3_restart_file to $HOMErwps/sorc/ww3.fd/regtests/rwps/work/restart.ww3"
    cp $ww3_restart_file ${RUNDIR}/restart.ww3
else
    echo "ww3 restart file not found"
fi

mod_def_dir=/lfs/h2/emc/couple/noscrub/keston.smith/rwps_mod_def/
cp ${mod_def_dir}/rwps.${meshID}.mod_def.ww3 $RUNDIR/mod_def.ww3
export err=$?; err_chk

###############################################################################
# run ww3 grid, shel, and post processing
###############################################################################
# run ww3_grid 
$HOMErwps/exec/wavegrid
export err=$?; err_chk

###############################################################################
# run ww3_grid 
mpiexec -n $Nprocs $HOMErwps/exec/ww3_shel
export err=$?; err_chk

###############################################################################
# run ww3_ounf
$HOMErwps/exec/wavefldn
export err=$?; err_chk

###############################################################################
# run ww3_outp 
$HOMErwps/exec/wavespnc
export err=$?; err_chk

