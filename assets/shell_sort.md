# Shell Sort

> **In one line:** Shell sort runs insertion sort on elements a gap apart, shrinking the gap to 1, so elements move long distances early; with good gaps it is about O(n^1.25) to O(n^1.5).

**Module 2 · Simple sorts** · ⏱ 8 min · After: Insertion Sort

## Why it matters
Insertion sort is slow because elements move one position at a time. Shell sort (Donald Shell, 1959) lets them jump far first. It is in-place, short to code and used in embedded systems where recursion and extra memory are unwelcome.

## How it works
Pick a gap sequence like ..., 13, 4, 1. For each gap h, **h-sort** the array: every h-th element forms a list sorted by insertion sort. The final pass (h = 1) is plain insertion sort on a nearly sorted array, which is fast.
```text
[35, 33, 42, 10, 14, 19, 27, 44], gap 4
groups: (35,14) (33,19) (42,27) (10,44) → [14, 19, 27, 10, 35, 33, 42, 44]
gap 1: insertion sort finishes quickly → [10, 14, 19, 27, 33, 35, 42, 44]
```

## Implementation (Knuth's 3h + 1 gaps)
```java
static void shellSort(int[] a) {
    int n = a.length, h = 1;
    while (h < n / 3) h = 3 * h + 1;          // 1, 4, 13, 40, 121, ...
    for (; h >= 1; h /= 3) {
        for (int i = h; i < n; i++) {         // gapped insertion sort
            int key = a[i], j = i;
            while (j >= h && a[j - h] > key) {
                a[j] = a[j - h];
                j -= h;
            }
            a[j] = key;
        }
    }
}
```

## Gap sequences
| Sequence | Gaps | Worst case |
|---|---|---|
| Shell (n/2, n/4, ..., 1) | halves | O(n²) |
| Hibbard (2^k − 1) | 1, 3, 7, 15 | O(n^1.5) |
| Knuth ((3^k − 1)/2) | 1, 4, 13, 40 | O(n^1.5) |
| Sedgewick | 1, 5, 19, 41, 109 | O(n^4/3) |
| Ciura (empirical) | 1, 4, 10, 23, 57, 132, 301, 701 | best in practice |

## Complexity
| | Value |
|---|---|
| Best | O(n log n) |
| Average | Depends on gaps (≈ n^1.25 empirically for good ones) |
| Worst | O(n^1.5) Knuth, O(n²) original |
| Space | O(1) |
| Stable | ❌ (elements jump over equal ones) |

## When to use
- Medium-sized arrays where you want no recursion and no extra memory.
- Embedded or kernel code (e.g. uClibc's `qsort` historically).
- Generally beaten by quick/merge/heap sort for large n.

## Common mistakes
- **Ending without gap 1**: the array may not be fully sorted.
- **Calling it stable.**

## Remember it
> **"Big jumps first, little steps last."**

## Mind map
```text
Shell sort
├── h-sort with shrinking gaps, finish with h = 1
├── gapped insertion sort
├── gaps: Shell, Hibbard, Knuth (3h+1), Sedgewick, Ciura
├── ~O(n^1.25–1.5), worst O(n²) with Shell's gaps
└── in-place, not stable, no recursion
```

## Practice
List Knuth's gaps used for n = 100.

**Solution**
```text
h grows 1 → 4 → 13 → 40 (stop: 40 ≥ 100/3). Gaps used: 40, 13, 4, 1.
```

## Connects to
- Before: [Insertion Sort](assets/insertion_sort.md)
- Next: [Merge Sort](assets/merge_sort.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
