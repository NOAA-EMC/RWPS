#!/bin/bash

## script to remove binary files from run and save restart file for "start date plus one day"

cd ${COMOUT}

export PDY=${1}
export cyc=${2}
export meshID=${3}

module load prod_util/2.0.14

N=7
PDYstop=$(finddate.sh $PDY d+$N) 
PDYplus1=$(finddate.sh $PDY d+1)
PDYminus1=$(finddate.sh $PDY d-1)

mv $PDYplus1.000000.restart.ww3 $PDYplus1.000000.restart.ww3.tmp
rm 20*.ww3
rm out_grd.ww3
mv $PDYplus1.000000.restart.ww3.tmp $PDYplus1.000000.restart.ww3

