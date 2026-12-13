# Rabin-Karp

> **In one line:** Rabin-Karp compares a rolling hash of each text window with the pattern's hash and only checks characters on a hash match, giving O(n + m) expected time.

**Module 1 · Pattern matching** · ⏱ 12 min · After: Brute-Force String Matching

## Why it matters
Rabin-Karp shines when you search for **many patterns at once** (plagiarism detection, finding duplicate code) and its rolling hash idea appears in rsync, content-defined chunking and substring problems.

## Rolling hash
Treat a string as a number in base B modulo a prime M:
```text
hash(s[0..m−1]) = s[0]·B^(m−1) + s[1]·B^(m−2) + … + s[m−1]   (mod M)
```
Slide the window one step in O(1):
```text
newHash = (oldHash − s[i]·B^(m−1)) · B + s[i+m]   (mod M)
```

## Implementation
```java
static java.util.List<Integer> rabinKarp(String t, String p) {
    final long B = 256, M = 1_000_000_007L;
    int n = t.length(), m = p.length();
    java.util.List<Integer> hits = new java.util.ArrayList<>();
    if (m > n) return hits;
    long high = 1;                                   // B^(m-1) mod M
    for (int i = 1; i < m; i++) high = high * B % M;
    long hp = 0, ht = 0;
    for (int i = 0; i < m; i++) {
        hp = (hp * B + p.charAt(i)) % M;
        ht = (ht * B + t.charAt(i)) % M;
    }
    for (int s = 0; ; s++) {
        if (hp == ht && t.regionMatches(s, p, 0, m)) hits.add(s);   // verify: hashes can collide
        if (s + m >= n) break;
        ht = (ht - t.charAt(s) * high % M + M) % M;  // remove leading char (+M keeps it positive)
        ht = (ht * B + t.charAt(s + m)) % M;         // add trailing char
    }
    return hits;
}
// rabinKarp("abracadabra", "abra") → [0, 7]
```

## Complexity
| | Time |
|---|---|
| Preprocessing | O(m) |
| Expected matching | O(n + m) (few spurious hits with a large prime) |
| Worst case (many collisions, e.g. all windows equal) | O(nm) |
| Space | O(1) |

A **spurious hit** is a hash match without a real match; verifying characters keeps results correct (Las Vegas style).

## Multiple patterns
Put the hashes of k equal-length patterns in a `HashSet`; one pass over the text checks each window against all of them: **O(n + km)** expected.

## 2D pattern matching
Hash each row, then run Rabin-Karp vertically on row hashes to find a 2D pattern in an image or grid.

## Other uses of rolling hashes
- Longest repeated substring (binary search on length + set of window hashes)
- Longest common substring of two strings
- Comparing substrings in O(1) after O(n) prefix-hash preprocessing

## Common mistakes
- **Negative values** after subtraction modulo M: add M before taking `%`.
- **Overflow:** keep B·M below 2⁶³ (here 256 × 10⁹ fits in a long).
- **Skipping verification** and reporting hash matches as real matches.

## Remember it
> **"Hash the window, roll it along, double-check on a match."**

## Mind map
```text
Rabin-Karp
├── rolling polynomial hash mod prime
├── O(1) slide: remove lead char, shift, add new char
├── verify on hash match (spurious hits)
├── O(n + m) expected, O(nm) worst
└── shines with many patterns, 2D search, substring hashing
```

## Practice
With B = 10 and M = 13, what is the hash of "31" and of "14" (digits as values)? Roll from "31" in "314".

**Solution**
```text
hash("31") = 3·10 + 1 = 31 mod 13 = 5
roll: (5 − 3·10) · 10 + 4 = −246 → mod 13 = 1;  hash("14") = 14 mod 13 = 1 ✓
```

## Connects to
- Before: [Brute-Force String Matching](assets/string_matching.md)
- Next: [KMP Algorithm](assets/kmp_algorithm.md)
- Bridge to [Hashing Basics](assets/hashing_basics.md): Rolling hash compares windows fast

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
