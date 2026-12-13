# Tries

> **In one line:** a trie stores strings character by character along paths from the root, so insert and search cost O(L) for a word of length L regardless of how many words are stored, and prefix queries are natural.

**Module 2 · String structures** · ⏱ 12 min · After: Boyer-Moore & Finite Automata

## Why it matters
Autocomplete, spell checkers, IP routing (longest prefix match), word games and T9 keyboards use tries. They answer "which words start with…?" instantly.

## Structure
Each node has up to |Σ| children and a flag marking the end of a word.
```text
words: car, cat, cart, dog
        (root)
        /    \
       c      d
       |      |
       a      o
      / \     |
     r*  t*   g*
     |
     t*         (* = end of word)
```

## Implementation (lowercase a–z)
```java
class Trie {
    private static class Node {
        Node[] next = new Node[26];
        boolean end;
        int prefixCount;                    // words passing through this node
    }
    private final Node root = new Node();

    void insert(String w) {                 // O(L)
        Node cur = root;
        for (char c : w.toCharArray()) {
            int i = c - 'a';
            if (cur.next[i] == null) cur.next[i] = new Node();
            cur = cur.next[i];
            cur.prefixCount++;
        }
        cur.end = true;
    }

    boolean contains(String w) { Node n = walk(w); return n != null && n.end; }
    boolean startsWith(String prefix) { return walk(prefix) != null; }
    int countPrefix(String prefix) { Node n = walk(prefix); return n == null ? 0 : n.prefixCount; }

    private Node walk(String s) {
        Node cur = root;
        for (char c : s.toCharArray()) {
            cur = cur.next[c - 'a'];
            if (cur == null) return null;
        }
        return cur;
    }

    java.util.List<String> autocomplete(String prefix) {
        java.util.List<String> out = new java.util.ArrayList<>();
        Node n = walk(prefix);
        if (n != null) collect(n, new StringBuilder(prefix), out);
        return out;
    }
    private void collect(Node n, StringBuilder sb, java.util.List<String> out) {
        if (n.end) out.add(sb.toString());
        for (int i = 0; i < 26; i++) if (n.next[i] != null) {
            sb.append((char) ('a' + i));
            collect(n.next[i], sb, out);
            sb.deleteCharAt(sb.length() - 1);
        }
    }
}
// insert car, cat, cart, dog → autocomplete("ca") = [car, cart, cat]
```

## Complexity
| Operation | Time |
|---|---|
| Insert / search / delete | O(L) |
| Prefix check / count | O(L) |
| Autocomplete | O(L + size of output subtree) |
| Space | O(total characters × |Σ|) with arrays, less with maps |

## Children as array vs map
| | `Node[26]` | `HashMap<Character, Node>` |
|---|---|---|
| Speed | Fastest | Slower (hashing) |
| Memory | 26 references per node, mostly null | Proportional to actual children |
| Alphabet | Fixed, small | Any Unicode |

## Variants
- **Compressed trie / radix tree (Patricia):** merge single-child chains into one edge labelled with a string. Used in routers and Linux kernel.
- **Ternary search tree:** next lesson, saves memory.
- **Suffix trie:** a trie of all suffixes (leads to suffix trees).
- **Aho-Corasick:** trie + failure links to find many patterns in one pass.

## Hash table vs trie vs BST for strings
| | Hash table | BST | Trie |
|---|---|---|---|
| Lookup | O(L) avg | O(L log n) | O(L) |
| Prefix queries | ❌ | Range trick | ✅ native |
| Sorted iteration | ❌ | ✅ | ✅ (DFS order) |
| Memory | Low | Low | High |

## Common mistakes
- **Forgetting the `end` flag**: "car" would appear to exist just because "cart" does.
- **Assuming lowercase input**: validate or use a map for general alphabets.

## Remember it
> **"One edge per letter; walk the word, check the flag."**

## Mind map
```text
Trie (prefix tree)
├── node: children[] + end flag (+ prefix count)
├── insert / search / startsWith: O(L)
├── autocomplete: walk prefix, DFS subtree
├── array children (fast, memory-hungry) vs map (flexible)
└── variants: radix tree, TST, suffix trie, Aho-Corasick
```

## Practice
Count how many inserted words have the prefix "ca" after inserting car, cat, cart, dog.

**Solution**
```text
countPrefix("ca") = 3 (car, cat, cart) using the prefixCount stored in the 'a' node.
```

## Connects to
- Before: [Boyer-Moore & Finite Automata](assets/boyer_moore.md)
- Next: [Ternary Search Trees](assets/ternary_search_trees.md)
- Bridge to [String Problems](assets/string_problems.md): Prefix queries on many words

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
