# Heap Sort

> **In one line:** heap sort builds a max-heap in O(n), then repeatedly swaps the root (max) to the end and sifts down; guaranteed O(n log n), in-place, not stable.

**Module 3 · Fast sorts** · ⏱ 10 min · After: Quick Sort

## Why it matters
Heap sort combines merge sort's guaranteed O(n log n) with quick sort's in-place memory use. It is the safety net inside introsort.

## How it works
1. **Build a max-heap** from the array (bottom-up heapify, O(n)).
2. Repeat n − 1 times: swap `a[0]` (the max) with the last element of the heap, shrink the heap by one, sift the new root down.
```text
[4, 10, 3, 5, 1]
build max-heap → [10, 5, 3, 4, 1]
swap 10↔1, sift → [5, 4, 3, 1 | 10]
swap 5↔1, sift  → [4, 1, 3 | 5, 10]
swap 4↔3, sift  → [3, 1 | 4, 5, 10]
swap 3↔1        → [1 | 3, 4, 5, 10]
```

## Implementation
```java
static void heapSort(int[] a) {
    int n = a.length;
    for (int i = n / 2 - 1; i >= 0; i--) siftDown(a, i, n);   // build max-heap: O(n)
    for (int end = n - 1; end > 0; end--) {
        int t = a[0]; a[0] = a[end]; a[end] = t;              // max to its final place
        siftDown(a, 0, end);                                  // restore heap on a[0..end-1]
    }
}

static void siftDown(int[] a, int i, int n) {
    int x = a[i];
    while (2 * i + 1 < n) {
        int child = 2 * i + 1;
        if (child + 1 < n && a[child + 1] > a[child]) child++;  // larger child
        if (a[child] <= x) break;
        a[i] = a[child];                                        // move child up
        i = child;
    }
    a[i] = x;
}
```

## Complexity
| | Value |
|---|---|
| Build heap | O(n) |
| n − 1 deletions | O(n log n) |
| Best / average / worst | **O(n log n)** |
| Space | O(1) (iterative sift) |
| Stable | ❌ |
| Adaptive | ❌ |

## Why isn't it always used?
- **Poor cache locality:** children at 2i + 1 jump around memory, so it is typically 2–3× slower than quick sort.
- **Not stable.**
- Great when you need a **worst-case guarantee with O(1) memory** (embedded systems, introsort fallback, real-time code).

## Partial sorting
Need only the k largest in order? Build the heap and do only k extractions: **O(n + k log n)**.

## Comparison of O(n log n) sorts
| | Merge | Quick | Heap |
|---|---|---|---|
| Worst case | n log n | n² | n log n |
| Extra space | O(n) | O(log n) | **O(1)** |
| Stable | ✅ | ❌ | ❌ |
| Real-world speed | Good | **Best** | Slower |

## Common mistakes
- **Using a min-heap for ascending order in place**: you'd need a max-heap so the largest goes to the end.
- **Sifting over the full array** instead of the shrinking heap size `end`.

## Remember it
> **"Heapify once, then pluck the max n times."**

## Mind map
```text
Heap sort
├── build max-heap bottom-up: O(n)
├── swap root to end, shrink, sift down: n × O(log n)
├── O(n log n) always, O(1) space
├── not stable, poor cache locality
└── uses: introsort fallback, partial sort (k largest)
```

## Practice
Sort descending with heap sort. What changes?

**Solution**
```text
Build a MIN-heap (flip the comparisons in siftDown). Each step moves the smallest to the end, giving descending order.
```

## Connects to
- Before: [Quick Sort](assets/quick_sort.md)
- Next: [Counting, Bucket & Radix Sort](assets/linear_sorting.md)
- Bridge to [Binary Heaps](assets/binary_heaps.md): Build a heap, then pop the max

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
