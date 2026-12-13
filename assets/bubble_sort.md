# Bubble Sort

> **In one line:** bubble sort repeatedly swaps adjacent out-of-order pairs so the largest remaining element 'bubbles' to the end each pass; O(n²), but O(n) on sorted input with an early-exit flag.

**Module 2 · Simple sorts** · ⏱ 8 min · After: Sorting Basics

## Why it matters
Bubble sort is rarely used in production, but it is the simplest sorting algorithm to understand and a great first exercise in loop invariants and optimisation.

## How it works
Compare neighbours left to right; swap when the left one is bigger. After pass i, the last i elements are in their final place.
```text
[5, 1, 4, 2, 8]
pass 1: 1 5 4 2 8 → 1 4 5 2 8 → 1 4 2 5 8 → 1 4 2 5 8   (8 settled)
pass 2: 1 4 2 5 | 8 → 1 2 4 5 | 8                       (5 settled)
pass 3: no swaps → stop early
```

## Implementation with early exit
```java
static void bubbleSort(int[] a) {
    int n = a.length;
    for (int pass = 0; pass < n - 1; pass++) {
        boolean swapped = false;
        for (int i = 0; i < n - 1 - pass; i++) {      // last `pass` items are already in place
            if (a[i] > a[i + 1]) {
                int t = a[i]; a[i] = a[i + 1]; a[i + 1] = t;
                swapped = true;
            }
        }
        if (!swapped) return;                          // already sorted
    }
}
```

## Complexity
| Case | Comparisons | Time |
|---|---|---|
| Best (sorted, with flag) | n − 1 | **O(n)** |
| Average | ~n²/2 | O(n²) |
| Worst (reversed) | n(n − 1)/2 | O(n²) |
| Space | | O(1) in-place |
| Stable? | | ✅ Yes (swap only when strictly greater) |

## Variants
- **Cocktail shaker sort:** alternate left-to-right and right-to-left passes; moves small elements ("turtles") at the end faster.
- **Odd-even sort:** compare (odd, even) pairs then (even, odd) pairs; parallelises well.

## When to use
- Teaching, tiny arrays, or checking "is it already sorted?" in one pass.
- Never for large data: insertion sort is a strictly better O(n²) choice.

## Common mistakes
- **Using `>=` when swapping** breaks stability.
- **Forgetting `n - 1 - pass`** does redundant comparisons (still correct, slower).
- **Index out of bounds** with `i < n` instead of `i < n - 1`.

## Remember it
> **"Big bubbles rise to the top, one per pass."**

## Mind map
```text
Bubble sort
├── swap adjacent out-of-order pairs
├── each pass settles the largest remaining
├── early exit flag → O(n) best case
├── O(n²) average/worst, O(1) space, stable
└── variants: cocktail shaker, odd-even
```

## Practice
How many swaps does bubble sort make on `[3, 2, 1]`?

**Solution**
```text
3 swaps: (3,2) → [2,3,1], (3,1) → [2,1,3], (2,1) → [1,2,3]. Equal to the number of inversions.
```

## Connects to
- Before: [Sorting Basics](assets/sorting_intro.md)
- Next: [Selection Sort](assets/selection_sort.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
