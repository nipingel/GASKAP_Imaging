#!/bin/bash
#
# set_phase_centre.sh
# execution script to shift phase centre of ASKAP measurement sets to user specified value

##  set measurement set nam, RA, and DEC strings
ms_name=$1
sbid=$2
ra_str=$3
dec_str=$4
config_file=$5

## centre of this beam: the paf.beam_pointings entry at the set's line in measurement-set-names.txt
line=$(grep -nxF "${ms_name}" measurement-set-names.txt | cut -d: -f1)
read -r beam_ra beam_dec < <(sed -n 's/^paf\.beam_pointings *= *\[\(.*\)\].*/\1/p' ${config_file} | xargs -n2 | sed -n "${line:?}p")

## change directory to where measurement sets are stored in staging area
cd /projects/vla-processing/GASKAP-HI/measurement_sets/${sbid} 

## ASKAP's baseline coordinates leave out annual aberration and chgcentre's include it, so moving from the delivered ones shifts the sky by up to 20.5 arcsec.
## Rewrite them at the beam centre first (no visibility changes). The marker stops a rerun from doing this to a set that has already been moved.
if [ ! -e ${ms_name}/uvw_rewritten ]; then
	chgcentre -only-uvw -f ${ms_name} ${beam_ra:?} ${beam_dec:?} || exit 1
	touch ${ms_name}/uvw_rewritten
fi

## change the phase centre
chgcentre ${ms_name} ${ra_str} ${dec_str}
