#!/bin/bash

set -o pipefail

cd /home/runner || exit 1

# Questa environment
export PATH=/usr/local/bin:/usr/bin:/bin:/tool/pandora64/bin:/usr/share/questa/questasim/linux_x86_64:$PATH
export CPLUS_INCLUDE_PATH=/usr/share/questa/questasim/interfaces/include
export SALT_LICENSE_SERVER=1717@10.116.0.5
export EDATOOL=questa
export QUESTA_HOME=/usr/share/questa/questasim/
export HOME=/home/runner
export UVM_HOME=/playground_lib/uvm-1.2

echo "======================================"
echo "       UVM RAL AUTOMATION"
echo "======================================"

echo "[1] Starting QuestaSim..."

qrun -batch -access=rw+/. \
     -uvmhome uvm-1.2 \
     -timescale 1ns/1ns \
     -mfcu design.sv testbench.sv \
     -voptargs=+acc=npr \
     +UVM_TESTNAME=ral_extended_test \
     -do "run -all; exit" \
     2>&1 | tee sim.log

SIM_STATUS=${PIPESTATUS[0]}

echo ""
echo "[2] Running Python RAL analyzer..."

python3 ral_analyzer.py sim.log "$SIM_STATUS"
ANALYZER_STATUS=$?

echo ""
echo "======================================"
echo "Simulation exit status: $SIM_STATUS"
echo "Analyzer exit status:   $ANALYZER_STATUS"
echo "======================================"

exit "$ANALYZER_STATUS"
