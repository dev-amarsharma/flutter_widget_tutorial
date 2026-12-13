# What Is an Algorithm?

> **In one line:** an algorithm is a finite, unambiguous, step-by-step recipe that turns an input into the correct output.

**Module 1 · What is DSA** · ⏱ 7 min · After: Data Structures & ADTs

## Why it matters
Data structures hold data; algorithms *do* something with it. Before you can compare two algorithms you need to know what makes something an algorithm at all.

## Definition
An **algorithm** is a step-by-step set of unambiguous instructions to solve a given problem. A good algorithm is judged on two criteria:
1. **Correctness**: does it give the right answer for every valid input in a finite number of steps?
2. **Efficiency**: how much time and memory does it use?

## Properties of an algorithm
| Property | Meaning |
|---|---|
| Input | Zero or more well-defined inputs |
| Output | At least one output |
| Definiteness | Each step is precise and unambiguous |
| Finiteness | It stops after a finite number of steps |
| Effectiveness | Each step is basic enough to actually carry out |

## Example: making tea, then finding the maximum
Real life is full of algorithms: boil water, add tea, wait, pour. Here is a programming one.

```java
// Find the largest value in a non-empty array.
static int max(int[] a) {
    int best = a[0];                 // 1. assume the first is largest
    for (int i = 1; i < a.length; i++) {
        if (a[i] > best) {           // 2. compare with every other value
            best = a[i];             // 3. remember the bigger one
        }
    }
    return best;                     // 4. answer
}
```
It is correct (every element is compared), finite (the loop ends after `n - 1` steps) and definite (each step is exact).

## Pseudocode first, Java second
Write the idea in plain steps before coding. It keeps you focused on the logic:
```text
max(A):
    best ← A[0]
    for i ← 1 to n-1:
        if A[i] > best: best ← A[i]
    return best
```

## Same problem, different algorithms
Checking whether a number `n` is prime:

```java
// Algorithm 1: try every divisor (about n steps)
static boolean isPrimeSlow(int n) {
    if (n < 2) return false;
    for (int d = 2; d < n; d++) if (n % d == 0) return false;
    return true;
}

// Algorithm 2: only divisors up to √n (about √n steps)
static boolean isPrimeFast(int n) {
    if (n < 2) return false;
    for (int d = 2; (long) d * d <= n; d++) if (n % d == 0) return false;
    return true;
}
```
For `n = 1,000,000,007` the first does a billion checks, the second about 31,623. Both are correct; one is far more efficient. Comparing them precisely is what **algorithm analysis** is about.

## Common mistakes
- **Testing only happy paths.** An algorithm must work for *every* valid input: empty arrays, one element, negatives, duplicates.
- **Writing code before the idea is clear.** Sketch the steps first.
- **Integer overflow in `d * d`.** Cast to `long`, as in `isPrimeFast`.

## Remember it
> **"Correct first, then fast."** An efficient wrong answer is still wrong.

## Mind map
```text
Algorithm
├── Properties: input · output · definite · finite · effective
├── Judged by
│   ├── correctness (all inputs)
│   └── efficiency (time, space)
└── Workflow: problem → pseudocode → Java → test edge cases
```

## Practice
1. Write an algorithm that returns the sum of digits of a non-negative `int`.
2. Which property does `while (true) {}` violate?

**Solution**
```java
static int digitSum(int n) {
    int sum = 0;
    while (n > 0) {
        sum += n % 10;   // last digit
        n /= 10;         // drop last digit
    }
    return sum;
}
// 2. Finiteness: it never stops.
```

## Connects to
- Before: [Data Structures & ADTs](assets/dsa_intro.md)
- Next: [Running Time & Rate of Growth](assets/running_time_analysis.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
