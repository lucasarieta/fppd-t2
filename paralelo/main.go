package main

import (
	"flag"
	"fmt"
	"math/rand"
	"time"

	mpi "github.com/mnlphlp/gompi"
)

const seed = 32

func main() {
	mpi.Init()
	defer mpi.Finalize()

	world := mpi.NewComm(true)
	rank := world.GetRank()
	size := world.GetSize()

	n := flag.Int("n", 5000, "dimensão da matriz")
	flag.Parse()
	N := *n

	// Todos os processos geram A e B com a mesma seed — sem broadcast necessário
	rng := rand.New(rand.NewSource(seed))
	A := make([]float64, N*N)
	B := make([]float64, N*N)
	for i := range A {
		A[i] = rng.Float64()
	}
	for i := range B {
		B[i] = rng.Float64()
	}

	rowsPerProc := N / size
	startRow := rank * rowsPerProc
	endRow := startRow + rowsPerProc
	if rank == size-1 {
		endRow = N
	}
	localRows := endRow - startRow

	var start time.Time
	if rank == 0 {
		start = time.Now()
	}

	localC := make([]float64, localRows*N)
	for i := 0; i < localRows; i++ {
		for k := 0; k < N; k++ {
			aik := A[(startRow+i)*N+k]
			for j := 0; j < N; j++ {
				localC[i*N+j] += aik * B[k*N+j]
			}
		}
	}

	if rank == 0 {
		C := make([]float64, N*N)
		copy(C[:localRows*N], localC)

		for r := 1; r < size; r++ {
			rStart := r * rowsPerProc
			rEnd := rStart + rowsPerProc
			if r == size-1 {
				rEnd = N
			}
			rRows := rEnd - rStart
			buf := make([]float64, rRows*N)
			world.Recv(&buf, r, 0)
			copy(C[rStart*N:(rStart+rRows)*N], buf)
		}

		elapsed := time.Since(start)

		fmt.Printf("N=%d procs=%d tempo=%.3fs\n", N, size, elapsed.Seconds())
		fmt.Printf("cantos: C[0][0]=%.6f C[0][N-1]=%.6f C[N-1][0]=%.6f C[N-1][N-1]=%.6f\n",
			C[0], C[N-1], C[(N-1)*N], C[N*N-1])

		var checksum float64
		for _, v := range C {
			checksum += v
		}
		fmt.Printf("checksum=%.6f\n", checksum)
	} else {
		world.Send(localC, 0, 0)
	}
}
