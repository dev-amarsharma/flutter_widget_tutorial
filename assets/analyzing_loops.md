# Analysing Loops & Code

> **In one line:** multiply nested loops, add consecutive blocks, take the larger branch of an if, and a loop that halves or doubles its counter runs log n times.

**Module 2 · Measuring cost** · ⏱ 12 min · After: Big-O, Omega and Theta

## Why it matters
Most code you analyse is loops. A handful of rules let you read off the complexity of almost any iterative Java method in seconds.

## Rule 1: simple loop = iterations × body
```java
for (int i = 0; i < n; i++) {
    sum += i;            // c
}                        // total: c·n = O(n)
```

## Rule 2: nested loops multiply
```java
for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++)
        count++;         // n · n = O(n²)
```
Triangular loops are still quadratic:
```java
for (int i = 0; i < n; i++)
    for (int j = i; j < n; j++)   // n + (n-1) + ... + 1 = n(n+1)/2
        count++;                  // O(n²)
```

## Rule 3: consecutive statements add
```java
for (int i = 0; i < n; i++) a++;            // O(n)
for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++) b++;        // O(n²)
// total O(n) + O(n²) = O(n²)
```

## Rule 4: if/else takes the worse branch
```java
if (isSorted(a)) {        // O(n) test
    return a[0];          // O(1)
} else {
    for (int x : a) { }   // O(n)
}
// worst case: O(n) + max(O(1), O(n)) = O(n)
```

## Rule 5: halving or doubling → log n
```java
for (int i = 1; i < n; i *= 2) {   // i = 1, 2, 4, ..., 2^k < n
    steps++;                       // k ≈ log₂ n iterations
}

for (int i = n; i > 0; i /= 2) {   // same idea going down
    steps++;                       // O(log n)
}
```
**Why:** after k steps `i = 2^k`. The loop stops when `2^k ≥ n`, i.e. `k = log₂ n`.

## Combining: n log n
```java
for (int i = 0; i < n; i++)            // n times
    for (int j = 1; j < n; j *= 2)     //   log n times
        work++;                        // O(n log n)
```

## Tricky patterns
```java
// √n: stops when i*i reaches n
for (int i = 1; i * i <= n; i++) steps++;          // O(√n)

// Harmonic: n/1 + n/2 + n/3 + ... + n/n = n·Hₙ
for (int i = 1; i <= n; i++)
    for (int j = i; j <= n; j += i) steps++;      // O(n log n)

// Inner loop depends on outer, both double
for (int i = 1; i < n; i *= 2)
    for (int j = 0; j < i; j++) steps++;          // 1+2+4+...+n = O(n)
```

## Handy summations
| Sum | Closed form | Order |
|---|---|---|
| 1 + 2 + ... + n | n(n+1)/2 | n² |
| 1² + 2² + ... + n² | n(n+1)(2n+1)/6 | n³ |
| 1 + 2 + 4 + ... + 2^k | 2^(k+1) − 1 | 2^k |
| 1 + 1/2 + 1/3 + ... + 1/n | ≈ ln n | log n |

## Hidden costs in Java
| Call | Cost |
|---|---|
| `list.get(i)` on `ArrayList` | O(1) |
| `list.get(i)` on `LinkedList` | O(n) ⚠️ |
| `s1 + s2` string concatenation in a loop | O(n) each, O(n²) total ⚠️ use `StringBuilder` |
| `Arrays.sort(a)` | O(n log n) |
| `list.contains(x)` | O(n) |

## Common mistakes
- **Assuming two nested loops are always n².** If the inner loop halves, it is n log n; if it runs a constant 10 times, it is n.
- **Ignoring library calls.** `list.remove(0)` on an `ArrayList` inside a loop is O(n²).

## Remember it
> **"Nested multiply, sequence add, halving is log."**

## Mind map
```text
Analysing code
├── loop: iterations × body
├── nested: multiply
├── consecutive: add → keep max
├── if/else: test + worse branch
├── i *= 2 or i /= 2 → log n
└── watch hidden costs (LinkedList.get, String +)
```

## Practice
Give the complexity of each:
```java
// A
for (int i = n; i > 1; i = i / 3) x++;
// B
for (int i = 0; i < n; i++) for (int j = 0; j < 100; j++) x++;
// C
for (int i = 0; i < n; i++) for (int j = 0; j < i * i; j++) x++;
```

**Solution**
```text
A: O(log n) (base 3, still logarithmic)
B: O(n) (100 is a constant)
C: Σ i² = O(n³)
```

## Connects to
- Before: [Big-O, Omega and Theta](assets/asymptotic_notation.md)
- Next: [Space Complexity](assets/space_complexity.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
