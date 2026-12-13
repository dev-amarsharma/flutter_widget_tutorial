# Algorithm Design Techniques

> **In one line:** algorithm design techniques are reusable strategies — brute force, greedy, divide and conquer, dynamic programming, backtracking — and choosing one depends on the structure of the problem.

**Module 1 · Overview** · ⏱ 8 min · Start here

## Why it matters
Most problems you meet are variations of problems already solved. Recognising which **technique** fits saves you from inventing an algorithm from scratch, and lets you predict its cost before writing code.

## Classifying algorithms
| By implementation | By design | By complexity |
|---|---|---|
| Recursive vs iterative | Brute force | Polynomial |
| Serial vs parallel | Greedy | Exponential |
| Deterministic vs randomized | Divide and conquer | |
| Exact vs approximate | Dynamic programming | |
| | Backtracking / branch and bound | |
| | Transform and conquer (presort, heapify) | |

## The techniques at a glance
| Technique | Core idea | Typical examples |
|---|---|---|
| Brute force | Try everything | Linear search, all subsets |
| Greedy | Take the locally best choice, never undo | Activity selection, Huffman, Dijkstra, Kruskal |
| Divide and conquer | Split into **independent** subproblems, combine | Merge sort, quick sort, binary search |
| Dynamic programming | Split into **overlapping** subproblems, store answers | Fibonacci, knapsack, LCS, edit distance |
| Backtracking | Build a solution step by step, undo dead ends | N-Queens, Sudoku, subsets |
| Randomized | Use randomness for expected speed | Randomized quick sort, Bloom filters |

## How to choose
```text
Can a locally best choice be proven safe (greedy-choice property)?  → Greedy
Do subproblems NOT overlap?                                          → Divide and conquer
Do subproblems overlap + optimal substructure?                       → Dynamic programming
Need all solutions / constraints prune the search?                   → Backtracking
Small input (n ≤ 20)?                                                → Brute force / bitmask
```

## Same problem, different techniques: Fibonacci
```java
static long fibNaive(int n) {                 // divide-and-conquer style: O(2^n)
    return n < 2 ? n : fibNaive(n - 1) + fibNaive(n - 2);
}

static long fibDp(int n) {                    // dynamic programming: O(n) time, O(1) space
    long a = 0, b = 1;
    for (int i = 0; i < n; i++) { long t = a + b; a = b; b = t; }
    return a;
}
```
The subproblems of Fibonacci **overlap** (fib(n−2) is needed twice), so plain divide and conquer explodes while DP is linear.

## Two key properties
- **Optimal substructure:** an optimal solution contains optimal solutions to subproblems (needed for greedy and DP).
- **Overlapping subproblems:** the same subproblems recur (DP pays off; D&C does not).

## Common mistakes
- **Using greedy without a proof**: it is fast but often wrong (coin change with coins {1, 3, 4} for 6).
- **Divide and conquer on overlapping subproblems** → exponential time.

## Remember it
> **"Greedy chooses, D&C splits, DP remembers, backtracking undoes."**

## Mind map
```text
Design techniques
├── brute force: try all
├── greedy: local best, never undo (needs proof)
├── divide & conquer: independent subproblems + combine
├── dynamic programming: overlapping subproblems + table
├── backtracking: build, prune, undo
└── properties: optimal substructure, overlapping subproblems
```

## Practice
Which technique fits "count ways to climb n stairs taking 1 or 2 steps"?

**Solution**
```text
Dynamic programming: ways(n) = ways(n−1) + ways(n−2); subproblems overlap.
```

## Connects to
- Next: [Greedy Algorithms](assets/greedy_algorithms.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
