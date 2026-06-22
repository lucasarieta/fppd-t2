package main

import (
	"flag"
	"fmt"
	"math/rand"
	"time"
)

const seed = 32

func main() {
	n := flag.Int("n", 5000, "dimensão da matriz")
	flag.Parse()
	N := *n

	rng := rand.New(rand.NewSource(seed))
	A := make([]float64, N*N)
	B := make([]float64, N*N)
	for i := range A {
		A[i] = rng.Float64()
	}
	for i := range B {
		B[i] = rng.Float64()
	}

	C := make([]float64, N*N)

	start := time.Now()
	for i := 0; i < N; i++ {
		for k := 0; k < N; k++ {
			aik := A[i*N+k]
			for j := 0; j < N; j++ {
				C[i*N+j] += aik * B[k*N+j]
			}
		}
	}
	elapsed := time.Since(start)

	fmt.Printf("N=%d tempo=%.3fs\n", N, elapsed.Seconds())
	fmt.Printf("cantos: C[0][0]=%.6f C[0][N-1]=%.6f C[N-1][0]=%.6f C[N-1][N-1]=%.6f\n",
		C[0], C[N-1], C[(N-1)*N], C[N*N-1])

	var checksum float64
	for _, v := range C {
		checksum += v
	}
	fmt.Printf("checksum=%.6f\n", checksum)
}
