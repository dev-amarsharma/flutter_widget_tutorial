# Ternary Search Trees

> **In one line:** a ternary search tree stores one character per node with three children (less, equal, greater), combining a trie's prefix power with a BST's memory efficiency.

**Module 2 · String structures** · ⏱ 10 min · After: Tries

## Why it matters
Tries waste memory on empty child slots; hash tables can't do prefix queries. Ternary search trees (TSTs) sit in between: compact, fast, and great for autocomplete over large dictionaries.

## Structure
Each node holds a character and three links:
- **lo:** words whose character at this position is smaller
- **eq:** words that match this character (move to the next character)
- **hi:** words whose character is larger
```text
words inserted in order: cat, cup, at, bug   (* = end of word)
c
├─lo─ a
│     ├─eq─ t*                  "at"
│     └─hi─ b ─eq─ u ─eq─ g*    "bug"
└─eq─ a
      ├─eq─ t*                  "cat"
      └─hi─ u ─eq─ p*           "cup"
```

## Implementation
```java
class TST<V> {
    private class Node {
        char c; Node lo, eq, hi; V val;
        Node(char c) { this.c = c; }
    }
    private Node root;

    void put(String key, V val) { root = put(root, key, val, 0); }
    private Node put(Node n, String key, V val, int d) {
        char c = key.charAt(d);
        if (n == null) n = new Node(c);
        if (c < n.c) n.lo = put(n.lo, key, val, d);
        else if (c > n.c) n.hi = put(n.hi, key, val, d);
        else if (d < key.length() - 1) n.eq = put(n.eq, key, val, d + 1);
        else n.val = val;                                   // end of key
        return n;
    }

    V get(String key) {
        Node n = get(root, key, 0);
        return n == null ? null : n.val;
    }
    private Node get(Node n, String key, int d) {
        while (n != null) {
            char c = key.charAt(d);
            if (c < n.c) n = n.lo;
            else if (c > n.c) n = n.hi;
            else if (d < key.length() - 1) { n = n.eq; d++; }
            else return n;
        }
        return null;
    }

    java.util.List<String> keysWithPrefix(String prefix) {
        java.util.List<String> out = new java.util.ArrayList<>();
        Node n = get(root, prefix, 0);
        if (n == null) return out;
        if (n.val != null) out.add(prefix);
        collect(n.eq, new StringBuilder(prefix), out);
        return out;
    }
    private void collect(Node n, StringBuilder sb, java.util.List<String> out) {
        if (n == null) return;
        collect(n.lo, sb, out);
        sb.append(n.c);
        if (n.val != null) out.add(sb.toString());
        collect(n.eq, sb, out);
        sb.deleteCharAt(sb.length() - 1);
        collect(n.hi, sb, out);
    }
}
```

## Complexity
| Operation | Typical |
|---|---|
| Search hit | O(L + log n) character comparisons |
| Search miss | Often much less than L |
| Insert | O(L + log n) |
| Space | 3 links per node, one node per stored character (far less than a 26-way trie) |

Insert words in **random order** (or balance) to keep the lo/hi parts shallow; sorted insertion degrades like an unbalanced BST.

## Comparing BSTs, tries and TSTs for strings
| | BST of strings | Trie (R-way) | TST |
|---|---|---|---|
| Search | O(L · log n) char compares | O(L) | O(L + log n) |
| Memory | n nodes | n·L·R links worst | ~3 links per char |
| Prefix queries | Awkward | ✅ | ✅ |
| Sorted iteration | ✅ | ✅ | ✅ |
| Large alphabets (Unicode) | ✅ | ❌ (R huge) | ✅ |

## Common mistakes
- **Inserting keys in sorted order**, creating long lo/hi chains.
- **Empty string keys**: `charAt(0)` fails; reject or handle separately.

## Remember it
> **"Less goes left, equal goes down, greater goes right."**

## Mind map
```text
Ternary search tree
├── node: char + lo / eq / hi (+ value)
├── search: BST-like on chars, eq moves to next char
├── O(L + log n), compact memory
├── prefix queries like a trie
└── insert in random order to stay balanced
```

## Practice
In a TST, which link do you follow when the current key character equals the node character and more characters remain?

**Solution**
```text
The eq (middle) link, and advance to the next character of the key.
```

## Connects to
- Before: [Tries](assets/tries.md)
- Next: [Suffix Trees & Arrays](assets/suffix_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
