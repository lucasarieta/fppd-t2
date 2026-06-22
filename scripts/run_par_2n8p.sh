#!/bin/bash
# Fator 2: impacto de rede — comparar com run_par_1n8p (mesmo np, nós diferentes)
#SBATCH --nodes=2
#SBATCH --ntasks=8
#SBATCH --time=08:00:00
#SBATCH --output=logs/par_2n8p_%j.log

cd $SLURM_SUBMIT_DIR
source scripts/setup.sh

for run in 1 2 3; do
    echo "=== run $run ==="
    mpirun -np 8 ./bin/paralelo
done
