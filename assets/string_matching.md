# Brute-Force String Matching

> **In one line:** string matching finds where a pattern P of length m occurs in a text T of length n; the brute-force method tries every shift and costs O((n − m + 1)·m).

**Module 1 · Pattern matching** · ⏱ 8 min · Start here

## Why it matters
Ctrl+F, `grep`, plagiarism detection, DNA analysis, spam filters and intrusion detection all search for patterns in text. Brute force is the baseline the smarter algorithms improve on.

## The problem
Given text T[0..n−1] and pattern P[0..m−1], find every shift s such that `T[s..s+m−1] == P`.
```text
T = "AABAACAADAABAABA"
P = "AABA"
matches at shifts 0, 9, 12
```

## Brute force
```java
static java.util.List<Integer> bruteForce(String t, String p) {
    java.util.List<Integer> hits = new java.util.ArrayList<>();
    int n = t.length(), m = p.length();
    for (int s = 0; s <= n - m; s++) {
        int j = 0;
        while (j < m && t.charAt(s + j) == p.charAt(j)) j++;
        if (j == m) hits.add(s);
    }
    return hits;
}
```
| Case | Time |
|---|---|
| Worst (`T = "AAAA…A"`, `P = "AAA…B"`) | O((n − m + 1) · m) ≈ O(nm) |
| Typical English text | Close to O(n): mismatches happen early |
| Space | O(1) |

## Overview of smarter algorithms
| Algorithm | Preprocessing | Matching | Idea |
|---|---|---|---|
| Brute force | — | O(nm) | Try every shift |
| Rabin-Karp | O(m) | O(n + m) avg, O(nm) worst | Compare rolling hashes first |
| Finite automaton | O(m·|Σ|) | O(n) | State machine over the alphabet |
| KMP | O(m) | O(n) | Never re-read text characters |
| Boyer-Moore | O(m + |Σ|) | Sublinear in practice | Compare right to left, skip ahead |
| Suffix tree / array | O(n) / O(n log n) | O(m) per query | Index the text once |

## In Java
```java
String text = "the quick brown fox";
text.indexOf("quick");            // 4 (naive-ish search optimised in the JDK)
text.contains("fox");             // true
text.lastIndexOf('o');            // 17
java.util.regex.Pattern.compile("q\\w+").matcher(text).find();   // regex engine
```
`String.indexOf` uses a simple scan with intrinsics; for repeated searches of large texts, a dedicated algorithm or index wins.

## Common mistakes
- **Loop bound `s < n - m`** misses a match at the very end; it is `s <= n - m`.
- **Building substrings** (`t.substring(s, s + m).equals(p)`) allocates on every shift.

## Remember it
> **"Slide, compare, repeat. Then learn to skip."**

## Mind map
```text
String matching
├── problem: all shifts s with T[s..s+m-1] = P
├── brute force: O(nm) worst, O(1) space
├── better: Rabin-Karp (hash), KMP (prefix table), Boyer-Moore (skip), automata
├── index the text: tries, suffix trees/arrays
└── Java: indexOf, contains, regex
```

## Practice
How many character comparisons does brute force make for T = "AAAAA", P = "AAB"?

**Solution**
```text
3 shifts × 3 comparisons each = 9 (each shift matches "AA" and fails on 'B').
```

## Connects to
- Next: [Rabin-Karp](assets/rabin_karp.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
