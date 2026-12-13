# Insertion Sort

> **In one line:** insertion sort grows a sorted prefix by inserting each new element into its correct spot, shifting larger ones right; O(n²) worst case but O(n) on nearly sorted data, stable and in-place.

**Module 2 · Simple sorts** · ⏱ 8 min · After: Selection Sort

## Why it matters
Insertion sort is the best simple sort: stable, in-place, adaptive and very fast for small or nearly sorted arrays. That's why TimSort and introsort switch to it for small runs.

## How it works
Like sorting playing cards in your hand: take the next card, slide it left past bigger cards, drop it in place.
```text
[5, 2, 4, 6, 1, 3]
i=1: 2 → [2, 5 | 4, 6, 1, 3]
i=2: 4 → [2, 4, 5 | 6, 1, 3]
i=3: 6 → [2, 4, 5, 6 | 1, 3]
i=4: 1 → [1, 2, 4, 5, 6 | 3]
i=5: 3 → [1, 2, 3, 4, 5, 6]
```

## Implementation
```java
static void insertionSort(int[] a) {
    for (int i = 1; i < a.length; i++) {
        int key = a[i];
        int j = i - 1;
        while (j >= 0 && a[j] > key) {   // shift bigger elements right
            a[j + 1] = a[j];
            j--;
        }
        a[j + 1] = key;                  // drop the key into the gap
    }
}
```
Shifting (one write) instead of swapping (three writes) makes it faster.

## Complexity
| Case | Time |
|---|---|
| Best (sorted) | **O(n)**: one comparison per element |
| Average | O(n²) (~n²/4 comparisons) |
| Worst (reversed) | O(n²) |
| Nearly sorted (k inversions) | O(n + k) |
| Space | O(1) |
| Stable | ✅ (`>` not `>=`) |
| Online | ✅ Can sort a stream as items arrive |

## Why use it
- Fastest in practice for small n (≈ 16–32), thanks to low overhead.
- Used inside **TimSort** (Java `List.sort`, Python) and introsort for small partitions.
- Great when data is almost sorted (e.g. appending a few items to a sorted list).

## Binary insertion sort
Use binary search to find the slot: comparisons drop to O(n log n), but shifts remain O(n²).
```java
static void binaryInsertionSort(int[] a) {
    for (int i = 1; i < a.length; i++) {
        int key = a[i], lo = 0, hi = i;
        while (lo < hi) {                     // first index with a[idx] > key (keeps stability)
            int mid = (lo + hi) >>> 1;
            if (a[mid] <= key) lo = mid + 1; else hi = mid;
        }
        System.arraycopy(a, lo, a, lo + 1, i - lo);   // shift block right
        a[lo] = key;
    }
}
```

## Insertion sort on a linked list
Works in O(n²) with no shifting: just relink nodes into a sorted result list.

## Comparison with other simple sorts
| | Bubble | Selection | Insertion |
|---|---|---|---|
| Best | O(n) | O(n²) | O(n) |
| Stable | ✅ | ❌ | ✅ |
| Writes | Many | Few | Moderate |
| Practical speed | Slowest | Medium | **Fastest** |

## Common mistakes
- **`j > 0` instead of `j >= 0`**: never places an element at index 0.
- **`a[j] >= key`** breaks stability.

## Remember it
> **"Pick the next card, slide it left until it fits."**

## Mind map
```text
Insertion sort
├── sorted prefix grows by one each step
├── shift bigger elements right, insert key
├── O(n) sorted, O(n + inversions) nearly sorted, O(n²) worst
├── stable, in-place, online
├── binary insertion: fewer comparisons, same shifts
└── used inside TimSort / introsort for small runs
```

## Practice
How many shifts does insertion sort make on `[2, 3, 4, 5, 1]`?

**Solution**
```text
4 shifts: only the 1 moves, past four bigger elements (4 inversions).
```

## Connects to
- Before: [Selection Sort](assets/selection_sort.md)
- Next: [Shell Sort](assets/shell_sort.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
