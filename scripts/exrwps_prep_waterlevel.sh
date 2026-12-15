#!/bin/sh
###############################################################################
# This script retrieves forecasts for current for a forecast date and cycle
# and processes the current forecasts for a particular RWPS mesh.
# Binary forcing file level.ww3 and forcing time record times.LEV are
# written to the DATA directory.
###############################################################################

set -x

cd ${DATA}

# retrieve global STOFS water level forecast as netcdf file
${USHrwps}/preprocess/stofs/get_stofs.sh ${PDY} ${cyc} waterlevel 
export err=$?; err_chk

${HOMErwps}/ush/preprocess/process_waterlevel.sh
export err=$?; err_chk

#move forcing files from $DATA to $COMOUT and rename 
mkdir -p ${COMOUT}
cp ${DATA}/${NET}.${meshID}.${PDY}.${cyc}.level.nc ${COMOUT}/${NET}.t${cyc}z.${meshID}.level.nc

###############################################################################
# make .inp file for field

inpfile=${DATA}/ww3_prnc_level.inp

cp ${PARMrwps}/ww3_prnc_level.inp.tmpl ${inpfile}

sed -i "s|NET|${NET}|g" ${inpfile}
sed -i "s|CYC|${cyc}|g" ${inpfile}
sed -i "s|MESHID|${meshID}|g" ${inpfile}
sed -i "s|PDY|${PDY}|g" ${inpfile}

cat   ${inpfile}
export err=$?; err_chk

cp $inpfile ${COMOUT}/

###############################################################################
# run ww3_prnc tp create 
# TODO: copy mod_def.ww3 files to RWPS/fix directory for each mesh
cp ${mod_def_dir}/rwps.${meshID}.mod_def.ww3 ${DATA}/mod_def.ww3

cp $inpfile ${DATA}/ww3_prnc.inp
${EXECrwps}/waveprnc
export err=$?; err_chk

cp level.ww3 ${COMOUT}/
cp times.LEV ${COMOUT}/
cp $inpfile ${COMOUT}/

msg="JOB $job HAS COMPLETED NORMALLY."
postmsg "$msg"







