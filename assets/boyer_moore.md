# Boyer-Moore & Finite Automata

> **In one line:** Boyer-Moore compares the pattern from right to left and uses the bad-character (and good-suffix) rules to jump ahead, often skipping most of the text; finite automata match in exactly one step per character.

**Module 1 · Pattern matching** · ⏱ 12 min · After: KMP Algorithm

## Why it matters
Boyer-Moore and its simplification Horspool are what `grep` and many editors use: on natural-language text they inspect only a fraction of the characters. Finite automata are the basis of regular-expression engines and lexers.

## Boyer-Moore idea
Align the pattern, compare **right to left**. On a mismatch at text char c:
- **Bad-character rule:** shift so the last occurrence of c in the pattern lines up with it (or past it if c doesn't occur).
- **Good-suffix rule:** shift so another occurrence of the already-matched suffix (or a matching prefix) lines up.
Shift by the larger of the two.

```text
T: H E R E   I S   A   S I M P L E   E X A M P L E
P: E X A M P L E
compare 'E' vs 'S' (text) → 'S' not in pattern → jump 7
```

## Boyer-Moore-Horspool (bad character on the window's last char)
```java
static java.util.List<Integer> horspool(String t, String p) {
    int n = t.length(), m = p.length();
    java.util.List<Integer> hits = new java.util.ArrayList<>();
    if (m == 0 || m > n) return hits;
    int[] shift = new int[Character.MAX_VALUE + 1];
    java.util.Arrays.fill(shift, m);                     // char not in pattern → jump m
    for (int i = 0; i < m - 1; i++) shift[p.charAt(i)] = m - 1 - i;
    for (int s = 0; s <= n - m; ) {
        int j = m - 1;
        while (j >= 0 && p.charAt(j) == t.charAt(s + j)) j--;   // right to left
        if (j < 0) hits.add(s);
        s += shift[t.charAt(s + m - 1)];                 // shift by the window's last char
    }
    return hits;
}
// horspool("HERE IS A SIMPLE EXAMPLE", "EXAMPLE") → [17]
```
(A 65,536-entry table is fine for a demo; use a `HashMap` or restrict to ASCII for memory.)

## Complexity
| | Boyer-Moore | Horspool |
|---|---|---|
| Preprocessing | O(m + |Σ|) | O(m + |Σ|) |
| Best / typical | **O(n/m)** (sublinear) | O(n/m) |
| Worst | O(nm), O(n) with Galil's rule | O(nm) |

Longer patterns → bigger jumps → faster search, the opposite of brute force.

## String matching with finite automata
Build a DFA with states 0..m (state q = "the last q text characters match P[0..q−1]"). Each text character causes exactly one transition: **O(n) matching**, but building the table costs O(m · |Σ|).
```java
static int[][] buildDfa(String p, int alphabet) {          // chars assumed < alphabet
    int m = p.length();
    int[][] dfa = new int[m + 1][alphabet];
    dfa[0][p.charAt(0)] = 1;
    for (int x = 0, q = 1; q <= m; q++) {                   // x = restart state (KMP-style)
        for (int c = 0; c < alphabet; c++) dfa[q][c] = dfa[x][c];      // mismatch: behave like x
        if (q < m) {
            dfa[q][p.charAt(q)] = q + 1;                    // match: advance
            x = dfa[x][p.charAt(q)];
        }
    }
    return dfa;
}

static java.util.List<Integer> dfaSearch(String t, String p) {
    int[][] dfa = buildDfa(p, 128);
    java.util.List<Integer> hits = new java.util.ArrayList<>();
    for (int i = 0, q = 0; i < t.length(); i++) {
        q = dfa[q][t.charAt(i)];
        if (q == p.length()) hits.add(i - p.length() + 1);
    }
    return hits;
}
// dfaSearch("aabaacaadaabaaba", "aaba") → [0, 9, 12]
```

## Choosing a matcher
| Situation | Choose |
|---|---|
| One search, short pattern | `indexOf` / brute force |
| Guaranteed linear, streaming input | KMP or DFA |
| Long patterns, large alphabet (English text) | Boyer-Moore / Horspool |
| Many patterns at once | Rabin-Karp or Aho-Corasick |
| Many queries on fixed text | Suffix array / suffix tree |

## Common mistakes
- **Shifting by the mismatched character's entry** in Horspool; the shift uses the **last character of the window**.
- **Using the last pattern character** when building Horspool's table (stop at m − 2).

## Remember it
> **"Read the pattern backwards, jump forwards."**

## Mind map
```text
Boyer-Moore & automata
├── Boyer-Moore: right-to-left, bad character + good suffix
│   ├── sublinear on text (O(n/m)), worst O(nm)
│   └── Horspool: bad-character on last window char only
├── DFA matching: O(m·|Σ|) build, O(n) match, one step per char
└── choose by pattern length, alphabet, number of patterns
```

## Practice
Build Horspool's shift table for "EXAMPLE" (characters in the pattern only).

**Solution**
```text
shift[c] = m − 1 − (last index of c in P[0..m−2])
E→6, X→5, A→4, M→3, P→2, L→1, every other character→7
```

## Connects to
- Before: [KMP Algorithm](assets/kmp_algorithm.md)
- Next: [Tries](assets/tries.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
