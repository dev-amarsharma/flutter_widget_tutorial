# Merge Sort

> **In one line:** merge sort splits the array in half, sorts each half recursively, then merges the two sorted halves; always O(n log n), stable, but needs O(n) extra memory.

**Module 3 · Fast sorts** · ⏱ 12 min · After: Shell Sort

## Why it matters
Merge sort is the textbook divide-and-conquer algorithm: predictable O(n log n), stable, perfect for linked lists and the basis of external sorting and Java's TimSort.

## How it works
1. **Divide:** split into two halves.
2. **Conquer:** sort each half recursively.
3. **Combine:** merge two sorted halves in linear time.
```text
[38, 27, 43, 3, 9, 82, 10]
split → [38, 27, 43, 3]          [9, 82, 10]
split → [38, 27] [43, 3]         [9, 82] [10]
merge → [27, 38] [3, 43]         [9, 82] [10]
merge → [3, 27, 38, 43]          [9, 10, 82]
merge → [3, 9, 10, 27, 38, 43, 82]
```

## Implementation
```java
static void mergeSort(int[] a) {
    int[] tmp = new int[a.length];             // allocate the buffer once
    sort(a, tmp, 0, a.length - 1);
}

static void sort(int[] a, int[] tmp, int lo, int hi) {
    if (lo >= hi) return;
    int mid = (lo + hi) >>> 1;
    sort(a, tmp, lo, mid);
    sort(a, tmp, mid + 1, hi);
    if (a[mid] <= a[mid + 1]) return;          // already in order: skip merge (adaptive tweak)
    merge(a, tmp, lo, mid, hi);
}

static void merge(int[] a, int[] tmp, int lo, int mid, int hi) {
    System.arraycopy(a, lo, tmp, lo, hi - lo + 1);
    int i = lo, j = mid + 1;
    for (int k = lo; k <= hi; k++) {
        if (i > mid)              a[k] = tmp[j++];   // left exhausted
        else if (j > hi)          a[k] = tmp[i++];   // right exhausted
        else if (tmp[j] < tmp[i]) a[k] = tmp[j++];
        else                      a[k] = tmp[i++];   // ties take the left → stable
    }
}
```

## Analysis
`T(n) = 2T(n/2) + Θ(n)` → **Θ(n log n)** in best, average and worst cases (Master Theorem, case 2). There are log₂ n levels, each doing O(n) merging.

| | Value |
|---|---|
| Time | Θ(n log n) always |
| Extra space | O(n) for arrays (+ O(log n) stack) |
| Stable | ✅ |
| In-place | ❌ (for arrays) |

## Bottom-up (iterative) merge sort
Merge runs of size 1, 2, 4, 8, ...; no recursion.
```java
static void mergeSortBottomUp(int[] a) {
    int n = a.length;
    int[] tmp = new int[n];
    for (int size = 1; size < n; size *= 2)
        for (int lo = 0; lo < n - size; lo += 2 * size)
            merge(a, tmp, lo, lo + size - 1, Math.min(lo + 2 * size - 1, n - 1));
}
```

## Merge sort on linked lists
No random access is needed: find the middle with fast/slow pointers, sort halves, merge by relinking. **O(n log n) time, O(log n) space**: the preferred way to sort a linked list.

## Counting inversions (bonus)
During merge, when `tmp[j] < tmp[i]`, every remaining left element (mid − i + 1 of them) forms an inversion with `tmp[j]`. Total inversions in O(n log n).

## Common mistakes
- **Allocating new arrays in every merge call**: correct but slow; reuse one buffer.
- **Using `<=` the wrong way**: taking from the right on ties breaks stability.

## Remember it
> **"Split until single, merge until whole."**

## Mind map
```text
Merge sort
├── divide in halves → sort → merge (two pointers)
├── T(n) = 2T(n/2) + n → Θ(n log n) always
├── stable, O(n) extra space, not in-place
├── variants: bottom-up, linked list (O(log n) space), skip merge if sorted
├── basis of TimSort and external sorting
└── bonus: count inversions while merging
```

## Practice
How many levels of recursion does merge sort have for n = 1024?

**Solution**
```text
log₂ 1024 = 10 levels of splitting (plus the single-element base level).
```

## Connects to
- Before: [Shell Sort](assets/shell_sort.md)
- Next: [Quick Sort](assets/quick_sort.md)
- Bridge to [Master Theorem](assets/master_theorem.md): T(n) = 2T(n/2) + n → O(n log n)
- Bridge to [Divide and Conquer](assets/divide_and_conquer.md): Split, sort halves, merge

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
