# Complexity Classes (P, NP)

> **In one line:** complexity classes group problems by how hard they are: P can be solved in polynomial time, NP can be verified in polynomial time, and NP-complete problems are the hardest in NP — a fast algorithm for any one would solve them all.

**Module 1 · Theory** · ⏱ 12 min · Start here

## Why it matters
Before spending weeks hunting for a fast exact algorithm, you should know whether the problem is NP-hard. If it is, switch to approximation, heuristics, exponential algorithms for small inputs, or pseudo-polynomial DP.

## Decision problems
Complexity classes are defined for **yes/no** questions: "Is there a route shorter than 100 km?" rather than "What is the shortest route?". Optimisation versions are at least as hard.

## The main classes
| Class | Meaning | Examples |
|---|---|---|
| **P** | Solvable in polynomial time O(n^k) | Sorting, shortest path, MST, matching, primality (AKS) |
| **NP** | A "yes" answer has a certificate checkable in polynomial time | SAT, Hamiltonian cycle, subset sum, everything in P |
| **NP-hard** | At least as hard as every NP problem (may not be in NP) | Halting problem, TSP optimisation |
| **NP-complete** | In NP **and** NP-hard | SAT, 3-SAT, vertex cover, clique, 0/1 knapsack (decision), subset sum |
| **Co-NP** | "No" answers have short certificates | Tautology checking |

```text
            NP-hard
        ┌─────────────┐
        │ NP-complete │
  ┌─────┼─────────────┘
  │ NP  │
  │ ┌───┐
  │ │ P │   (assuming P ≠ NP)
  │ └───┘
  └─────┘
```
**P vs NP** is the most famous open problem in computer science. Most experts believe P ≠ NP.

## Verification vs solving
Checking a certificate is easy even when finding one seems hard:
```java
// Verify that `subset` (indices) of `a` sums to target: O(k)
static boolean verifySubsetSum(int[] a, int[] subset, int target) {
    long sum = 0;
    java.util.Set<Integer> seen = new java.util.HashSet<>();
    for (int i : subset) {
        if (i < 0 || i >= a.length || !seen.add(i)) return false;   // valid, distinct indices
        sum += a[i];
    }
    return sum == target;
}
```
Finding such a subset by brute force tries 2ⁿ subsets:
```java
static boolean subsetSumBrute(int[] a, int target) {      // O(2^n · n)
    for (int mask = 0; mask < (1 << a.length); mask++) {
        long s = 0;
        for (int i = 0; i < a.length; i++) if ((mask >> i & 1) == 1) s += a[i];
        if (s == target) return true;
    }
    return false;
}
```

## Reductions
Problem A **reduces** to B (A ≤ₚ B) if any instance of A can be converted in polynomial time into an instance of B with the same answer. Then B is at least as hard as A.
- Cook-Levin theorem: SAT is NP-complete (the first one).
- 3-SAT ≤ₚ Clique ≤ₚ Vertex cover ≤ₚ Subset sum ≤ₚ Knapsack…
- To prove a new problem X is NP-complete: show X ∈ NP and reduce a known NP-complete problem **to** X.

## Undecidable problems
Some problems have no algorithm at all. The **halting problem** ("does this program stop on this input?") is undecidable (Turing, 1936).

## What to do with an NP-hard problem
| Strategy | Example |
|---|---|
| Small n: exact exponential | Bitmask DP for TSP O(2ⁿ·n²), n ≤ 20 |
| Pseudo-polynomial DP | Knapsack O(nW) |
| Approximation with a guarantee | 2-approximation for vertex cover, Christofides for metric TSP (1.5) |
| Heuristics / local search | Genetic algorithms, simulated annealing |
| Special structure | 2-SAT and bipartite matching are in P |
| SAT / ILP solvers | Industrial tools handle huge real-world instances |

## Common mistakes
- **"NP means non-polynomial."** It means *nondeterministic polynomial*: P ⊆ NP.
- **Reducing in the wrong direction**: reduce the known hard problem to your problem.
- **Assuming hard in theory means hopeless in practice**: real instances are often solvable.

## Remember it
> **"P: easy to solve. NP: easy to check. NP-complete: the hardest ones you can still check."**

## Mind map
```text
Complexity classes
├── decision problems
├── P ⊆ NP; NP-complete = NP ∩ NP-hard
├── certificate + polynomial verifier defines NP
├── reductions: known hard ≤p new problem
├── Cook-Levin: SAT first NP-complete; halting problem undecidable
└── coping: approximation, heuristics, pseudo-poly DP, small-n exact
```

## Practice
Is "does this graph have a path between s and t?" in P?

**Solution**
```text
Yes: BFS answers it in O(V + E).
```

## Connects to
- Next: [Bit Manipulation](assets/bit_manipulation.md)
- Bridge to [Knapsack & Coin Change](assets/dp_knapsack.md): 0/1 knapsack is NP-hard, DP is pseudo-polynomial

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 20 and 21, Complexity Classes; Miscellaneous Concepts.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
