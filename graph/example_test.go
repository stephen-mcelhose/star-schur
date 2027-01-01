package graph_test

import (
	"fmt"

	"github.com/stephen-mcelhose/star-schur/graph"
)

func ExampleBuildWeightedLaplacian() {
	// Two boundary nodes (1, 3) connected through one interior node (2) with unit conductances.
	capturing := graph.CapturingStates{1, 3}
	undirectedEdges := []graph.UndirectedEdge{
		{NodeA: 1, NodeB: 2, Weight: 2.0},
		{NodeA: 2, NodeB: 3, Weight: 2.0},
	}

	systemGraph, err := graph.BuildWeightedLaplacian(capturing, undirectedEdges, nil)
	if err != nil {
		panic(err)
	}

	fmt.Printf("Family: %s, Capturing: %v, Directed entries: %d\n",
		systemGraph.OperatorFamily, systemGraph.CapturingStates, len(systemGraph.Edges))
	// Output:
	// Family: equilibrium_linear_schur, Capturing: [1 3], Directed entries: 8
}

func ExampleBoundaryOperator_At() {
	operator := graph.BoundaryOperator{
		OperatorFamily:  graph.OperatorFamilyEquilibrium,
		CapturingStates: graph.CapturingStates{10, 20},
		Values: [][]float64{
			{1.0, -1.0},
			{-1.0, 1.0},
		},
	}

	coupling, ok := operator.At(10, 20)
	_, missing := operator.At(10, 99)

	fmt.Printf("L(10,20)=%.1f (found=%v), L(10,99) found=%v\n", coupling, ok, missing)
	// Output:
	// L(10,20)=-1.0 (found=true), L(10,99) found=false
}
