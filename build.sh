#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"

# Ambiente do cluster Atlântica
export PATH=/LADAPPs/Go/go-1.23.2/bin:$PATH
export PKG_CONFIG_PATH=/LADAPPs/OpenMPI/openmpi-4.1.1/lib/pkgconfig
export LD_LIBRARY_PATH=/LADAPPs/OpenMPI/openmpi-4.1.1/lib:$LD_LIBRARY_PATH

mkdir -p "$ROOT/bin" "$ROOT/logs"

echo "==> Compilando sequencial..."
cd "$ROOT/sequencial"
go build -o "$ROOT/bin/sequencial" .

echo "==> Compilando paralelo..."
cd "$ROOT/paralelo"
go mod tidy
go build -o "$ROOT/bin/paralelo" .

# Verificação de corretude rápida com N=200
echo ""
echo "==> Verificando corretude (N=200)..."
cd "$ROOT"

SEQ=$(./bin/sequencial -n 200)
PAR1=$(mpirun --oversubscribe -np 1 ./bin/paralelo -n 200)
PAR4=$(mpirun --oversubscribe -np 4 ./bin/paralelo -n 200)

echo "seq:  $(echo "$SEQ"  | grep checksum)"
echo "par1: $(echo "$PAR1" | grep checksum)"
echo "par4: $(echo "$PAR4" | grep checksum)"

CS_SEQ=$(echo "$SEQ"  | grep -o 'checksum=[^ ]*')
CS_PAR1=$(echo "$PAR1" | grep -o 'checksum=[^ ]*')
CS_PAR4=$(echo "$PAR4" | grep -o 'checksum=[^ ]*')

if [ "$CS_SEQ" = "$CS_PAR1" ] && [ "$CS_SEQ" = "$CS_PAR4" ]; then
    echo "✓ OK — resultados idênticos"
else
    echo "✗ ERRO — checksums divergem!" && exit 1
fi

echo ""
echo "==> Binários prontos: bin/sequencial  bin/paralelo"
echo ""
echo "Para submeter os experimentos (a partir de $ROOT):"
echo "  sbatch scripts/run_seq.sh"
echo "  sbatch scripts/run_par_1n2p.sh"
echo "  sbatch scripts/run_par_1n4p.sh"
echo "  sbatch scripts/run_par_1n8p.sh"
echo "  sbatch scripts/run_par_1n16p.sh"
echo "  sbatch scripts/run_par_1n32p.sh"
echo "  sbatch scripts/run_par_2n8p.sh"
echo "  sbatch scripts/run_par_2n16p.sh"
echo "  sbatch scripts/run_par_4n16p.sh"
echo "  squeue -u \$USER"
