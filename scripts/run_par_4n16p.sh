#!/bin/bash
# Fator 2: impacto de rede — comparar com run_par_1n16p e run_par_2n16p
#SBATCH --nodes=4
#SBATCH --ntasks=16
#SBATCH --time=04:00:00
#SBATCH --output=logs/par_4n16p_%j.log

cd $SLURM_SUBMIT_DIR
source scripts/setup.sh

for run in 1 2 3; do
    echo "=== run $run ==="
    mpirun -np 16 ./bin/paralelo
done
