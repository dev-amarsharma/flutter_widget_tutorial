# Suffix Trees & Arrays

> **In one line:** a suffix tree indexes every suffix of a text so substring queries take O(m); a suffix array (sorted suffix positions) plus an LCP array gives the same power with less memory.

**Module 2 · String structures** · ⏱ 12 min · After: Ternary Search Trees

## Why it matters
Once a text is indexed, you can answer "does P occur?", "how many times?", "longest repeated substring?" and "longest common substring?" very fast. Bioinformatics (genome search) and full-text indexes rely on these structures.

## Suffix tree
A compressed trie of all suffixes of `T$` ($ is a unique terminator). Every suffix ends at a leaf; internal nodes branch where suffixes diverge.
```text
T = "banana$"   suffixes: banana$, anana$, nana$, ana$, na$, a$, $
```
| Property | Value |
|---|---|
| Leaves | n (one per suffix) |
| Internal nodes | < n |
| Construction | O(n) (Ukkonen, McCreight), tricky to implement |
| Space | O(n) nodes but a large constant (~10–20 bytes per char) |
| Substring query | O(m) |

Applications: substring search, longest repeated substring (deepest internal node), longest common substring (generalised suffix tree), palindromes, DNA matching.

## Suffix array (practical alternative)
Sort the starting positions of all suffixes lexicographically.
```text
T = "banana"
i  suffix
5  a
3  ana
1  anana
0  banana
4  na
2  nana
SA = [5, 3, 1, 0, 4, 2]
```

### Simple construction: O(n log² n) prefix doubling
```java
static int[] suffixArray(String s) {
    int n = s.length();
    Integer[] sa = new Integer[n];
    int[] rank = new int[n], tmp = new int[n];
    for (int i = 0; i < n; i++) { sa[i] = i; rank[i] = s.charAt(i); }
    for (int k = 1; ; k <<= 1) {
        final int kk = k;
        java.util.Comparator<Integer> cmp = (a, b) -> {
            if (rank[a] != rank[b]) return Integer.compare(rank[a], rank[b]);
            int ra = a + kk < n ? rank[a + kk] : -1, rb = b + kk < n ? rank[b + kk] : -1;
            return Integer.compare(ra, rb);
        };
        java.util.Arrays.sort(sa, cmp);                 // sort by (rank[i], rank[i+k])
        tmp[sa[0]] = 0;
        for (int i = 1; i < n; i++) tmp[sa[i]] = tmp[sa[i - 1]] + (cmp.compare(sa[i - 1], sa[i]) < 0 ? 1 : 0);
        System.arraycopy(tmp, 0, rank, 0, n);
        if (rank[sa[n - 1]] == n - 1) break;            // all ranks distinct
    }
    int[] res = new int[n];
    for (int i = 0; i < n; i++) res[i] = sa[i];
    return res;
}
// suffixArray("banana") → [5, 3, 1, 0, 4, 2]
```

### Substring search with binary search: O(m log n)
```java
static boolean occurs(String t, int[] sa, String p) {
    int lo = 0, hi = sa.length - 1;
    while (lo <= hi) {
        int mid = (lo + hi) >>> 1;
        String suf = t.substring(sa[mid], Math.min(t.length(), sa[mid] + p.length()));
        int c = suf.compareTo(p);
        if (c == 0) return true;
        if (c < 0) lo = mid + 1; else hi = mid - 1;
    }
    return false;
}
```

### LCP array (Kasai, O(n))
`lcp[i]` = longest common prefix of suffixes `sa[i−1]` and `sa[i]`. The **maximum LCP** is the longest repeated substring.
```java
static int[] lcp(String s, int[] sa) {
    int n = s.length();
    int[] rank = new int[n], lcp = new int[n];
    for (int i = 0; i < n; i++) rank[sa[i]] = i;
    for (int i = 0, h = 0; i < n; i++) {
        if (rank[i] > 0) {
            int j = sa[rank[i] - 1];
            while (i + h < n && j + h < n && s.charAt(i + h) == s.charAt(j + h)) h++;
            lcp[rank[i]] = h;
            if (h > 0) h--;                           // key trick: h drops by at most 1
        } else h = 0;
    }
    return lcp;
}
// "banana": lcp = [0, 1, 3, 0, 0, 2] → longest repeated substring "ana" (length 3)
```

## Suffix tree vs suffix array
| | Suffix tree | Suffix array + LCP |
|---|---|---|
| Build | O(n), complex | O(n log n) simple / O(n) SA-IS |
| Memory | High | ~4–8 bytes per char |
| Pattern search | O(m) | O(m log n) (O(m + log n) with LCP) |
| Implementation | Hard | Moderate |

## Common mistakes
- **Building suffix arrays by sorting substrings** (`Arrays.sort` on n strings of length up to n) → O(n² log n) time and O(n²) memory.
- **Forgetting the terminator** in suffix trees, so a suffix may end inside an edge.

## Remember it
> **"Index all suffixes once; every substring is a prefix of some suffix."**

## Mind map
```text
Suffix structures
├── suffix tree: compressed trie of suffixes, O(n) build, O(m) query, heavy
├── suffix array: sorted suffix starts, O(n log n) build, O(m log n) query
├── LCP array (Kasai O(n)): max = longest repeated substring
└── uses: substring search, repeats, longest common substring, genomics
```

## Practice
What is the suffix array of "abab"?

**Solution**
```text
Suffixes: 0 abab, 1 bab, 2 ab, 3 b → sorted: ab(2), abab(0), b(3), bab(1) → SA = [2, 0, 3, 1]
```

## Connects to
- Before: [Ternary Search Trees](assets/ternary_search_trees.md)
- Next: [String Problems](assets/string_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
