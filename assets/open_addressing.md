# Open Addressing

> **In one line:** open addressing keeps every key inside the array itself and resolves collisions by probing other slots: linear, quadratic or double hashing; the load factor must stay well below 1.

**Module 2 · Collisions** · ⏱ 12 min · After: Separate Chaining

## Why it matters
Open addressing avoids node objects and pointer chasing, so it is cache-friendly and memory-lean. Python dicts, Java's `IdentityHashMap` and `ThreadLocal` maps, and many high-performance libraries use it.

## Idea
On a collision, probe a sequence of slots `h(k, 0), h(k, 1), h(k, 2), …` until an empty one is found. Searching follows the same sequence until it finds the key or an empty slot.

## Probing strategies
| Strategy | Probe i | Problem |
|---|---|---|
| **Linear** | (h(k) + i) mod m | **Primary clustering**: runs of filled slots grow |
| **Quadratic** | (h(k) + c₁i + c₂i²) mod m | **Secondary clustering**: same start → same sequence; may not visit all slots |
| **Double hashing** | (h₁(k) + i · h₂(k)) mod m | Best spread; h₂(k) must never be 0 and should be coprime with m |

Example h₂: `h₂(k) = R − (k mod R)` for a prime R < m.

## Linear probing implementation
```java
class LinearProbingMap {
    private int[] keys = new int[16];
    private int[] vals = new int[16];
    private boolean[] used = new boolean[16];
    private int size;

    private int hash(int key, int m) { return (Integer.hashCode(key) & 0x7fffffff) % m; }

    void put(int key, int val) {
        if (size >= keys.length / 2) resize(keys.length * 2);   // keep α ≤ 0.5
        int i = hash(key, keys.length);
        while (used[i]) {
            if (keys[i] == key) { vals[i] = val; return; }      // update
            i = (i + 1) % keys.length;                          // probe next slot
        }
        keys[i] = key; vals[i] = val; used[i] = true; size++;
    }

    Integer get(int key) {
        for (int i = hash(key, keys.length); used[i]; i = (i + 1) % keys.length)
            if (keys[i] == key) return vals[i];
        return null;                                            // hit an empty slot
    }

    private void resize(int cap) {
        int[] ok = keys, ov = vals; boolean[] ou = used;
        keys = new int[cap]; vals = new int[cap]; used = new boolean[cap]; size = 0;
        for (int i = 0; i < ok.length; i++) if (ou[i]) put(ok[i], ov[i]);
    }
}
```

## Deletion is tricky
Simply emptying a slot breaks probe chains: a later key in the same cluster becomes unreachable. Options:
- **Tombstones:** mark the slot "deleted"; search continues past it, insert may reuse it.
- **Re-insert the rest of the cluster** after the deleted slot (works for linear probing).

## Expected probes (uniform hashing)
| Load factor α | Successful search (linear) | Unsuccessful (linear) |
|---|---|---|
| 0.5 | 1.5 | 2.5 |
| 0.75 | 2.5 | 8.5 |
| 0.9 | 5.5 | 50.5 |

Formulas (Knuth): hit ≈ ½(1 + 1/(1 − α)), miss ≈ ½(1 + 1/(1 − α)²). Keep α ≤ ~0.5–0.7.

## Chaining vs open addressing
| | Separate chaining | Open addressing |
|---|---|---|
| α can exceed 1 | ✅ | ❌ |
| Memory | Nodes + pointers | Just arrays |
| Cache behaviour | Poor | **Excellent** (linear probing) |
| Deletion | Easy | Tombstones or re-insert |
| Sensitivity to α | Gradual | Sharp near 1 |
| Clustering | None | Primary/secondary (except double hashing) |

## Advanced variants
- **Robin Hood hashing:** on collision, the key that has travelled further keeps the slot → shorter worst-case probes.
- **Cuckoo hashing:** two tables and two hash functions; a key lives in one of exactly two places → O(1) worst-case lookup.

## Common mistakes
- **Letting the table fill up**: an unsuccessful search loops forever. Resize early.
- **Emptying slots on delete** without tombstones.
- **Double hashing with h₂(k) = 0** → stuck on one slot.

## Remember it
> **"No vacancy? Knock on the next door (linear), skip doors (quadratic), or use a second key (double)."**

## Mind map
```text
Open addressing (keys live in the array)
├── probe sequences
│   ├── linear: +1 → primary clustering, best cache
│   ├── quadratic: +i² → secondary clustering
│   └── double hashing: +i·h₂(k) → best spread
├── delete: tombstones or re-insert cluster
├── keep α ≤ ~0.5–0.7; probes explode near 1
└── variants: Robin Hood, cuckoo (O(1) worst lookup)
```

## Practice
Insert 18, 41, 22, 44, 59, 32 into an 11-slot table with linear probing and `h(k) = k mod 11`.

**Solution**
```text
18 → 7, 41 → 8, 22 → 0, 44 → 0 taken → 1, 59 → 4, 32 → 10.
Slots: 0:22 1:44 4:59 7:18 8:41 10:32
```

## Connects to
- Before: [Separate Chaining](assets/separate_chaining.md)
- Next: [Bloom Filters](assets/bloom_filters.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 13 and 14, Symbol Tables; Hashing.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
