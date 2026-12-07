#!/bin/bash
types="mol ind"
scales="0 log10"

refs="virus no_virus no_virus_shunt virus_shunt no_virus_shunt_all virus_shunt_all no_virus_misc virus_misc no_virus_I virus_I virus_coexistence no_virus_dv2 no_virus_viral_params no_virus_shunt_all_100m"

for t in $types;
do
	for s in $scales;
	do
		for re in $refs;
		do	
			sbatch run_comparisons_3D_analysis_low_mem.sbatch $s $t int world $re 0;
		done
	done
done
