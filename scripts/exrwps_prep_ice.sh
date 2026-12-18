#!/bin/sh
###############################################################################
# This script retrieves forecasts for ice for a particular forecast date and 
# cycle and processes the ice forecasts for a particular RWPS mesh.
# Binary forcing file ice.ww3 and forcing time record times.ICE are
# written to the DATA directory.
###############################################################################

set -x

cd ${DATA}

# retrieve ice forecasts for global RTOFS and Alaska NBM as netcdf files

###############################################################################
# (A)
${USHrwps}/preprocess/rtofs/get_rtofs_ice.sh ${PDY} ${cyc}
export err=$?; err_chk
###############################################################################

###############################################################################
# (B)
${USHrwps}/preprocess/nbm/get_nbm_ice.sh ${PDY} ${cyc}
export err=$?; err_chk
###############################################################################

# (A) and (B) can be executed in parallel but must both compleate before (C)

###############################################################################
# (C)
${HOMErwps}/ush/preprocess/process_ice.sh
export err=$?; err_chk
###############################################################################

#move forcing files from $DATA to $COMOUT and rename 
mkdir -p ${COMOUT}
cp ${DATA}/${NET}.${meshID}.${PDY}.${cyc}.ice.nc ${COMOUT}/${NET}.t${cyc}z.${meshID}.ice.nc


###############################################################################
# make .inp file for field

inpfile=${DATA}/ww3_prnc_ice.inp

cp ${PARMrwps}/ww3_prnc_ice.inp.tmpl ${inpfile}

sed -i "s|NET|${NET}|g" ${inpfile}
sed -i "s|CYC|${cyc}|g" ${inpfile}
sed -i "s|MESHID|${meshID}|g" ${inpfile}
sed -i "s|PDY|${PDY}|g" ${inpfile}

cp $inpfile ${COMOUT}/

###############################################################################
# run ww3_prnc tp create field.ww3 and times.FLD files
# TODO: copy mod_def.ww3 files to RWPS/fix directory for each mesh
cp ${mod_def_dir}/rwps.${meshID}.mod_def.ww3 ${DATA}/mod_def.ww3

cp $inpfile ${DATA}/ww3_prnc.inp
${EXECrwps}/waveprnc
export err=$?; err_chk

cp ice.ww3 ${COMOUT}/
cp times.ICE ${COMOUT}/
cp $inpfile ${COMOUT}/

msg="JOB $job HAS COMPLETED NORMALLY."
postmsg "$msg"
