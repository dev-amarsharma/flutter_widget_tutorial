# Big-O, Omega and Theta

> **In one line:** Big-O gives an upper bound on growth, Omega (Ω) a lower bound and Theta (Θ) a tight bound, all ignoring constants for large n.

**Module 2 · Measuring cost** · ⏱ 12 min · After: Running Time & Rate of Growth

## Why it matters
"It takes about n² steps" needs a precise meaning. Asymptotic notation is the shared language every textbook, interviewer and library doc uses.

## Big-O: upper bound
`f(n) = O(g(n))` if there exist constants `c > 0` and `n₀` such that
```text
0 ≤ f(n) ≤ c·g(n)   for all n ≥ n₀
```
"f grows **no faster than** g."

Example: `f(n) = 3n + 8`. Choose `c = 4`, `n₀ = 8`: `3n + 8 ≤ 4n` when `n ≥ 8`. So `3n + 8 = O(n)`.

## Omega (Ω): lower bound
`f(n) = Ω(g(n))` if `0 ≤ c·g(n) ≤ f(n)` for all `n ≥ n₀`. "f grows **at least as fast as** g."

Example: `5n² + n = Ω(n²)` with `c = 5`, `n₀ = 1`.

## Theta (Θ): tight bound
`f(n) = Θ(g(n))` if `c₁·g(n) ≤ f(n) ≤ c₂·g(n)` for `n ≥ n₀`. Both O and Ω at once.

Example: `n²/2 − n/2 = Θ(n²)`.

| Notation | Bound | Think of it as |
|---|---|---|
| O(g) | Upper | f ≤ g (eventually, up to a constant) |
| Ω(g) | Lower | f ≥ g |
| Θ(g) | Tight | f = g |

## Why "asymptotic"?
We care about behaviour as `n → ∞`, like an asymptote in maths. Small inputs are fast anyway; the curve for huge n is what decides.

## Useful properties
- **Constants vanish:** `O(5n) = O(n)`.
- **Sum takes the max:** `O(n) + O(n²) = O(n²)`.
- **Product multiplies:** `O(n) · O(log n) = O(n log n)`.
- **Transitive:** if `f = O(g)` and `g = O(h)` then `f = O(h)`.
- **Transpose symmetry:** `f = O(g)` ⇔ `g = Ω(f)`.
- **Log bases don't matter:** `log₂ n = log₁₀ n / log₁₀ 2`, a constant factor.

## In Java code
```java
// Θ(1): one step no matter how big the array
static int first(int[] a) { return a[0]; }

// Θ(n): touches every element once
static long sum(int[] a) {
    long s = 0;
    for (int x : a) s += x;
    return s;
}

// O(n) but Ω(1): may stop early
static boolean contains(int[] a, int key) {
    for (int x : a) if (x == key) return true;
    return false;
}
```
`contains` is O(n) in the worst case and Ω(1) in the best case. Its worst case is Θ(n).

## Common mistakes
- **"Big-O means worst case."** Not exactly: O is an *upper bound* and can describe any case. We just usually apply it to the worst case.
- **Writing O(2n) or O(n² + n).** Simplify to O(n) and O(n²).
- **Saying binary search is O(n).** True but loose. The tight answer is Θ(log n). Interviewers want the tightest bound.

## Remember it
> **"O is the Ceiling, Ω is the Floor, Θ is the Room."** O caps from above, Ω props from below, Θ boxes it in.

## Mind map
```text
Asymptotic notation (n → ∞, ignore constants)
├── O(g)  upper bound   f ≤ c·g
├── Ω(g)  lower bound   f ≥ c·g
├── Θ(g)  tight bound   c₁g ≤ f ≤ c₂g
└── Rules
    ├── drop constants & lower terms
    ├── sum → max, product → multiply
    └── log base is irrelevant
```

## Practice
1. Prove `2n² + 3n = O(n²)` by choosing c and n₀.
2. Is `n³ = O(n²)`? Why?
3. Give Θ for `f(n) = 7n log n + 2n`.

**Solution**
```text
1. 2n² + 3n ≤ 2n² + 3n² = 5n² for n ≥ 1 → c = 5, n₀ = 1.
2. No. n³ / n² = n grows without bound, so no constant c works.
3. Θ(n log n).
```

## Connects to
- Before: [Running Time & Rate of Growth](assets/running_time_analysis.md)
- Next: [Analysing Loops & Code](assets/analyzing_loops.md)
- Bridge to [Binary Search](assets/binary_search.md): O(log n): halve the input each step

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
