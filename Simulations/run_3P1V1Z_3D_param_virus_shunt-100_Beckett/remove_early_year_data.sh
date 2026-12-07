#!/bin/bash

for u in $(seq 240 240 25920); do rm diags_mds_$1/*00000${u}.*;echo $u; echo ' ';done
