#!/bin/sh
###############################################################################
# This script retrieves forecasts for current for a forecast date and cycle
# and processes the current forecasts for a particular RWPS mesh.
###############################################################################

###############################################################################
# This script retrieves forecasts for water level for forecast date and cycle
# and processes the waterlevel forecasts for a particular RWPS mesh.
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
cp ${DATA}/${NET}.${meshID}.${PDY}.${cyc}.waterlevel.nc ${DATA}/${NET}.t${cyc}z.${meshID}.level.nc
cp ${DATA}/${NET}.t${cyc}z.${meshID}.level.nc ${COMOUT}/

###############################################################################
# make .inp file for field

RWPSparm=${HOMErwps}/parm
RWPSexec=${HOMErwps}/exec

# path relative to run directory, $DATA
COMOUTrel=".."

inpfile=${DATA}/ww3_prnc_level.inp

cp ${RWPSparm}/ww3_prnc_level.inp.tmpl ${inpfile}

sed -i "s|NET|${NET}|g" ${inpfile}
sed -i "s|CYC|${cyc}|g" ${inpfile}
sed -i "s|MESHID|${meshID}|g" ${inpfile}
sed -i "s|COMOUT|${COMOUTrel}|g" ${inpfile}

cat   ${inpfile}
export err=$?; err_chk

cp $inpfile ${COMOUT}/

###############################################################################
# run ww3_prnc tp create 
ln -s ${mod_def_dir}/rwps.${meshID}.mod_def.ww3 ${DATA}/mod_def.ww3

cp $inpfile ${DATA}/ww3_prnc.inp
${RWPSexec}/waveprnc
export err=$?; err_chk

# define DATA0 as the run directory
DATA0=$DATA/../
mv level.ww3 ${DATA0}/
mv times.LEV ${DATA0}/
cp $inpfile ${DATA0}/

export err=$?; err_chk

msg="JOB $job HAS COMPLETED NORMALLY."
postmsg "$msg"







