# Selection & Quickselect

> **In one line:** selection finds the k-th smallest element; quickselect partitions like quick sort but recurses into only one side, giving O(n) average time.

**Module 2 · Selection** · ⏱ 12 min · After: Searching Problems

## Why it matters
Medians, percentiles (p95 latency), top-k leaderboards and "k-th largest" questions need one element of the sorted order, not the whole sort.

## What is selection?
Find the **k-th smallest** element (k = 1 is the minimum, k = n is the maximum, k = ⌈n/2⌉ is the median).

## Approaches
| Approach | Time | Space |
|---|---|---|
| Sort, then index | O(n log n) | O(1)–O(n) |
| k passes of "find min" (partial selection sort) | O(nk) | O(1) |
| Heap of size k | O(n log k) | O(k) |
| **Quickselect** | **O(n) average**, O(n²) worst | O(1) iterative |
| Median of medians | O(n) worst | O(log n) |

## Quickselect
Partition around a pivot (as in quick sort). If the pivot lands at index k, done; otherwise continue in **one** side only.
```java
static int quickselect(int[] a, int k) {              // k is 0-based: k = 0 → smallest
    java.util.Random rnd = new java.util.Random();
    int lo = 0, hi = a.length - 1;
    while (true) {
        if (lo == hi) return a[lo];
        int p = partition(a, lo, hi, lo + rnd.nextInt(hi - lo + 1));
        if (k == p) return a[p];
        if (k < p) hi = p - 1; else lo = p + 1;
    }
}

static int partition(int[] a, int lo, int hi, int pivotIdx) {   // Lomuto with chosen pivot
    swap(a, pivotIdx, hi);
    int pivot = a[hi], i = lo;
    for (int j = lo; j < hi; j++) if (a[j] < pivot) swap(a, i++, j);
    swap(a, i, hi);
    return i;
}
static void swap(int[] a, int i, int j) { int t = a[i]; a[i] = a[j]; a[j] = t; }
// quickselect({7, 10, 4, 3, 20, 15}, 2) → 7 (3rd smallest)
```
**Average analysis:** n + n/2 + n/4 + … ≈ 2n → **O(n)**. A random pivot makes the O(n²) worst case very unlikely.

## k-th largest
k-th largest = (n − k)-th smallest (0-based). Or flip the comparison.

## Partial sorting: the k smallest in order
1. Quickselect the k-th smallest (O(n)); everything to its left is smaller.
2. Sort just those k: O(k log k). Total **O(n + k log k)**.

## Selection by sorting (amortized view)
If you'll answer many selection queries on the same data, sorting once (O(n log n)) makes each later query O(1).

## In Java
There's no built-in quickselect for arrays. Options:
- `PriorityQueue` of size k (O(n log k)).
- Sort and index for simplicity when n is small.
- Guava's `Ordering.leastOf(iterable, k)` for top-k.

## Common mistakes
- **Mixing 0-based and 1-based k.** Decide and document it.
- **Fixed first/last pivot on sorted input** → O(n²). Randomise.
- **Recursing on both sides** turns it back into quick sort (O(n log n)).

## Remember it
> **"Partition, then follow only the side that holds k."**

## Mind map
```text
Selection (k-th smallest)
├── sort + index: O(n log n)
├── heap of size k: O(n log k)
├── quickselect: partition, recurse one side → O(n) avg, O(n²) worst
│   └── random pivot
├── median of medians: O(n) worst (next lesson)
└── k smallest in order: select + sort k → O(n + k log k)
```

## Practice
Find the median of `{12, 3, 5, 7, 4, 19, 26}`.

**Solution**
```text
n = 7 → median is the 4th smallest (k = 3, 0-based). Sorted: 3 4 5 7 12 19 26 → 7.
```

## Connects to
- Before: [Searching Problems](assets/searching_problems.md)
- Next: [Median of Medians](assets/median_of_medians.md)
- Bridge to [Quick Sort](assets/quick_sort.md): Quickselect reuses partition

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 11 and 12, Searching; Selection Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
