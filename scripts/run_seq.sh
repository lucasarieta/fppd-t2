#!/bin/bash
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --time=16:00:00
#SBATCH --output=logs/seq_%j.log

cd $SLURM_SUBMIT_DIR
source scripts/setup.sh

for run in 1 2 3; do
    echo "=== run $run ==="
    ./bin/sequencial
done
