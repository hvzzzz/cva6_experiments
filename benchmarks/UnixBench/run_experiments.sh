#!/bin/sh

# ==============================================================================
#  CVA6 SINGLE-CORE BENCHMARK SUITE (UNIXBENCH)
#  Usage: ./run_experiments.sh [num_runs]   (default: 1)
# ==============================================================================

# --- Configuration ---
# Output directory
OUT_DIR="unixbench_single_results"
# Duration for time-based tests (seconds)
DUR=10
# Iterations for Whetstone (Floating point loops)
WHET_ITERS=3000000
# Number of repetitions (defaults to 1 if omitted)
NUM_RUNS="${1:-1}"

case "$NUM_RUNS" in
'' | *[!0-9]* | 0)
  echo "Usage: $0 [num_runs] (must be a positive integer)"
  exit 1
  ;;
esac

# --- Setup (runs once) ---
# Ensure we have permissions to read hardware counters
echo -1 >/proc/sys/kernel/perf_event_paranoid
mkdir -p "$OUT_DIR"

# --- Helper Function ---
# Usage: run_test "Benchmark_Name" "Command"
run_test() {
  NAME="$1"
  CMD="$2"

  echo "Running: $NAME (Experiment $RUN_ID/$NUM_RUNS)..."

  # 1. Print Start Delimiter for Parser
  echo ">>>BEGIN_TEST|$NAME" >>"$OUTFILE"

  # 2. Run the command and append stdout/stderr to file
  #$CMD >>"$OUTFILE" 2>&1
  $CMD 2>&1 | cat >>"$OUTFILE"

  # 3. Print End Delimiter
  echo ">>>END_TEST" >>"$OUTFILE"
  echo "" >>"$OUTFILE"
}

# --- Main Execution Loop ---
RUN_ID=1
while [ "$RUN_ID" -le "$NUM_RUNS" ]; do
  OUTFILE="$OUT_DIR/unixbench_${RUN_ID}.txt"

  echo "============================================="
  echo "   STARTING CVA6 SINGLE-CORE BENCHMARK SUITE"
  echo "   Experiment: $RUN_ID of $NUM_RUNS"
  echo "   Output File: $OUTFILE"
  echo "============================================="

  # Write Header Information
  echo "METADATA|Experiment|$RUN_ID" >"$OUTFILE"
  echo "METADATA|Date|$(date)" >>"$OUTFILE"
  echo "METADATA|Kernel|$(uname -r)" >>"$OUTFILE"
  echo "METADATA|CPU Info|" >>"$OUTFILE"
  cat /proc/cpuinfo >>"$OUTFILE"
  echo "=============================================" >>"$OUTFILE"

  # --- 1. Integer & CPU Intensive ---
  run_test "Arithmetic_Overhead" "./pgms/arithoh $DUR"
  run_test "Arithmetic_Register" "./pgms/register $DUR"
  run_test "Arithmetic_Short" "./pgms/short $DUR"
  run_test "Arithmetic_Int" "./pgms/int $DUR"
  run_test "Dhrystone" "./pgms/dhry2reg $DUR"

  # --- 2. Floating Point ---
  run_test "Arithmetic_Double" "./pgms/double $DUR"
  run_test "Whetstone" "./pgms/whetstone-double $WHET_ITERS"

  # --- 3. System & Memory ---
  run_test "Syscall_Mix" "./pgms/syscall $DUR mix"
  run_test "Syscall_GetPID" "./pgms/syscall $DUR getpid"
  run_test "Syscall_Exec" "./pgms/syscall $DUR exec"
  run_test "Pipe_Throughput" "./pgms/pipe $DUR"
  run_test "Context_Switching" "./pgms/context1 $DUR"

  RUN_ID=$((RUN_ID + 1))
done

echo "============================================="
echo "   SUITE COMPLETE ($NUM_RUNS run(s))"
echo "   Generated files: $OUT_DIR/unixbench_1.txt .. $OUT_DIR/unixbench_${NUM_RUNS}.txt"
echo "============================================="
