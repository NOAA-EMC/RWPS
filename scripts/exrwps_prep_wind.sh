#!/bin/sh
###############################################################################
# This script retrieves forecasts for wind for forecast date and cycle
# and processes the wind forecasts for a particular RWPS mesh.
# Binary forcing file wind.ww3 and forcing time record times.WND are
# written to the DATA directory.
###############################################################################

set -x

cd ${DATA}

# retrieve rrfs and nbm wind forecasts and exports as netcdf files
echo "retrieving winds from rrfs and nbm for rwps wind"
    
###############################################################################
# (A)
${USHrwps}/preprocess/nbm/make_nbm_wind.sh ${PDY} ${cyc} oc
export err=$?; err_chk
echo "retrieved winds from nbm oc domain"
echo "Not retrieving other nbm domain winds"
###############################################################################

###############################################################################
# (B)
${USHrwps}/preprocess/rrfs/make_rrfs_wind.sh ${PDY} ${cyc} na
export err=$?; err_chk
echo "retrieved winds from rrfs na domain"
###############################################################################

###############################################################################
# (C)
${USHrwps}/preprocess/rrfs/make_rrfs_wind.sh ${PDY} ${cyc} ak
export err=$?; err_chk
echo "retrieved winds from rrfs ak domain"
###############################################################################

###############################################################################
# (D)
${USHrwps}/preprocess/rrfs/make_rrfs_wind.sh ${PDY} ${cyc} pr
export err=$?; err_chk
echo "retrieved winds from rrfs pr domain"
###############################################################################

###############################################################################
# (E)
${USHrwps}/preprocess/rrfs/make_rrfs_wind.sh ${PDY} ${cyc} hi
export err=$?; err_chk
echo "retrieved winds from rrfs hi domain"
###############################################################################

###############################################################################
# (F)
${USHrwps}/preprocess/rrfs/make_rrfs_wind.sh ${PDY} ${cyc} conus
export err=$?; err_chk
echo "retrieved winds from rrfs conus domain"
###############################################################################

# Sections (A) through (F) can be executed in parallel but must all compleate 
# before running section (G)
    
###############################################################################
# (G)
echo "finished retrieving winds from rrfs and nbm for rwps wind"

${HOMErwps}/ush/preprocess/process_wind.sh
export err=$?; err_chk
###############################################################################

#move forcing files from $DATA to $COMOUT and rename 
mkdir -p ${COMOUT}
cp ${DATA}/${NET}.${meshID}.${PDY}.${cyc}.wind.nc ${COMOUT}/${NET}.t${cyc}z.${meshID}.wind.nc

###############################################################################
# make .inp file for field

inpfile=${DATA}/ww3_prnc_wind.inp

cp ${PARMrwps}/ww3_prnc_wind.inp.tmpl ${inpfile}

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

cp wind.ww3 ${COMOUT}/
cp times.WND ${COMOUT}/
cp $inpfile ${COMOUT}/

msg="JOB $job HAS COMPLETED NORMALLY."
postmsg "$msg"




