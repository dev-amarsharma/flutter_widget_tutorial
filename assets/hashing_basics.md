# Hashing Basics

> **In one line:** hashing maps a key to an array index with a hash function, giving O(1) average lookups; collisions are inevitable and the load factor controls how often they happen.

**Module 1 · Symbol tables** · ⏱ 12 min · After: Symbol Tables

## Why it matters
Hash tables are the most used data structure in practice: `HashMap`, `HashSet`, caches, database indexes, compilers, deduplication. Understanding hashing explains both their speed and their pitfalls.

## Why hashing?
Direct addressing (`table[key]`) is O(1) but needs an array as large as the key universe: impossible for strings or 64-bit numbers. Hashing compresses huge key spaces into a small table.

## Components
1. **Hash table:** an array of m slots (buckets).
2. **Hash function:** `h(key) → 0..m−1`.
3. **Collision resolution:** what to do when two keys land in the same slot.

## Good hash functions
A good hash function is:
- **Deterministic:** same key → same hash.
- **Fast** to compute.
- **Uniform:** spreads keys evenly across slots.
- Uses **all** of the key (all characters / bits).

Common techniques:
| Method | Formula |
|---|---|
| Division | `h(k) = k mod m` (m a prime not near a power of 2) |
| Multiplication | `h(k) = ⌊m · frac(k · A)⌋`, A ≈ 0.618 |
| Polynomial (strings) | `h(s) = s[0]·31^(n−1) + … + s[n−1]` |
| Universal hashing | Random choice from a family of functions |

## Java's hashCode for strings
```java
// What String.hashCode() computes (Horner's rule with base 31)
static int stringHash(String s) {
    int h = 0;
    for (int i = 0; i < s.length(); i++) h = 31 * h + s.charAt(i);   // overflow wraps, that's fine
    return h;
}
// stringHash("abc") == "abc".hashCode() == 96354
```

## From hashCode to bucket index
```java
static int indexFor(Object key, int capacity) {          // capacity is a power of two
    int h = key.hashCode();
    h ^= (h >>> 16);                                      // spread high bits (as HashMap does)
    return h & (capacity - 1);                            // fast modulo for powers of two
}
```
Never use `Math.abs(h) % m`: `Math.abs(Integer.MIN_VALUE)` is still negative. Use `(h & 0x7fffffff) % m` or `Math.floorMod(h, m)`.

## Load factor
```text
α = n / m   (keys stored ÷ slots)
```
- Chaining: average chain length = α; expected search O(1 + α).
- Open addressing: α must stay < 1; performance drops sharply as α → 1.
- Java's `HashMap` resizes (doubles) when α exceeds **0.75**.

## Collisions are unavoidable
By the **pigeonhole principle**, more possible keys than slots ⇒ collisions. The **birthday paradox**: with just 23 people, the chance two share a birthday (365 slots) exceeds 50%. Collisions appear early, so resolution strategies matter (next two lessons).

## The equals/hashCode contract
```java
record Point(int x, int y) {}     // records generate consistent equals and hashCode

final class Person {
    private final String name; private final int age;
    Person(String name, int age) { this.name = name; this.age = age; }
    @Override public boolean equals(Object o) {
        return o instanceof Person p && p.age == age && p.name.equals(name);
    }
    @Override public int hashCode() { return java.util.Objects.hash(name, age); }
}
```
**If `a.equals(b)` then `a.hashCode() == b.hashCode()`.** The reverse need not hold. Breaking this means `HashMap.get` cannot find keys you put.

## How hashing achieves O(1)
Compute the hash (O(key length)), jump to the bucket, check a short chain/probe sequence (O(1 + α)). Keeping α bounded by resizing keeps every operation O(1) on average; resizing itself is amortized O(1).

## When hash tables are not suitable
- You need keys in **sorted order**, range queries, min/max, or nearest key → use a tree.
- **Worst-case guarantees** are required (adversarial inputs can force collisions).
- Memory is tight and the key set is small and dense → a plain array may be better.

## Common mistakes
- **Overriding `equals` without `hashCode`.**
- **Using mutable fields in `hashCode`.**
- **Negative indices** from `hashCode() % m`.

## Remember it
> **"Hash to a bucket, keep buckets short, resize before it's crowded."**

## Mind map
```text
Hashing
├── table (m slots) + hash function + collision resolution
├── good hash: deterministic, fast, uniform, uses all bits
├── String.hashCode: 31·h + c
├── index: spread bits, & (m-1) or floorMod
├── load factor α = n/m (HashMap resizes at 0.75)
├── collisions inevitable (pigeonhole, birthday paradox)
└── contract: equals ⇒ same hashCode
```

## Practice
A table of size 10 uses `h(k) = k mod 10`. Where do 15, 25, 37 go, and what happens?

**Solution**
```text
15 → 5, 25 → 5 (collision with 15), 37 → 7.
A collision-resolution strategy must handle 25.
```

## Connects to
- Before: [Symbol Tables](assets/symbol_tables.md)
- Next: [Separate Chaining](assets/separate_chaining.md)
- Bridge to [Rabin-Karp](assets/rabin_karp.md): Rolling hash compares windows fast
- Bridge to [Bit Manipulation](assets/bit_manipulation.md): Hash functions mix bits

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 13 and 14, Symbol Tables; Hashing.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
