# Median of Medians

> **In one line:** median of medians picks a provably good pivot (the median of group-of-5 medians) so selection runs in O(n) even in the worst case.

**Module 2 · Selection** · ⏱ 12 min · After: Selection & Quickselect

## Why it matters
Quickselect is O(n) on average but can be O(n²). The Blum-Floyd-Pratt-Rivest-Tarjan (1973) algorithm guarantees linear time. It is a beautiful example of divide and conquer with careful recurrence analysis, and it appears in theory interviews and exams.

## The algorithm (SELECT)
1. Split the n elements into groups of **5**.
2. Find the median of each group (sort 5 items: constant time).
3. **Recursively** find the median of these ⌈n/5⌉ medians → pivot M.
4. Partition around M.
5. Recurse into the side containing k (as in quickselect).

## Why the pivot is good
At least half of the group medians are ≥ M, and each of those groups has 3 elements ≥ its median. So at least about **3n/10** elements are ≥ M (and symmetrically ≤ M). The larger side has at most **7n/10** elements.

```text
T(n) ≤ T(n/5) + T(7n/10) + O(n)
since 1/5 + 7/10 = 9/10 < 1, T(n) = O(n)
```

## Implementation
```java
static int select(int[] a, int lo, int hi, int k) {      // k-th smallest in a[lo..hi], 0-based absolute
    while (true) {
        if (hi - lo < 5) {
            java.util.Arrays.sort(a, lo, hi + 1);
            return a[k];
        }
        int pivot = medianOfMedians(a, lo, hi);
        int p = partitionAround(a, lo, hi, pivot);
        if (k == p) return a[p];
        if (k < p) hi = p - 1; else lo = p + 1;
    }
}

static int medianOfMedians(int[] a, int lo, int hi) {
    int write = lo;
    for (int g = lo; g <= hi; g += 5) {                   // median of each group of 5
        int gEnd = Math.min(g + 4, hi);
        java.util.Arrays.sort(a, g, gEnd + 1);
        int med = g + (gEnd - g) / 2;
        int t = a[write]; a[write] = a[med]; a[med] = t;  // gather medians at the front
        write++;
    }
    int mid = lo + (write - lo - 1) / 2;
    return select(a, lo, write - 1, mid);                 // median of the medians (recursive)
}

static int partitionAround(int[] a, int lo, int hi, int pivotValue) {
    for (int i = lo; i <= hi; i++)                        // move the pivot value to the end
        if (a[i] == pivotValue) { int t = a[i]; a[i] = a[hi]; a[hi] = t; break; }
    int store = lo;
    for (int i = lo; i < hi; i++)
        if (a[i] < pivotValue) { int t = a[i]; a[i] = a[store]; a[store] = t; store++; }
    int t = a[store]; a[store] = a[hi]; a[hi] = t;
    return store;
}
// int[] a = {9, 1, 8, 2, 7, 3, 6, 4, 5, 0, 11, 10}; select(a, 0, a.length - 1, 5) → 5
```

## Why groups of 5?
| Group size | Recurrence | Linear? |
|---|---|---|
| 3 | T(n/3) + T(2n/3) + n | ❌ O(n log n) |
| **5** | T(n/5) + T(7n/10) + n | ✅ |
| 7 | T(n/7) + T(5n/7) + n | ✅ (more work per group) |

## In practice
The constant factor is large (~5× quickselect), so libraries use randomised quickselect or **introselect** (quickselect that falls back to median of medians when progress is poor). C++'s `std::nth_element` is introselect.

## Related: finding both min and max
Compare elements in pairs: the smaller against the current min, the larger against the max → **3n/2 comparisons** instead of 2n.
```java
static int[] minMax(int[] a) {
    int min = Integer.MAX_VALUE, max = Integer.MIN_VALUE, i = 0;
    if (a.length % 2 == 1) { min = max = a[0]; i = 1; }
    for (; i + 1 < a.length; i += 2) {
        int s = Math.min(a[i], a[i + 1]), l = Math.max(a[i], a[i + 1]);   // 1 comparison
        if (s < min) min = s;                                            // 1
        if (l > max) max = l;                                            // 1
    }
    return new int[] {min, max};
}
```

## Common mistakes
- **Thinking groups of 3 work** (they don't give linear time).
- **Forgetting the recursion for the median of medians**, sorting the medians instead (that's O(n log n)).

## Remember it
> **"Fives, medians, median of those: a pivot that never fails badly."**

## Mind map
```text
Median of medians
├── groups of 5 → medians → recursive median = pivot
├── pivot beats ≥ 3n/10 elements on each side
├── T(n) ≤ T(n/5) + T(7n/10) + O(n) = O(n) worst case
├── groups of 3 fail; 5 or 7 work
├── large constant → introselect in practice
└── bonus: min & max in 3n/2 comparisons
```

## Practice
Why does 1/5 + 7/10 < 1 imply linear time?

**Solution**
```text
Total work per level shrinks geometrically: n, (9/10)n, (9/10)²n, ... which sums to 10n = O(n).
```

## Connects to
- Before: [Selection & Quickselect](assets/selection_algorithms.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 11 and 12, Searching; Selection Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
