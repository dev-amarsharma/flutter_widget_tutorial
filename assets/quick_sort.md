# Quick Sort

> **In one line:** quick sort picks a pivot, partitions smaller elements to its left and larger to its right, then recursively sorts both sides; O(n log n) on average, O(n²) worst case, in-place and very fast in practice.

**Module 3 · Fast sorts** · ⏱ 14 min · After: Merge Sort

## Why it matters
Quick sort is usually the fastest general-purpose comparison sort thanks to cache-friendly in-place partitioning. Java's `Arrays.sort(int[])` uses a dual-pivot quick sort.

## How it works
1. Choose a **pivot**.
2. **Partition:** rearrange so elements < pivot come before it and elements > pivot after it. The pivot is now in its final place.
3. Recursively sort the two parts.

## Lomuto partition (simple)
```java
static void quickSort(int[] a, int lo, int hi) {
    if (lo >= hi) return;
    int p = partition(a, lo, hi);
    quickSort(a, lo, p - 1);
    quickSort(a, p + 1, hi);
}

static int partition(int[] a, int lo, int hi) {
    int pivot = a[hi];                          // last element as pivot
    int i = lo;                                 // a[lo..i-1] < pivot
    for (int j = lo; j < hi; j++) {
        if (a[j] < pivot) { swap(a, i, j); i++; }
    }
    swap(a, i, hi);                             // pivot to its final place
    return i;
}

static void swap(int[] a, int i, int j) { int t = a[i]; a[i] = a[j]; a[j] = t; }
```
```text
[10, 80, 30, 90, 40, 50, 70], pivot 70
→ [10, 30, 40, 50, 70, 90, 80]   pivot at index 4
```

## Hoare partition (fewer swaps)
```java
static int hoare(int[] a, int lo, int hi) {
    int pivot = a[(lo + hi) >>> 1];
    int i = lo - 1, j = hi + 1;
    while (true) {
        do i++; while (a[i] < pivot);
        do j--; while (a[j] > pivot);
        if (i >= j) return j;                   // then recurse on [lo, j] and [j+1, hi]
        swap(a, i, j);
    }
}
```

## Analysis
| Case | When | Time |
|---|---|---|
| Best | Pivot splits evenly | O(n log n) |
| Average | Random pivots | O(n log n) (~1.39 n log₂ n comparisons) |
| Worst | Pivot is min or max every time (sorted input + last-element pivot) | **O(n²)** |
| Space | Recursion depth | O(log n) average, O(n) worst |
| Stable | | ❌ |

`T(n) = T(k) + T(n − k − 1) + n`; balanced → 2T(n/2) + n; worst → T(n − 1) + n.

## Avoiding the worst case
- **Random pivot:** `swap(a, lo + rnd.nextInt(hi - lo + 1), hi)` before partitioning.
- **Median of three:** pivot = median of first, middle, last.
- **Recurse into the smaller side first, loop on the larger** → stack depth O(log n) guaranteed.
- **Introsort:** switch to heap sort if recursion gets too deep (C++ `std::sort`).
- **Insertion sort for small partitions** (≈ 16 elements).

## Many duplicates: 3-way partition (Dutch national flag)
```java
static void quick3(int[] a, int lo, int hi) {
    if (lo >= hi) return;
    int lt = lo, gt = hi, i = lo + 1, v = a[lo];
    while (i <= gt) {
        if (a[i] < v) swap(a, lt++, i++);
        else if (a[i] > v) swap(a, i, gt--);
        else i++;
    }
    quick3(a, lo, lt - 1);                     // a[lt..gt] == v are done
    quick3(a, gt + 1, hi);
}
```
All-equal input becomes O(n) instead of O(n²).

## Quick sort vs merge sort
| | Quick | Merge |
|---|---|---|
| Average | O(n log n), smaller constant | O(n log n) |
| Worst | O(n²) | O(n log n) |
| Space | O(log n) | O(n) |
| Stable | ❌ | ✅ |
| Cache | Excellent | Good |
| Linked lists | Poor | Excellent |

## Common mistakes
- **Last-element pivot on sorted data** → O(n²) and possible `StackOverflowError`.
- **Off-by-one in Hoare** (recurse on `[lo, j]` and `[j + 1, hi]`, not `p − 1`).

## Remember it
> **"Pick a pivot, small left, big right, repeat."**

## Mind map
```text
Quick sort
├── pivot → partition → recurse both sides
├── Lomuto (simple) / Hoare (fewer swaps)
├── avg O(n log n), worst O(n²), O(log n) stack, not stable
├── fixes: random pivot, median-of-3, smaller side first, introsort
├── 3-way partition for duplicates
└── Java: dual-pivot quicksort for primitives
```

## Practice
Which input makes last-element-pivot quick sort take O(n²)?

**Solution**
```text
Already sorted (or reverse-sorted) input: every partition leaves n − 1 elements on one side.
```

## Connects to
- Before: [Merge Sort](assets/merge_sort.md)
- Next: [Heap Sort](assets/heap_sort.md)
- Bridge to [Selection & Quickselect](assets/selection_algorithms.md): Quickselect reuses partition

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
