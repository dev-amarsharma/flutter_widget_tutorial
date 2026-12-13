# Binary Search

> **In one line:** binary search halves a sorted range each step by comparing the key with the middle element, finding it (or its insertion point) in O(log n).

**Module 1 · Searching** · ⏱ 12 min · After: Linear Search

## Why it matters
Binary search turns a million-item lookup into ~20 comparisons. Its "halve the search space" idea also solves many problems that aren't obviously about searching (answer search, square roots, first bad version).

## The algorithm
```java
static int binarySearch(int[] a, int key) {
    int lo = 0, hi = a.length - 1;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;      // avoids overflow of (lo + hi)
        if (a[mid] == key) return mid;
        if (a[mid] < key) lo = mid + 1;    // key is in the right half
        else hi = mid - 1;                 // key is in the left half
    }
    return -1;                             // lo is the insertion point
}
```
```text
a = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91], key 23
lo=0 hi=9 mid=4 (16) → go right
lo=5 hi=9 mid=7 (56) → go left
lo=5 hi=6 mid=5 (23) → found at 5
```

## Recursive version
```java
static int bs(int[] a, int key, int lo, int hi) {
    if (lo > hi) return -1;
    int mid = (lo + hi) >>> 1;             // unsigned shift also avoids overflow
    if (a[mid] == key) return mid;
    return a[mid] < key ? bs(a, key, mid + 1, hi) : bs(a, key, lo, mid - 1);
}
```

## Complexity
`T(n) = T(n/2) + O(1)` → **O(log n)** time; O(1) space iterative, O(log n) recursive. Requires **sorted** data and **random access** (arrays, not linked lists).

## Lower bound and upper bound
The most useful variants return boundaries instead of "any match":
```java
// first index i with a[i] >= key (insertion point)
static int lowerBound(int[] a, int key) {
    int lo = 0, hi = a.length;             // half-open [lo, hi)
    while (lo < hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] < key) lo = mid + 1; else hi = mid;
    }
    return lo;
}
// first index i with a[i] > key
static int upperBound(int[] a, int key) {
    int lo = 0, hi = a.length;
    while (lo < hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] <= key) lo = mid + 1; else hi = mid;
    }
    return lo;
}
// count of key = upperBound - lowerBound
```

## In the Java library
```java
int[] a = {1, 3, 5, 7};
java.util.Arrays.binarySearch(a, 5);     // 2
java.util.Arrays.binarySearch(a, 4);     // -(insertionPoint) - 1 = -3
java.util.Collections.binarySearch(java.util.List.of(1, 3, 5, 7), 7);   // 3
```
Results are undefined on unsorted input, and with duplicates any matching index may be returned.

## Binary search on the answer
If a yes/no predicate is monotonic (false … false true … true), binary-search the boundary:
```java
// integer square root: largest x with x*x <= n
static long isqrt(long n) {
    long lo = 0, hi = Math.min(n, 3_037_000_499L);   // sqrt(Long.MAX_VALUE)
    while (lo < hi) {
        long mid = (lo + hi + 1) >>> 1;              // upper mid to avoid infinite loop
        if (mid * mid <= n) lo = mid; else hi = mid - 1;
    }
    return lo;
}
```
Other uses: minimum capacity to ship packages in D days, Koko eating bananas, first bad version.

## Common mistakes
- **`(lo + hi) / 2` overflow** for very large indices (a famous bug in Java's own library until 2006).
- **Infinite loops** when `lo = mid` is paired with a lower mid; use the upper mid as in `isqrt`.
- **Off-by-one between `<=` (closed interval) and `<` (half-open).** Pick one style and keep it.
- **Binary search on a linked list:** each middle access is O(n).

## Remember it
> **"Look in the middle, throw away the wrong half."**

## Mind map
```text
Binary search (sorted + random access)
├── mid = lo + (hi - lo) / 2
├── O(log n) time, O(1) iterative space
├── variants: lowerBound (≥), upperBound (>), count = ub - lb
├── Java: Arrays.binarySearch → -(ins) - 1 if absent
└── search on the answer: monotonic predicate (sqrt, capacity)
```

## Practice
How many comparisons at most to find a key among 1,000,000 sorted items?

**Solution**
```text
⌈log₂(1,000,001)⌉ = 20.
```

## Connects to
- Before: [Linear Search](assets/linear_search.md)
- Next: [Interpolation Search](assets/interpolation_search.md)
- Bridge to [Big-O, Omega and Theta](assets/asymptotic_notation.md): O(log n): halve the input each step
- Bridge to [Sorting Basics](assets/sorting_intro.md): Binary search needs sorted input

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 11 and 12, Searching; Selection Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
