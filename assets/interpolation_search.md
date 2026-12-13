# Interpolation Search

> **In one line:** interpolation search guesses where the key should be from its value (like opening a dictionary near 'S' for 'search'), giving O(log log n) on uniform data but O(n) in the worst case.

**Module 1 · Searching** · ⏱ 8 min · After: Binary Search

## Why it matters
When you look up "Zebra" in a phone book you don't open it in the middle; you open near the end. Interpolation search formalises that intuition for sorted, evenly distributed numbers.

## The probe formula
Instead of the middle, probe the position proportional to the key's value:
```text
pos = lo + (key − a[lo]) × (hi − lo) / (a[hi] − a[lo])
```

## Implementation
```java
static int interpolationSearch(int[] a, int key) {
    int lo = 0, hi = a.length - 1;
    while (lo <= hi && key >= a[lo] && key <= a[hi]) {
        if (a[hi] == a[lo]) return a[lo] == key ? lo : -1;      // avoid division by zero
        int pos = lo + (int) ((long) (key - a[lo]) * (hi - lo) / (a[hi] - a[lo]));
        if (a[pos] == key) return pos;
        if (a[pos] < key) lo = pos + 1;
        else hi = pos - 1;
    }
    return -1;
}
```
```text
a = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100], key 70
pos = 0 + (70 − 10) × 9 / 90 = 6 → a[6] = 70, found in ONE probe.
```

## Complexity
| Case | Time |
|---|---|
| Uniformly distributed keys | **O(log log n)** average |
| Skewed (e.g. 1, 2, 3, ..., 10⁹) | O(n) worst |
| Space | O(1) |

For n = 10⁹, log log n ≈ 5 versus ~30 for binary search.

## Comparing the basic searches
| | Linear | Binary | Interpolation |
|---|---|---|---|
| Needs sorted? | No | Yes | Yes + roughly uniform |
| Average | O(n) | O(log n) | O(log log n) |
| Worst | O(n) | O(log n) | O(n) |
| Per-probe cost | Cheap | Cheap | Multiplication and division |

## Exponential (galloping) search
For unbounded or huge arrays: find a range by doubling (1, 2, 4, 8, …) until `a[i] ≥ key`, then binary-search inside. **O(log i)** where i is the key's position. TimSort's "galloping mode" uses this.
```java
static int exponentialSearch(int[] a, int key) {
    if (a.length == 0) return -1;
    int bound = 1;
    while (bound < a.length && a[bound] < key) bound *= 2;
    int lo = bound / 2, hi = Math.min(bound, a.length - 1);
    while (lo <= hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] == key) return mid;
        if (a[mid] < key) lo = mid + 1; else hi = mid - 1;
    }
    return -1;
}
```

## Jump search
Jump ahead by √n blocks, then scan linearly inside the block: **O(√n)**. Useful when jumping back is expensive (e.g. tapes).

## Common mistakes
- **Integer overflow in the probe** `(key - a[lo]) * (hi - lo)`; compute in `long`.
- **Division by zero** when `a[hi] == a[lo]`.
- **Using it on skewed data**, where it degrades to linear.

## Remember it
> **"Guess by value, not by middle."**

## Mind map
```text
Interpolation & friends
├── interpolation: pos from value ratio
│   ├── O(log log n) uniform, O(n) worst
│   └── guard overflow + equal endpoints
├── exponential: double the bound, then binary → O(log i)
└── jump: √n blocks → O(√n)
```

## Practice
For `a = [0, 10, 20, ..., 990]` (100 items) and key 470, where is the first probe?

**Solution**
```text
pos = 0 + (470 − 0) × 99 / 990 = 47 → a[47] = 470, found immediately.
```

## Connects to
- Before: [Binary Search](assets/binary_search.md)
- Next: [Searching Problems](assets/searching_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 11 and 12, Searching; Selection Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
