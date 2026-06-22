#!/bin/bash
# Fator 1+3: escalabilidade + baseline do hyperthreading (= cores físicos por nó)
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --time=02:00:00
#SBATCH --output=logs/par_1n16p_%j.log

cd $SLURM_SUBMIT_DIR
source scripts/setup.sh

for run in 1 2 3; do
    echo "=== run $run ==="
    mpirun -np 16 ./bin/paralelo
done
