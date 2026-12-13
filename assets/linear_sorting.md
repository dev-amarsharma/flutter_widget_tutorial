# Counting, Bucket & Radix Sort

> **In one line:** counting sort, radix sort and bucket sort avoid comparisons by using the keys themselves (small ranges, digits or uniform distributions), sorting in O(n + k), O(d·(n + b)) or O(n) average time.

**Module 4 · Beyond comparisons** · ⏱ 14 min · After: Heap Sort

## Why it matters
The Ω(n log n) bound only applies to comparison sorts. When keys are small integers, fixed-length strings or uniformly spread numbers, you can sort in linear time.

## Counting sort
For integers in a small range [0, k): count occurrences, convert counts to positions, place elements.
```java
static int[] countingSort(int[] a, int k) {          // values in 0..k-1
    int[] count = new int[k];
    for (int x : a) count[x]++;
    for (int i = 1; i < k; i++) count[i] += count[i - 1];   // prefix sums = end positions
    int[] out = new int[a.length];
    for (int i = a.length - 1; i >= 0; i--) {             // backwards → stable
        out[--count[a[i]]] = a[i];
    }
    return out;
}
// {4, 2, 2, 8, 3, 3, 1}, k = 9 → {1, 2, 2, 3, 3, 4, 8}
```
| | Value |
|---|---|
| Time | O(n + k) |
| Space | O(n + k) |
| Stable | ✅ (with the backwards pass) |
| Use when | k = O(n): ages, grades, bytes |

## Radix sort (LSD)
Sort by the least significant digit first, then the next, using a **stable** counting sort for each digit.
```java
static void radixSort(int[] a) {                      // non-negative ints
    int max = java.util.Arrays.stream(a).max().orElse(0);
    int[] out = new int[a.length];
    for (int exp = 1; max / exp > 0; exp *= 10) {
        int[] count = new int[10];
        for (int x : a) count[(x / exp) % 10]++;
        for (int i = 1; i < 10; i++) count[i] += count[i - 1];
        for (int i = a.length - 1; i >= 0; i--) out[--count[(a[i] / exp) % 10]] = a[i];
        System.arraycopy(out, 0, a, 0, a.length);
    }
}
```
```text
[170, 45, 75, 90, 802, 24, 2, 66]
by 1s:   170 90 802 2 24 45 75 66
by 10s:  802 2 24 45 66 170 75 90
by 100s: 2 24 45 66 75 90 170 802
```
Time **O(d · (n + b))** for d digits in base b. For 32-bit ints with base 256: 4 passes → linear.

## Bucket sort
For values spread uniformly in [0, 1): distribute into n buckets, sort each bucket (insertion sort), concatenate.
```java
static void bucketSort(double[] a) {
    int n = a.length;
    java.util.List<java.util.List<Double>> buckets = new java.util.ArrayList<>();
    for (int i = 0; i < n; i++) buckets.add(new java.util.ArrayList<>());
    for (double x : a) buckets.get((int) (x * n)).add(x);    // bucket index
    int idx = 0;
    for (java.util.List<Double> b : buckets) {
        java.util.Collections.sort(b);                       // small buckets
        for (double x : b) a[idx++] = x;
    }
}
```
| | Value |
|---|---|
| Average | O(n) for uniform input |
| Worst | O(n²) (everything in one bucket with insertion sort) |
| Space | O(n) |

## Comparison
| Sort | Time | Requirement |
|---|---|---|
| Counting | O(n + k) | Small integer range k |
| Radix | O(d(n + b)) | Fixed-length keys (digits, chars) |
| Bucket | O(n) average | Uniformly distributed keys |

## Common mistakes
- **Counting sort with a huge range** (k = 10⁹) → memory blow-up; use radix instead.
- **Using an unstable inner sort in radix sort** → wrong result.
- **Negative numbers**: offset by the minimum (counting) or handle the sign bit separately (radix).

## Remember it
> **"Don't compare, count: by value (counting), by digit (radix), by range (bucket)."**

## Mind map
```text
Linear-time sorting (no comparisons)
├── counting: counts → prefix sums → place (stable), O(n + k)
├── radix: LSD digit by digit with stable counting, O(d(n + b))
├── bucket: uniform → buckets → sort each → concat, O(n) avg
└── pitfalls: big ranges, negatives, unstable inner sort
```

## Practice
Sort exam grades 0–100 for a million students. Which algorithm and what cost?

**Solution**
```text
Counting sort with k = 101: O(n + k) ≈ O(n), about two passes over a million items.
```

## Connects to
- Before: [Heap Sort](assets/heap_sort.md)
- Next: [Comparing Sorts & External Sorting](assets/sorting_comparison.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
