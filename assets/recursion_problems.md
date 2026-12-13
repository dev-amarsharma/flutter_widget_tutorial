# Classic Recursion Problems

> **In one line:** Towers of Hanoi, sorted-array check, Fibonacci and GCD show the classic recursive patterns: one call, two calls, and divide-by-half.

**Module 1 · Recursion** · ⏱ 14 min · After: Recursion vs Iteration

## Why it matters
These four problems appear again and again in courses and interviews. Each teaches a different recursion shape and its cost.

## 1. Towers of Hanoi
Move `n` discs from peg A to peg C using B, never placing a larger disc on a smaller one.

**Idea:** move the top `n−1` discs to B, move the largest to C, move the `n−1` discs from B to C.
```java
static void hanoi(int n, char from, char to, char via) {
    if (n == 0) return;
    hanoi(n - 1, from, via, to);
    System.out.println("Move disc " + n + " from " + from + " to " + to);
    hanoi(n - 1, via, to, from);
}
// hanoi(3, 'A', 'C', 'B') → 7 moves
```
`T(n) = 2T(n−1) + 1` → **2ⁿ − 1 moves, O(2ⁿ) time**, O(n) stack.

## 2. Is the array sorted?
```java
static boolean isSorted(int[] a, int n) {   // checks a[0..n-1]
    if (n <= 1) return true;
    if (a[n - 1] < a[n - 2]) return false;
    return isSorted(a, n - 1);
}
```
`T(n) = T(n−1) + 1` → **O(n) time, O(n) stack**.

## 3. Fibonacci: the danger of two calls
```java
static long fib(int n) {                    // 0, 1, 1, 2, 3, 5, 8, ...
    if (n < 2) return n;
    return fib(n - 1) + fib(n - 2);
}
```
The call tree recomputes the same values again and again: `fib(50)` makes ~4·10¹⁰ calls. **O(φⁿ) ≈ O(1.618ⁿ)**.

Fix with memoisation (preview of dynamic programming):
```java
static long fibMemo(int n, long[] memo) {
    if (n < 2) return n;
    if (memo[n] != 0) return memo[n];
    return memo[n] = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
}
// fibMemo(50, new long[51]) → O(n)
```

## 4. GCD (Euclid)
```java
static int gcd(int a, int b) {
    return b == 0 ? a : gcd(b, a % b);
}
// gcd(48, 18) → gcd(18, 12) → gcd(12, 6) → gcd(6, 0) → 6
```
The numbers shrink at least by half every two steps → **O(log min(a, b))**.

## 5. Binary search (divide by half)
```java
static int search(int[] a, int lo, int hi, int key) {
    if (lo > hi) return -1;
    int mid = lo + (hi - lo) / 2;          // avoids overflow of (lo + hi)
    if (a[mid] == key) return mid;
    return key < a[mid] ? search(a, lo, mid - 1, key)
                        : search(a, mid + 1, hi, key);
}
```
`T(n) = T(n/2) + 1` → **O(log n)**.

## Recursion shapes and their cost
| Shape | Recurrence | Cost | Example |
|---|---|---|---|
| One call, n−1 | T(n−1) + 1 | O(n) | isSorted, factorial |
| One call, n/2 | T(n/2) + 1 | O(log n) | binary search, power |
| Two calls, n−1 | 2T(n−1) + 1 | O(2ⁿ) | Hanoi, naive Fibonacci |
| Two calls, n/2 + linear work | 2T(n/2) + n | O(n log n) | merge sort |

## Common mistakes
- **Naive Fibonacci for n > 40.** Use memoisation or a loop.
- **`(lo + hi) / 2` overflow** when indices are near `Integer.MAX_VALUE`. Use `lo + (hi - lo) / 2` or `(lo + hi) >>> 1`.

## Remember it
> **"Count the calls, check the shrink."** Number of recursive calls × how fast the input shrinks decides the cost.

## Mind map
```text
Classic recursion
├── Hanoi: 2T(n-1)+1 → 2ⁿ-1 moves
├── isSorted: T(n-1)+1 → O(n)
├── Fibonacci: two calls → exponential; memo → O(n)
├── GCD: Euclid → O(log n)
└── Binary search: T(n/2)+1 → O(log n)
```

## Practice
1. How many moves does Hanoi need for 10 discs?
2. Write a recursive method that reverses a `String`.

**Solution**
```java
// 1. 2^10 - 1 = 1023 moves.
static String reverse(String s) {
    if (s.length() <= 1) return s;
    return reverse(s.substring(1)) + s.charAt(0);   // O(n²) due to copying; fine for learning
}
```

## Connects to
- Before: [Recursion vs Iteration](assets/recursion_vs_iteration.md)
- Next: [Backtracking](assets/backtracking.md)
- Bridge to [Dynamic Programming](assets/dynamic_programming.md): Memoize the recursive Fibonacci

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 2, Recursion and Backtracking.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
