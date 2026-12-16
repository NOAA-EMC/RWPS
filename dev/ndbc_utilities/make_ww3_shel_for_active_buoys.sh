#!/bin/bash

## Script makes a rwps ww3_shel.inp.tmpl with list of active ndbc wave buoys


python3 get_ndbc_buoy_list.py 
cat ww3_shel.inp.part1 ndbc_points.inp ww3_shel.inp.part2 > ww3_shel.inp.tmpl.test

echo "check file: ww3_shel.inp.tmpl.test and copy to HOMErwps/parm/ww3_shel.inp.tmpl if satisfactory"
