# Divide and Conquer

> **In one line:** divide and conquer splits a problem into independent subproblems, solves them recursively and combines the answers; its running time follows recurrences like T(n) = aT(n/b) + f(n).

**Module 3 · Divide and conquer** · ⏱ 12 min · After: Greedy Problems

## Why it matters
Merge sort, quick sort, binary search, fast multiplication (Karatsuba), Strassen's matrix multiply, FFT and closest-pair algorithms all come from this one idea. It also parallelises naturally (Java's `ForkJoinPool`, `Arrays.parallelSort`).

## The three steps
```text
Divide:   split the input into a smaller subproblems of size n/b
Conquer:  solve each recursively (base case solved directly)
Combine:  merge the sub-answers in f(n) time
T(n) = a·T(n/b) + f(n)   → solve with the Master theorem
```

| Algorithm | Recurrence | Time |
|---|---|---|
| Binary search | T(n/2) + O(1) | O(log n) |
| Merge sort | 2T(n/2) + O(n) | O(n log n) |
| Max subarray (D&C) | 2T(n/2) + O(n) | O(n log n) |
| Karatsuba | 3T(n/2) + O(n) | O(n^1.585) |
| Strassen | 7T(n/2) + O(n²) | O(n^2.81) |
| Closest pair | 2T(n/2) + O(n) | O(n log n) |

## Fast power (exponentiation by squaring)
```java
static long power(long base, long exp, long mod) {
    if (exp == 0) return 1 % mod;
    long half = power(base, exp / 2, mod);          // one subproblem of half size
    long r = half * half % mod;
    return exp % 2 == 0 ? r : r * (base % mod) % mod;
}
// power(2, 10, 1_000_000_007) → 1024  — O(log exp)
```

## Maximum subarray sum (D&C version)
```java
static int maxSub(int[] a, int lo, int hi) {
    if (lo == hi) return a[lo];
    int mid = (lo + hi) >>> 1;
    int left = maxSub(a, lo, mid), right = maxSub(a, mid + 1, hi);
    int sum = 0, bestL = Integer.MIN_VALUE, bestR = Integer.MIN_VALUE;
    for (int i = mid; i >= lo; i--) { sum += a[i]; bestL = Math.max(bestL, sum); }
    sum = 0;
    for (int i = mid + 1; i <= hi; i++) { sum += a[i]; bestR = Math.max(bestR, sum); }
    return Math.max(Math.max(left, right), bestL + bestR);   // crossing case
}
// {-2,1,-3,4,-1,2,1,-5,4} → 6
```
(Kadane's algorithm solves it in O(n), a reminder that D&C is not always optimal.)

## Karatsuba multiplication idea
Split x = a·10^h + b, y = c·10^h + d. Instead of 4 products, use 3:
```text
ac, bd, (a+b)(c+d) − ac − bd = ad + bc
xy = ac·10^(2h) + (ad+bc)·10^h + bd   → T(n) = 3T(n/2) + O(n) = O(n^log2(3))
```
Java's `BigInteger.multiply` switches to Karatsuba and Toom-Cook for large numbers.

## Parallel divide and conquer in Java
```java
static class SumTask extends java.util.concurrent.RecursiveTask<Long> {
    final int[] a; final int lo, hi;
    SumTask(int[] a, int lo, int hi) { this.a = a; this.lo = lo; this.hi = hi; }
    protected Long compute() {
        if (hi - lo <= 10_000) {                    // small: solve directly
            long s = 0;
            for (int i = lo; i < hi; i++) s += a[i];
            return s;
        }
        int mid = (lo + hi) >>> 1;
        SumTask left = new SumTask(a, lo, mid);
        left.fork();                                // run left half in parallel
        long right = new SumTask(a, mid, hi).compute();
        return left.join() + right;                 // combine
    }
}
// java.util.concurrent.ForkJoinPool.commonPool().invoke(new SumTask(arr, 0, arr.length))
```

## D&C vs DP
| | Divide and conquer | Dynamic programming |
|---|---|---|
| Subproblems | Independent | Overlapping |
| Storage | Call stack only | Table / memo |
| Example | Merge sort | Fibonacci, LCS |

## Common mistakes
- **No base case / wrong base case** → infinite recursion.
- **Copying arrays at each level** (e.g. `Arrays.copyOfRange`) adds hidden cost; pass indices.
- **Using D&C when subproblems overlap** → exponential time.

## Remember it
> **"Split it, solve the halves, stitch them together."**

## Mind map
```text
Divide and conquer
├── divide → conquer → combine
├── T(n) = aT(n/b) + f(n) → Master theorem
├── examples: binary search, merge/quick sort, fast power, max subarray
├── Karatsuba, Strassen, closest pair, FFT
├── parallel: ForkJoin RecursiveTask
└── vs DP: independent vs overlapping subproblems
```

## Practice
What is the running time of T(n) = 2T(n/2) + O(1)?

**Solution**
```text
Master theorem case 1: a = 2, b = 2, n^log_b a = n dominates O(1) → O(n).
```

## Connects to
- Before: [Greedy Problems](assets/greedy_problems.md)
- Next: [Divide & Conquer Problems](assets/divide_conquer_problems.md)
- Bridge to [Merge Sort](assets/merge_sort.md): Split, sort halves, merge

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
