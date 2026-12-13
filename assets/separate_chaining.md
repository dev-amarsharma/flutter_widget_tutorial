# Separate Chaining

> **In one line:** separate chaining stores all keys that hash to the same slot in a list (or tree) hanging off that slot; it tolerates load factors above 1 and is how Java's HashMap works.

**Module 2 · Collisions** · ⏱ 10 min · After: Hashing Basics

## Why it matters
Chaining is the simplest robust collision strategy and the one used by `java.util.HashMap`. Implementing it is a common interview task.

## Idea
Each bucket holds a linked list of entries. Insert → hash to a bucket, update if the key exists, else prepend.
```text
m = 5, h(k) = k mod 5
0: → 10 → 25
1:
2: → 7
3: → 13 → 3 → 18
4:
```

## Implementation
```java
class ChainedHashMap<K, V> {
    private static class Entry<K, V> {
        final K key; V value; Entry<K, V> next;
        Entry(K k, V v, Entry<K, V> n) { key = k; value = v; next = n; }
    }
    private Entry<K, V>[] table;
    private int size;

    @SuppressWarnings("unchecked")
    ChainedHashMap() { table = (Entry<K, V>[]) new Entry[16]; }

    private int index(Object key, int m) { return (key.hashCode() & 0x7fffffff) % m; }

    V get(K key) {
        for (Entry<K, V> e = table[index(key, table.length)]; e != null; e = e.next)
            if (e.key.equals(key)) return e.value;
        return null;
    }

    void put(K key, V value) {
        int i = index(key, table.length);
        for (Entry<K, V> e = table[i]; e != null; e = e.next)
            if (e.key.equals(key)) { e.value = value; return; }     // update
        table[i] = new Entry<>(key, value, table[i]);               // prepend
        if (++size > table.length * 3 / 4) resize();                // keep α ≤ 0.75
    }

    boolean remove(K key) {
        int i = index(key, table.length);
        Entry<K, V> prev = null;
        for (Entry<K, V> e = table[i]; e != null; prev = e, e = e.next) {
            if (e.key.equals(key)) {
                if (prev == null) table[i] = e.next; else prev.next = e.next;
                size--;
                return true;
            }
        }
        return false;
    }

    @SuppressWarnings("unchecked")
    private void resize() {
        Entry<K, V>[] old = table;
        table = (Entry<K, V>[]) new Entry[old.length * 2];
        for (Entry<K, V> head : old)
            for (Entry<K, V> e = head; e != null; e = e.next) {
                int i = index(e.key, table.length);                 // rehash into the bigger table
                table[i] = new Entry<>(e.key, e.value, table[i]);
            }
    }
    int size() { return size; }
}
```

## Analysis (simple uniform hashing)
| Operation | Average | Worst |
|---|---|---|
| Search hit | O(1 + α/2) | O(n) |
| Search miss | O(1 + α) | O(n) |
| Insert (with duplicate check) | O(1 + α) | O(n) |
| Delete | O(1 + α) | O(n) |

The worst case happens when every key lands in one bucket (bad hash or an attack).

## How Java's HashMap improves the worst case
- Table size is a **power of two**; the hash is spread with `h ^ (h >>> 16)`.
- When a single bucket reaches **8** entries (and the table has ≥ 64 buckets), the list is **treeified** into a red-black tree → worst case O(log n) per bucket.
- Resizes at load factor 0.75, splitting each bucket into "stay" and "move by oldCapacity".

## Pros and cons
| ✅ | ❌ |
|---|---|
| Simple; deletion is easy | Extra memory for node objects and pointers |
| Works even when α > 1 | Poor cache locality (pointer chasing) |
| Degrades gracefully | Chains can grow long with a bad hash |

## Common mistakes
- **Forgetting to rehash every entry** on resize (indices change with m).
- **Not checking for an existing key** before inserting → duplicates.

## Remember it
> **"Same bucket? Join the chain."**

## Mind map
```text
Separate chaining
├── bucket = linked list (Java: list → red-black tree at 8)
├── put: hash, scan chain, update or prepend
├── average O(1 + α); worst O(n) (O(log n) with treeify)
├── resize: double m, rehash all entries
└── pros: simple, α > 1 OK; cons: memory, cache misses
```

## Practice
Insert 15, 11, 27, 8, 12 into a 7-slot chained table with `h(k) = k mod 7`. Which bucket holds a chain of length > 1?

**Solution**
```text
15 → 1, 11 → 4, 27 → 6, 8 → 1, 12 → 5. Bucket 1 holds 8 → 15.
```

## Connects to
- Before: [Hashing Basics](assets/hashing_basics.md)
- Next: [Open Addressing](assets/open_addressing.md)
- Bridge to [Singly Linked List](assets/singly_linked_list.md): Each bucket is a linked list

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 13 and 14, Symbol Tables; Hashing.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
