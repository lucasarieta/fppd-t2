#!/bin/bash
#SBATCH --nodes=1
#SBATCH --ntasks=8
#SBATCH --time=04:00:00
#SBATCH --output=logs/par_1n8p_%j.log

cd $SLURM_SUBMIT_DIR
source scripts/setup.sh

for run in 1 2 3; do
    echo "=== run $run ==="
    mpirun -np 8 ./bin/paralelo
done
