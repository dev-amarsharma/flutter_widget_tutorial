# Symbol Tables

> **In one line:** a symbol table (map / dictionary) stores key-value pairs and supports put, get and delete; it can be built on arrays, lists, BSTs or hash tables with very different costs.

**Module 1 · Symbol tables** · ⏱ 8 min · Start here

## Why it matters
Compilers map variable names to types, DNS maps names to IP addresses, caches map URLs to pages. "Look up a value by key" is one of the most common operations in software.

## What is a symbol table?
A symbol table associates **keys** with **values**:
| Operation | Meaning |
|---|---|
| `put(key, value)` | Insert or replace |
| `get(key)` | Value for key (or null) |
| `delete(key)` | Remove the pair |
| `contains(key)` | Is the key present? |
| `size()`, `isEmpty()` | Status |
| Ordered tables: `min`, `max`, `floor`, `ceiling`, `rank`, `select`, range queries | Need ordered keys |

Rules commonly used: keys are unique (put replaces), keys are not null.

## Implementations compared
| Implementation | get | put | delete | Ordered ops |
|---|---|---|---|---|
| Unordered array / linked list | O(n) | O(n) | O(n) | ❌ |
| Ordered array (binary search) | O(log n) | O(n) | O(n) | ✅ |
| BST (unbalanced) | O(log n) avg, O(n) worst | same | same | ✅ |
| Balanced BST (AVL, red-black) | O(log n) | O(log n) | O(log n) | ✅ |
| **Hash table** | **O(1)** avg | **O(1)** avg | **O(1)** avg | ❌ |

## A simple linked-list symbol table
```java
class ListST<K, V> {
    private class Node { K key; V val; Node next; Node(K k, V v, Node n) { key = k; val = v; next = n; } }
    private Node head;

    V get(K key) {
        for (Node n = head; n != null; n = n.next) if (n.key.equals(key)) return n.val;
        return null;
    }
    void put(K key, V val) {
        for (Node n = head; n != null; n = n.next)
            if (n.key.equals(key)) { n.val = val; return; }   // replace
        head = new Node(key, val, head);                        // insert at front
    }
}
```

## Symbol tables in Java
```java
java.util.Map<String, Integer> hash = new java.util.HashMap<>();      // O(1) avg, no order
java.util.Map<String, Integer> linked = new java.util.LinkedHashMap<>(); // insertion order
java.util.TreeMap<String, Integer> tree = new java.util.TreeMap<>();  // sorted, O(log n)

hash.put("apple", 3);
hash.merge("apple", 1, Integer::sum);          // apple → 4
hash.getOrDefault("pear", 0);                  // 0
hash.computeIfAbsent("fig", k -> 7);

tree.put("b", 2); tree.put("a", 1); tree.put("d", 4);
tree.firstKey();                               // "a"
tree.ceilingKey("c");                          // "d"
tree.subMap("a", true, "c", true);             // {a=1, b=2}
```

## Example: word frequency
```java
static java.util.Map<String, Integer> frequencies(String text) {
    java.util.Map<String, Integer> freq = new java.util.TreeMap<>();   // sorted output
    for (String w : text.toLowerCase().split("\\W+"))
        if (!w.isEmpty()) freq.merge(w, 1, Integer::sum);
    return freq;
}
```

## Choosing
| Need | Use |
|---|---|
| Fastest lookups, no order | `HashMap` |
| Iterate in insertion order, LRU cache | `LinkedHashMap` |
| Sorted keys, floor/ceiling, ranges | `TreeMap` |
| Keys are enums | `EnumMap` (array-backed, very fast) |
| Concurrent access | `ConcurrentHashMap` |

## Common mistakes
- **Mutable keys:** changing a key object after inserting it breaks lookups.
- **Custom key classes without `equals` and `hashCode`** (or `Comparable` for `TreeMap`).
- **Assuming `HashMap` iteration order is stable or sorted.**

## Remember it
> **"Need speed → hash. Need order → tree. Need history → linked."**

## Mind map
```text
Symbol table (map)
├── ops: put, get, delete, contains (+ ordered: min, floor, rank, range)
├── implementations: list O(n), ordered array, BST, balanced BST O(log n), hash O(1)
├── Java: HashMap, LinkedHashMap, TreeMap, EnumMap, ConcurrentHashMap
└── keys: immutable, equals + hashCode (or Comparable)
```

## Practice
Which map would you use to print the top-level domains of URLs in alphabetical order with their counts?

**Solution**
```text
TreeMap<String, Integer>: keys stay sorted; use merge(tld, 1, Integer::sum).
```

## Connects to
- Next: [Hashing Basics](assets/hashing_basics.md)
- Bridge to [Binary Search Trees](assets/binary_search_trees.md): A BST is an ordered symbol table

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 13 and 14, Symbol Tables; Hashing.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
