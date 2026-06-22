# T2 — Multiplicação de Matrizes com MPI

## Estrutura

```
sequencial/   versão sequencial baseline
paralelo/     versão paralela com MPI (modelo Fases Paralelas)
scripts/      scripts de compilação e jobs SLURM
bin/          binários gerados (criado pelo compile.sh)
logs/         saídas dos jobs (criar antes de submeter)
```

## Compilação no cluster

```bash
# 1. Copie o projeto para o cluster (scp/rclone)
# 2. Compile ambas as versões (configura ambiente, cria bin/ e logs/, verifica corretude)
bash build.sh
```

O `build.sh` executa `go mod tidy` no módulo paralelo, baixando `github.com/mnlphlp/gompi` automaticamente, e verifica a corretude com N=200.

## Execução

### Teste rápido (login node, pequeno N para verificar corretude)

```bash
# Sequencial
./bin/sequencial

# Paralelo com 4 processos
mpirun -np 4 ./bin/paralelo
```

Os valores de `cantos` e `checksum` devem ser idênticos nas duas versões.

### Submissão de jobs no cluster (SLURM)

```bash
cd /caminho/para/fppd-t2

sbatch scripts/run_seq.sh          # baseline sequencial (3 runs)

sbatch scripts/run_par_1n2p.sh     # Fator 1: 1 nó, 2 processos
sbatch scripts/run_par_1n4p.sh     # Fator 1: 1 nó, 4 processos
sbatch scripts/run_par_1n8p.sh     # Fator 1: 1 nó, 8 processos
sbatch scripts/run_par_1n16p.sh    # Fator 1+3: 1 nó, 16 processos (= cores físicos)
sbatch scripts/run_par_1n32p.sh    # Fator 3: 1 nó, 32 processos (hyperthreading)

sbatch scripts/run_par_2n8p.sh     # Fator 2: 2 nós, 8 processos (comparar com 1n8p)
sbatch scripts/run_par_2n16p.sh    # Fator 2: 2 nós, 16 processos
sbatch scripts/run_par_4n16p.sh    # Fator 2: 4 nós, 16 processos (comparar com 1n16p)
```

> Máximo de 2 jobs na fila por usuário. Submeta em lotes.

## Modelo de paralelismo: Fases Paralelas

Todos os processos geram A e B independentemente com a mesma seed (42), eliminando a necessidade de broadcast das matrizes (~200 MB cada). Cada processo calcula seu bloco de linhas de C. O processo 0 coleta os blocos via `Send`/`Recv` e imprime os resultados.

**Decomposição:** por linhas de C. Processo `r` calcula linhas `[r*(N/P), (r+1)*(N/P))`. O último processo absorve as linhas restantes se `N % P != 0`.

## Verificação de corretude

Ambas as versões usam seed=42 e imprimem os 4 cantos de C e o checksum. Os valores devem ser idênticos.

## Parâmetros SLURM — ajuste conforme o cluster

| Parâmetro | Valor usado | Observação |
|-----------|-------------|------------|
| `--nodes` | 1–4 | Varia por experimento |
| `--ntasks` | 2–32 | Processos MPI totais |
| `--time` | Varia | Conforme tabela do enunciado |

Se o nó tiver número diferente de cores físicos, ajuste `run_par_1n16p.sh` e `run_par_1n32p.sh` para refletir o real (ex.: 8 físicos → 8p e 16p para Fator 3).
