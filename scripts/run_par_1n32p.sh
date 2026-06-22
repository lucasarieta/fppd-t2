#!/bin/bash
# Fator 3: hyperthreading — oversubscription (2x cores físicos por nó)
#SBATCH --nodes=1
#SBATCH --ntasks=32
#SBATCH --time=02:00:00
#SBATCH --output=logs/par_1n32p_%j.log

cd $SLURM_SUBMIT_DIR
source scripts/setup.sh

for run in 1 2 3; do
    echo "=== run $run ==="
    mpirun -np 32 --oversubscribe ./bin/paralelo
done
