# Recursion Basics

> **In one line:** a recursive method solves a problem by calling itself on a smaller version of the same problem until it reaches a base case it can answer directly.

**Module 1 · Recursion** · ⏱ 10 min · Start here

## Why it matters
Trees, graphs, divide and conquer, backtracking and dynamic programming are all built on recursion. If recursion feels natural, half of DSA becomes easier.

## The two parts of every recursive method
1. **Base case**: the smallest input, answered directly, with no further calls.
2. **Recursive case**: reduce the problem, call yourself, combine the result.

```java
static long factorial(int n) {
    if (n <= 1) return 1;              // base case
    return n * factorial(n - 1);       // recursive case: smaller n
}
```
`n! = n × (n−1)!` and `0! = 1! = 1`. Each call is a smaller copy of the same problem.

## Recursion and memory (the call stack)
Every call gets its own **stack frame** holding its parameters and local variables. Frames pile up until the base case, then unwind.
```text
factorial(4)
└─ 4 * factorial(3)
       └─ 3 * factorial(2)
              └─ 2 * factorial(1)
                     └─ returns 1          ← base case
              ← returns 2 * 1 = 2
       ← returns 3 * 2 = 6
← returns 4 * 6 = 24
```
Depth 4 → 4 frames at the deepest point → **O(n) space**.

## Format of a recursive function
```java
ReturnType solve(Problem p) {
    if (isSmallEnough(p)) {
        return directAnswer(p);
    }
    Problem smaller = reduce(p);
    ReturnType partial = solve(smaller);
    return combine(p, partial);
}
```

## More small examples
```java
// Sum of an array from index i to the end
static int sum(int[] a, int i) {
    if (i == a.length) return 0;
    return a[i] + sum(a, i + 1);
}

// Power: x^n in O(log n) by halving n
static long power(long x, int n) {
    if (n == 0) return 1;
    long half = power(x, n / 2);
    return (n % 2 == 0) ? half * half : half * half * x;
}

// Print n down to 1, then 1 up to n
static void countDownUp(int n) {
    if (n == 0) return;
    System.out.print(n + " ");   // before the call: n, n-1, ...
    countDownUp(n - 1);
    System.out.print(n + " ");   // after the call: ..., n-1, n
}
```

## Tracing tip: trust the recursion
When writing `sum(a, i)`, **assume** `sum(a, i + 1)` already works (the "leap of faith"). Your only job is: handle the base case, and build the answer for `i` from the answer for `i + 1`. This is mathematical induction in code.

## Common mistakes
- **No base case, or one that is never reached.** `factorial(-1)` with base `n == 0` recurses forever → `StackOverflowError`.
- **Not making the problem smaller.** `f(n)` calling `f(n)` again.
- **Recomputing the same call.** `power(x, n/2) * power(x, n/2)` makes two calls and loses the speed-up. Store it in `half`.
- **Overflow.** `factorial(21)` overflows `long`; use `BigInteger`.

## Remember it
> **"Base, Shrink, Trust."** Stop at the base, shrink the input, trust the smaller call.

## Mind map
```text
Recursion
├── base case → direct answer
├── recursive case → smaller input + combine
├── call stack
│   ├── one frame per active call
│   └── depth = space; too deep → StackOverflowError
└── leap of faith = induction
```

## Practice
1. Write `int countDigits(int n)` recursively for n ≥ 0.
2. Write `boolean isPalindrome(String s, int lo, int hi)` recursively.

**Solution**
```java
static int countDigits(int n) {
    if (n < 10) return 1;
    return 1 + countDigits(n / 10);
}

static boolean isPalindrome(String s, int lo, int hi) {
    if (lo >= hi) return true;
    if (s.charAt(lo) != s.charAt(hi)) return false;
    return isPalindrome(s, lo + 1, hi - 1);
}
```

## Connects to
- Next: [Recursion vs Iteration](assets/recursion_vs_iteration.md)
- Bridge to [Tree Traversals](assets/tree_traversals.md): Traversals are recursive by nature
- Bridge to [Stack ADT](assets/stack_basics.md): Recursion uses the call stack

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 2, Recursion and Backtracking.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
