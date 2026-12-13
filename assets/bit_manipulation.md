# Bit Manipulation

> **In one line:** bit manipulation uses AND, OR, XOR, NOT and shifts on the binary form of integers to test, set and clear flags, count bits and solve problems in O(1) space.

**Module 2 · Tricks** · ⏱ 12 min · After: Complexity Classes (P, NP)

## Why it matters
Bit tricks power hash functions, Bloom filters, compression, graphics, cryptography, permission flags (`EnumSet` internally), bitmask DP and many interview questions.

## Java operators
| Operator | Meaning | Example (a = 0b1100, b = 0b1010) |
|---|---|---|
| `&` | AND | 0b1000 |
| `\|` | OR | 0b1110 |
| `^` | XOR | 0b0110 |
| `~` | NOT | ~a = −13 (two's complement) |
| `<<` | Shift left (× 2ᵏ) | a << 1 = 0b11000 |
| `>>` | Arithmetic right shift (keeps sign) | −8 >> 1 = −4 |
| `>>>` | Logical right shift (fills 0s) | −8 >>> 28 = 15 |

Java `int` is 32-bit two's complement: `−x == ~x + 1`.

## Single-bit operations
```java
static boolean isSet(int x, int i) { return (x >> i & 1) == 1; }
static int set(int x, int i)        { return x | (1 << i); }
static int clear(int x, int i)      { return x & ~(1 << i); }
static int toggle(int x, int i)     { return x ^ (1 << i); }
static int lowestBit(int x)         { return x & -x; }          // isolate lowest set bit
static int clearLowest(int x)       { return x & (x - 1); }     // drop lowest set bit
static boolean isPowerOfTwo(int x)  { return x > 0 && (x & (x - 1)) == 0; }
```

## Counting set bits (Brian Kernighan)
```java
static int popCount(int x) {
    int count = 0;
    while (x != 0) { x &= x - 1; count++; }      // one iteration per set bit
    return count;
}
// popCount(0b1011) → 3; library: Integer.bitCount(x)
```
Useful JDK methods: `Integer.bitCount`, `Integer.highestOneBit`, `Integer.numberOfTrailingZeros`, `Integer.reverse`, `Long.toBinaryString`.

## XOR tricks
`x ^ x = 0`, `x ^ 0 = x`, XOR is commutative and associative.
```java
static int singleNumber(int[] a) {              // every other number appears twice
    int r = 0;
    for (int x : a) r ^= x;
    return r;
}
// {4, 1, 2, 1, 2} → 4

static int missingNumber(int[] a) {             // 0..n with one missing
    int r = a.length;
    for (int i = 0; i < a.length; i++) r ^= i ^ a[i];
    return r;
}
// {3, 0, 1} → 2
```

## Enumerating subsets with bitmasks
```java
static java.util.List<java.util.List<Integer>> subsets(int[] a) {
    java.util.List<java.util.List<Integer>> all = new java.util.ArrayList<>();
    for (int mask = 0; mask < (1 << a.length); mask++) {
        java.util.List<Integer> s = new java.util.ArrayList<>();
        for (int i = 0; i < a.length; i++) if ((mask & (1 << i)) != 0) s.add(a[i]);
        all.add(s);
    }
    return all;
}
// {1, 2, 3} → 8 subsets
```
Iterate the submasks of `m`: `for (int s = m; s > 0; s = (s - 1) & m)`.

## Bitmask DP: travelling salesman for small n
`dp[mask][v]` = cheapest path visiting the set `mask`, ending at v.
```java
static int tsp(int[][] d) {
    int n = d.length, FULL = 1 << n, INF = Integer.MAX_VALUE / 2;
    int[][] dp = new int[FULL][n];
    for (int[] row : dp) java.util.Arrays.fill(row, INF);
    dp[1][0] = 0;                                     // start at city 0
    for (int mask = 1; mask < FULL; mask++)
        for (int v = 0; v < n; v++) {
            if (dp[mask][v] == INF || (mask & (1 << v)) == 0) continue;
            for (int u = 0; u < n; u++)
                if ((mask & (1 << u)) == 0) {
                    int next = mask | (1 << u);
                    dp[next][u] = Math.min(dp[next][u], dp[mask][v] + d[v][u]);
                }
        }
    int best = INF;
    for (int v = 1; v < n; v++) best = Math.min(best, dp[FULL - 1][v] + d[v][0]);
    return best;
}
// 4 cities {{0,10,15,20},{10,0,35,25},{15,35,0,30},{20,25,30,0}} → 80; O(2^n · n²)
```

## Other handy tricks
| Trick | Code |
|---|---|
| Swap without temp | `a ^= b; b ^= a; a ^= b;` |
| Absolute value | `(x ^ (x >> 31)) - (x >> 31)` |
| Same sign? | `(a ^ b) >= 0` |
| Multiply / divide by 2ᵏ | `x << k`, `x >> k` |
| Average without overflow | `(a + b) >>> 1` for non-negative a, b |
| Bits of a long | `1L << i` (not `1 << i`!) |

## Common mistakes
- **Precedence:** `x & 1 == 0` parses as `x & (1 == 0)`; write `(x & 1) == 0`.
- **`1 << 32` on an int** equals 1 (shift is mod 32); use `1L` for 64-bit masks.
- **`>>` vs `>>>`** on negative numbers.

## Remember it
> **"AND tests, OR sets, XOR flips, x & (x − 1) drops the lowest one."**

## Mind map
```text
Bit manipulation
├── operators: & | ^ ~ << >> >>>
├── single bits: test, set, clear, toggle, lowest (x & -x)
├── counting: Kernighan, Integer.bitCount
├── XOR: single number, missing number, swap
├── bitmasks: subsets, submasks, bitmask DP (TSP)
└── pitfalls: precedence, 1 vs 1L, >> vs >>>
```

## Practice
Check whether an int is a power of four.

**Solution**
```java
static boolean isPowerOfFour(int x) {
    return x > 0 && (x & (x - 1)) == 0 && (x & 0x55555555) != 0;   // single bit on an even position
}
```

## Connects to
- Before: [Complexity Classes (P, NP)](assets/complexity_classes.md)
- Next: [Two Pointers & Sliding Window](assets/two_pointers_sliding_window.md)
- Bridge to [Hashing Basics](assets/hashing_basics.md): Hash functions mix bits

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 20 and 21, Complexity Classes; Miscellaneous Concepts.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
