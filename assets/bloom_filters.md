# Bloom Filters

> **In one line:** a Bloom filter is a bit array plus k hash functions that answers 'possibly in the set' or 'definitely not' using tiny memory; false positives are possible, false negatives are not.

**Module 3 · Applied** · ⏱ 10 min · After: Open Addressing

## Why it matters
Databases (Cassandra, HBase, RocksDB), browsers (malicious URL checks), CDNs and spell checkers use Bloom filters to skip expensive lookups for items that are definitely absent, using a few bits per item.

## How it works
- A bit array of m bits, all 0, and k independent hash functions.
- **Add x:** set bits `h₁(x), …, h_k(x)` to 1.
- **Query x:** if any of those bits is 0 → **definitely not** in the set. If all are 1 → **possibly** in the set.
```text
m = 10, k = 2
add "cat": h1 = 1, h2 = 6 → bits 1, 6
add "dog": h1 = 3, h2 = 6 → bits 3, 6
query "cow": h1 = 1, h2 = 3 → both 1 → "possibly" (false positive!)
query "ant": h1 = 2, h2 = 6 → bit 2 is 0 → "definitely not"
```

## Implementation
```java
class BloomFilter {
    private final java.util.BitSet bits;
    private final int m, k;

    BloomFilter(int expectedItems, double falsePositiveRate) {
        m = (int) Math.ceil(-expectedItems * Math.log(falsePositiveRate) / (Math.log(2) * Math.log(2)));
        k = Math.max(1, (int) Math.round((double) m / expectedItems * Math.log(2)));
        bits = new java.util.BitSet(m);
    }

    // Double hashing trick: g_i(x) = h1(x) + i·h2(x) simulates k hash functions
    private int index(String s, int i) {
        int h1 = s.hashCode();
        int h2 = (h1 >>> 16) | 1;                       // odd, never 0
        return Math.floorMod(h1 + i * h2, m);
    }

    void add(String s) { for (int i = 0; i < k; i++) bits.set(index(s, i)); }

    boolean mightContain(String s) {
        for (int i = 0; i < k; i++) if (!bits.get(index(s, i))) return false;   // definitely not
        return true;                                                               // maybe
    }
}
```
(Production filters use stronger hashes such as MurmurHash; Guava ships `BloomFilter`.)

## The maths
With n items, m bits and k hashes:
```text
false positive rate p ≈ (1 − e^(−kn/m))^k
optimal k = (m / n) · ln 2
bits needed m = −n · ln p / (ln 2)²   ≈ 9.6 bits per item for p = 1%
```
| Target p | Bits per item | k |
|---|---|---|
| 10% | 4.8 | 3 |
| 1% | 9.6 | 7 |
| 0.1% | 14.4 | 10 |

## Properties
| | Bloom filter |
|---|---|
| Insert / query | O(k) |
| False negatives | **Never** |
| False positives | Yes, tunable |
| Delete | ❌ (clearing a bit may remove other items) |
| Memory | A few bits per item, independent of item size |

**Counting Bloom filters** replace bits with small counters to support deletion. **Cuckoo filters** support deletion with similar space.

## Typical use
```text
request key → Bloom filter says "definitely not"? → skip the disk read
                                 "maybe"        → read from disk (rare false positive costs one wasted read)
```

## Problems where hash tables struggle
- Huge key sets that don't fit in memory → Bloom filter as a pre-check.
- Need for ordering or ranges → trees.
- Approximate counting of distinct items → HyperLogLog (another probabilistic structure).

## Common mistakes
- **Treating "maybe" as "yes".** Always confirm with the real store if correctness matters.
- **Undersizing m**: the false positive rate rises quickly as the filter fills.

## Remember it
> **"Bloom says NO for sure, YES maybe."**

## Mind map
```text
Bloom filter
├── m-bit array + k hash functions
├── add: set k bits; query: all k set? maybe : definitely not
├── no false negatives; tunable false positives
├── p ≈ (1 − e^(−kn/m))^k; k_opt = (m/n) ln 2; ~9.6 bits/item at 1%
├── no delete (counting Bloom / cuckoo filter do)
└── uses: DB/SSTable lookups, URL blacklists, caches
```

## Practice
You expect 1,000,000 URLs and accept a 1% false-positive rate. Roughly how much memory?

**Solution**
```text
≈ 9.6 bits × 10⁶ ≈ 9.6 Mbit ≈ 1.2 MB, with k ≈ 7 hash functions.
```

## Connects to
- Before: [Open Addressing](assets/open_addressing.md)
- Next: [Hashing Problems](assets/hashing_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 13 and 14, Symbol Tables; Hashing.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
