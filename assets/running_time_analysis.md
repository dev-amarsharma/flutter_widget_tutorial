# Running Time & Rate of Growth

> **In one line:** running time analysis counts how the number of basic steps grows as the input size n grows, so we can compare algorithms independent of machine and language.

**Module 2 · Measuring cost** · ⏱ 10 min · After: What Is an Algorithm?

## Why it matters
Timing code with a stopwatch depends on your CPU, your JVM, even what else is running. We need a measure that belongs to the **algorithm**, not the computer.

## Ways to compare algorithms
| Approach | Problem |
|---|---|
| Measure execution time | Depends on the machine |
| Count statements | Depends on the language and coding style |
| **Express steps as a function f(n) of input size n** | ✅ Independent of machine and style |

**Input size** depends on the problem: number of elements in an array, number of digits of a number, vertices and edges of a graph.

## Rate of growth
The **rate of growth** is how fast `f(n)` increases as `n` grows. For large `n`, lower-order terms barely matter:
```text
f(n) = n² + 100n + 500
n = 10      → 100 + 1,000 + 500 = 1,600       (n² is only 6%)
n = 10,000  → 100,000,000 + 1,000,000 + 500   (n² is 99%)
```
So we say `f(n)` grows like `n²`.

## Commonly used rates of growth
| Time | Name | Example |
|---|---|---|
| 1 | Constant | Read `a[i]` |
| log n | Logarithmic | Binary search |
| n | Linear | Find max in array |
| n log n | Linear-logarithmic | Merge sort |
| n² | Quadratic | Compare every pair |
| n³ | Cubic | Naive matrix multiply |
| 2ⁿ | Exponential | All subsets |
| n! | Factorial | All permutations |

Ordering from slowest to fastest growth:
```text
1 < log n < √n < n < n log n < n² < n³ < 2ⁿ < n! < nⁿ
```

## Count the steps in Java
```java
static long sumPairs(int[] a) {
    long total = 0;                          // 1
    for (int i = 0; i < a.length; i++) {     // n times
        for (int j = 0; j < a.length; j++) { //   n times each
            total += (long) a[i] * a[j];     //   1
        }
    }
    return total;                            // 1
}
// f(n) = n·n + 2 → grows like n²
```

## Types of analysis
| Case | Meaning | Linear search example |
|---|---|---|
| **Best** | Input that takes the least time | Key is the first element: 1 step |
| **Worst** | Input that takes the most time | Key is absent: n steps |
| **Average** | Expected time over random inputs | About n/2 steps |

In practice we usually report the **worst case**: it is a guarantee.

```java
static int linearSearch(int[] a, int key) {
    for (int i = 0; i < a.length; i++) {
        if (a[i] == key) return i;   // best case: i = 0
    }
    return -1;                       // worst case: scanned all n
}
```

## How big can n be? (about 10⁸ simple steps per second)
| Complexity | Max n in ~1 second |
|---|---|
| n! | ~11 |
| 2ⁿ | ~25 |
| n³ | ~500 |
| n² | ~10⁴ |
| n log n | ~10⁶ to 10⁷ |
| n | ~10⁸ |

## Common mistakes
- **Reporting the best case as "the" complexity.** Quick sort's best case is n log n, but its worst case is n².
- **Keeping constants.** `3n + 7` and `n` have the same rate of growth.
- **Forgetting what n is.** For a graph, cost often depends on both V and E.

## Remember it
> **"Big inputs decide."** Only the fastest-growing term matters once n is large.

## Mind map
```text
Running time
├── f(n) = steps as a function of input size
├── Rate of growth: keep the dominant term
│   └── 1 < log n < n < n log n < n² < 2ⁿ < n!
└── Cases
    ├── best (lower bound for an input)
    ├── average (expected)
    └── worst (guarantee) ← usually reported
```

## Practice
1. Order: `n log n`, `2ⁿ`, `log n`, `n²`, `n!`, `1`.
2. What is the dominant term of `f(n) = 5n³ + 2ⁿ + 100`?

**Solution**
```text
1. 1 < log n < n log n < n² < 2ⁿ < n!
2. 2ⁿ (exponential beats any polynomial)
```

## Connects to
- Before: [What Is an Algorithm?](assets/algorithms_intro.md)
- Next: [Big-O, Omega and Theta](assets/asymptotic_notation.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
