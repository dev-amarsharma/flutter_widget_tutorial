# KMP Algorithm

> **In one line:** KMP precomputes, for every prefix of the pattern, the longest proper prefix that is also a suffix; on a mismatch it shifts the pattern using that table and never moves backwards in the text, giving O(n + m).

**Module 1 · Pattern matching** · ⏱ 14 min · After: Rabin-Karp

## Why it matters
Knuth-Morris-Pratt guarantees linear time with no hashing and no bad cases. Its prefix function is also a tool for periodicity, palindrome and string compression problems.

## The prefix function (failure function)
`lps[i]` = length of the longest **proper prefix** of `P[0..i]` that is also a **suffix** of it.
```text
P   = A B A B C A B A B
i   = 0 1 2 3 4 5 6 7 8
lps = 0 0 1 2 0 1 2 3 4
```
At i = 8, "ABAB" is both a prefix and a suffix of "ABABCABAB".

```java
static int[] buildLps(String p) {
    int m = p.length();
    int[] lps = new int[m];
    int len = 0;                                // length of the current matched prefix
    for (int i = 1; i < m; ) {
        if (p.charAt(i) == p.charAt(len)) {
            lps[i++] = ++len;
        } else if (len > 0) {
            len = lps[len - 1];                 // fall back, don't advance i
        } else {
            lps[i++] = 0;
        }
    }
    return lps;
}
```

## Matching
```java
static java.util.List<Integer> kmp(String t, String p) {
    java.util.List<Integer> hits = new java.util.ArrayList<>();
    if (p.isEmpty()) return hits;
    int[] lps = buildLps(p);
    for (int i = 0, j = 0; i < t.length(); ) {          // i never moves back
        if (t.charAt(i) == p.charAt(j)) {
            i++; j++;
            if (j == p.length()) {
                hits.add(i - j);
                j = lps[j - 1];                         // continue for overlapping matches
            }
        } else if (j > 0) {
            j = lps[j - 1];                             // reuse what we already matched
        } else {
            i++;
        }
    }
    return hits;
}
// kmp("ABABDABACDABABCABAB", "ABABCABAB") → [10]
```

## Why it is linear
In the matching loop, each step either advances i, or decreases j. j increases at most n times overall (once per i step), so it can decrease at most n times. Total ≤ 2n steps. Same argument for building `lps`: ≤ 2m.

| | Time | Space |
|---|---|---|
| Build lps | O(m) | O(m) |
| Match | O(n) | O(1) extra |
| Total | **O(n + m)** worst case | O(m) |

## Prefix-function tricks
- **Find all matches** by running the prefix function on `P + "#" + T`: every position with value m is a match.
- **Smallest period** of s: `p = n − lps[n−1]`; s is a repetition of its first p chars if `n % p == 0`.
- **Shortest palindrome by adding chars in front:** prefix function of `s + "#" + reverse(s)`.

```java
static int smallestPeriod(String s) {
    int[] lps = buildLps(s);
    int p = s.length() - lps[s.length() - 1];
    return s.length() % p == 0 ? p : s.length();
}
// "abcabcabc" → 3
```

## KMP vs others
| | KMP | Rabin-Karp | Boyer-Moore |
|---|---|---|---|
| Worst case | O(n + m) | O(nm) | O(nm) (O(n) with Galil rule) |
| Average on text | O(n) | O(n) | Often sublinear |
| Streams (no look-back) | ✅ | ✅ | ❌ |

## Common mistakes
- **Advancing i after falling back** in `buildLps`; only `len` changes.
- **Resetting j to 0 after a full match** misses overlapping matches; use `j = lps[j − 1]`.

## Remember it
> **"When you fail, fall back to the longest border you already know."**

## Mind map
```text
KMP
├── lps[i]: longest proper prefix = suffix of P[0..i]
├── build lps: O(m), fall back with len = lps[len-1]
├── match: text index never moves back → O(n)
├── total O(n + m) worst case
└── extras: period of a string, P#T trick, shortest palindrome
```

## Practice
Compute `lps` for "AAACAAAA".

**Solution**
```text
A A A C A A A A
0 1 2 0 1 2 3 3
```

## Connects to
- Before: [Rabin-Karp](assets/rabin_karp.md)
- Next: [Boyer-Moore & Finite Automata](assets/boyer_moore.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
