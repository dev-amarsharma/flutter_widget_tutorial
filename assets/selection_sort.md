# Selection Sort

> **In one line:** selection sort repeatedly selects the smallest remaining element and swaps it into place; always O(n²) comparisons but at most n − 1 swaps.

**Module 2 · Simple sorts** · ⏱ 8 min · After: Bubble Sort

## Why it matters
Selection sort minimises writes, which matters when writing is expensive (flash memory, EEPROM). It also introduces the idea of "select the minimum", the heart of heap sort.

## How it works
Divide the array into a sorted prefix and an unsorted suffix. Find the minimum of the suffix and swap it to the boundary.
```text
[64, 25, 12, 22, 11]
i=0: min 11 → [11 | 25, 12, 22, 64]
i=1: min 12 → [11, 12 | 25, 22, 64]
i=2: min 22 → [11, 12, 22 | 25, 64]
i=3: min 25 → [11, 12, 22, 25 | 64]
```

## Implementation
```java
static void selectionSort(int[] a) {
    int n = a.length;
    for (int i = 0; i < n - 1; i++) {
        int min = i;
        for (int j = i + 1; j < n; j++) {
            if (a[j] < a[min]) min = j;            // find the smallest in a[i..n-1]
        }
        if (min != i) {
            int t = a[i]; a[i] = a[min]; a[min] = t;
        }
    }
}
```

## Complexity
| Case | Comparisons | Swaps | Time |
|---|---|---|---|
| Best | n(n − 1)/2 | 0 | O(n²) |
| Average | n(n − 1)/2 | ≤ n − 1 | O(n²) |
| Worst | n(n − 1)/2 | n − 1 | O(n²) |

Space O(1), in-place. **Not adaptive**: sorted input still takes O(n²).

## Stability
Standard selection sort is **not stable**: the long-distance swap can jump an element over an equal one.
```text
[4a, 4b, 1] → swap 4a with 1 → [1, 4b, 4a]   (4a and 4b reversed)
```
A stable version shifts elements instead of swapping (like insertion), losing the "few writes" advantage.

## Selection sort vs bubble sort
| | Selection | Bubble |
|---|---|---|
| Comparisons | Always ~n²/2 | ~n²/2 (n with early exit) |
| Swaps | ≤ n − 1 | Up to n²/2 |
| Stable | No | Yes |
| Adaptive | No | Yes (with flag) |

## Common mistakes
- **Swapping inside the inner loop** every time a smaller element is seen; that becomes a slow bubble sort. Track the index, swap once.
- **Claiming it's stable.**

## Remember it
> **"Select the smallest, swap once, shrink the problem."**

## Mind map
```text
Selection sort
├── find min of unsorted suffix, swap to front
├── always O(n²) comparisons (not adaptive)
├── ≤ n-1 swaps → good when writes are costly
├── in-place, O(1) space
└── not stable (long-distance swaps)
```

## Practice
Modify selection sort to sort in descending order.

**Solution**
```java
static void selectionSortDesc(int[] a) {
    for (int i = 0; i < a.length - 1; i++) {
        int max = i;
        for (int j = i + 1; j < a.length; j++) if (a[j] > a[max]) max = j;
        int t = a[i]; a[i] = a[max]; a[max] = t;
    }
}
```

## Connects to
- Before: [Bubble Sort](assets/bubble_sort.md)
- Next: [Insertion Sort](assets/insertion_sort.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
