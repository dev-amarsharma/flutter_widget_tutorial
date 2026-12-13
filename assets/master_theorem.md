# Master Theorem

> **In one line:** for divide-and-conquer recurrences T(n) = aT(n/b) + Θ(n^k logᵖ n), compare a with b^k to read off the answer without solving the recurrence by hand.

**Module 3 · Recurrences** · ⏱ 14 min · After: Space Complexity

## Why it matters
Recursive algorithms (merge sort, binary search, Karatsuba) describe their cost with **recurrences**. The Master Theorem turns most of them into a Big-O in one line.

## Writing a recurrence
```java
static void mergeSort(int[] a, int lo, int hi) {   // T(n)
    if (hi - lo < 1) return;                       // base: Θ(1)
    int mid = (lo + hi) >>> 1;
    mergeSort(a, lo, mid);                         // T(n/2)
    mergeSort(a, mid + 1, hi);                     // T(n/2)
    merge(a, lo, mid, hi);                         // Θ(n)
}
// T(n) = 2T(n/2) + Θ(n)
```
In general: **a** subproblems, each of size **n/b**, plus **f(n)** work to split and combine.

## The theorem (Karumanchi's form)
For `T(n) = a·T(n/b) + Θ(n^k · logᵖ n)` with `a ≥ 1`, `b > 1`, `k ≥ 0`, real `p`:

| Case | Condition | Result |
|---|---|---|
| 1 | a > b^k | T(n) = Θ(n^(log_b a)) |
| 2a | a = b^k and p > −1 | T(n) = Θ(n^(log_b a) · log^(p+1) n) |
| 2b | a = b^k and p = −1 | T(n) = Θ(n^(log_b a) · log log n) |
| 2c | a = b^k and p < −1 | T(n) = Θ(n^(log_b a)) |
| 3a | a < b^k and p ≥ 0 | T(n) = Θ(n^k · logᵖ n) |
| 3b | a < b^k and p < 0 | T(n) = Θ(n^k) |

**Intuition:** compare the work at the leaves (`n^(log_b a)`) with the work at the root (`n^k`).
- Leaves win (case 1): the bottom of the recursion tree dominates.
- Tie (case 2): every level does the same work, multiply by the number of levels (log n).
- Root wins (case 3): the top-level combine step dominates.

## Worked examples
| Recurrence | a, b, k, p | Compare | Answer |
|---|---|---|---|
| T(n) = 2T(n/2) + n (merge sort) | 2, 2, 1, 0 | 2 = 2¹ | Θ(n log n) |
| T(n) = T(n/2) + 1 (binary search) | 1, 2, 0, 0 | 1 = 2⁰ | Θ(log n) |
| T(n) = 4T(n/2) + n | 4, 2, 1, 0 | 4 > 2 | Θ(n²) |
| T(n) = 3T(n/2) + n² | 3, 2, 2, 0 | 3 < 4 | Θ(n²) |
| T(n) = 2T(n/2) + n log n | 2, 2, 1, 1 | 2 = 2 | Θ(n log² n) |
| T(n) = 7T(n/2) + n² (Strassen) | 7, 2, 2, 0 | 7 > 4 | Θ(n^2.81) |
| T(n) = 3T(n/2) + n (Karatsuba) | 3, 2, 1, 0 | 3 > 2 | Θ(n^1.58) |

## Subtract-and-conquer recurrences
For `T(n) = a·T(n − b) + O(n^k)`:
| Condition | Result |
|---|---|
| a < 1 | O(n^k) |
| a = 1 | O(n^(k+1)) |
| a > 1 | O(n^k · a^(n/b)) |

Examples: `T(n) = T(n−1) + 1` → O(n) (factorial). `T(n) = 2T(n−1) + 1` → O(2ⁿ) (Towers of Hanoi).

## When it doesn't apply
- Uneven splits like `T(n) = T(n/3) + T(2n/3) + n`: use a **recursion tree** (answer Θ(n log n)).
- `a < 1`, or non-polynomial f(n) like `2ⁿ`: the conditions fail.
- Then use **guess and confirm**: guess a bound, prove it by induction.

## Common mistakes
- **Mixing up a and b.** `a` = number of recursive calls; `b` = factor the size shrinks by.
- **Forgetting the combine cost.** `T(n) = 2T(n/2) + 1` (Θ(n)) is very different from `+ n` (Θ(n log n)).

## Remember it
> **"Leaves vs root: compare a with b^k."** Bigger a → leaves win; equal → add a log; smaller → root wins.

## Mind map
```text
T(n) = a·T(n/b) + n^k logᵖ n
├── a > b^k → Θ(n^log_b a)          (leaves dominate)
├── a = b^k → Θ(n^k log^(p+1) n)    (balanced, p > -1)
├── a < b^k → Θ(n^k logᵖ n)         (root dominates, p ≥ 0)
├── subtract & conquer: T(n) = aT(n-b) + n^k
└── otherwise: recursion tree / guess & confirm
```

## Practice
Solve: (1) `T(n) = 16T(n/4) + n` (2) `T(n) = 2T(n/2) + n/log n` (3) `T(n) = T(n/2) + n²`.

**Solution**
```text
1. a = 16, b^k = 4 → a > b^k → Θ(n^log₄16) = Θ(n²)
2. a = 2 = b^k, p = -1 → Θ(n log log n)
3. a = 1 < b^k = 4, p = 0 → Θ(n²)
```

## Connects to
- Before: [Space Complexity](assets/space_complexity.md)
- Next: [Amortized Analysis](assets/amortized_analysis.md)
- Bridge to [Merge Sort](assets/merge_sort.md): T(n) = 2T(n/2) + n → O(n log n)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
