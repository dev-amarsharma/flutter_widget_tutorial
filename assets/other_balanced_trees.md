# Red-Black, Splay & Augmented Trees

> **In one line:** red-black trees balance with node colours, splay trees move accessed keys to the root, B-trees keep many keys per node for disks, and augmented trees store extra data like subtree size.

**Module 3 · Search trees** · ⏱ 12 min · After: AVL Trees

## Why it matters
Java's `TreeMap`, database indexes and many caches use these variants. Knowing what each optimises helps you pick the right tool and answer system-design questions.

## Red-black trees
Every node is red or black, with five rules:
1. Every node is red or black.
2. The root is black.
3. Leaves (null) are black.
4. A red node has black children (no two reds in a row).
5. Every path from a node to its descendant leaves has the same number of black nodes.

Result: the longest path is at most twice the shortest, so **height ≤ 2 log₂(n + 1)**. Fixes after insert/delete use recolouring plus at most **2 rotations (insert)** or **3 (delete)**.

Used by: `java.util.TreeMap`, `TreeSet`, `HashMap` bins with many collisions (treeified buckets), the Linux CFS scheduler.

## Splay trees
After every access, **splay** the node to the root with rotations (zig, zig-zig, zig-zag).
- Recently used keys are near the top: great for caches and locality.
- **Amortized O(log n)** per operation, but a single operation can be O(n).
- No extra balance information stored.

## B-trees and B+ trees
A B-tree of order m stores up to m − 1 sorted keys per node and has up to m children. All leaves are at the same depth.
```text
                 [ 30 | 60 ]
               /      |      \
     [10|20]      [40|50]     [70|80|90]
```
- Height is O(log_m n): with m = 1000, a billion keys need only ~3 levels.
- Designed for **disks and SSDs**: one node = one disk page, so few reads.
- B+ trees keep all values in leaves linked in order → fast range scans. Used by MySQL InnoDB, PostgreSQL indexes, file systems.

## 2-3 trees
A B-tree of order 3: nodes have 1 key/2 children or 2 keys/3 children. Red-black trees are a binary encoding of 2-3(-4) trees.

## Augmented trees: order statistics
Store the **subtree size** in each node to answer rank queries in O(log n).
```java
class SNode {
    int key, size = 1;       // size of the subtree rooted here
    SNode left, right;
    SNode(int k) { key = k; }
}
static int size(SNode n) { return n == null ? 0 : n.size; }

static SNode insert(SNode n, int key) {
    if (n == null) return new SNode(key);
    if (key < n.key) n.left = insert(n.left, key); else n.right = insert(n.right, key);
    n.size = 1 + size(n.left) + size(n.right);
    return n;
}

// k-th smallest (1-based) in O(h)
static int select(SNode n, int k) {
    int leftSize = size(n.left);
    if (k <= leftSize) return select(n.left, k);
    if (k == leftSize + 1) return n.key;
    return select(n.right, k - leftSize - 1);
}
```

## Interval trees
Each node stores an interval [lo, hi] keyed by lo, plus the **maximum hi** in its subtree. Query "which intervals overlap x?" in O(log n + k). Used in calendars and genome analysis.

## Scapegoat and treaps (brief)
- **Scapegoat tree:** rebuilds an unbalanced subtree from scratch occasionally; amortized O(log n), no per-node balance data.
- **Treap:** BST by key + heap by random priority; expected O(log n).

## Summary table
| Tree | Balance idea | Guarantee | Typical use |
|---|---|---|---|
| AVL | Heights differ ≤ 1 | Worst O(log n) | Read-heavy lookups |
| Red-black | Colours | Worst O(log n) | `TreeMap`, kernels |
| Splay | Move to root | Amortized O(log n) | Caches |
| B / B+ | Many keys per node | O(log_m n) | Databases, file systems |
| Augmented | Extra fields | Depends on base | Rank, intervals |

## Common mistakes
- **Assuming `HashMap` never uses trees.** Since Java 8, buckets with ≥ 8 entries become red-black trees.
- **Expecting splay trees to have O(log n) worst case per operation.** It is amortized.

## Remember it
> **"AVL is strict, Red-black is relaxed, Splay is lazy, B-trees are wide."**

## Mind map
```text
Balanced tree variants
├── red-black: colour rules, height ≤ 2 log n, TreeMap
├── splay: move accessed node to root, amortized
├── B / B+ trees: wide nodes, disk pages, databases
├── 2-3 trees: basis of red-black
└── augmented: subtree size (rank/select), interval max (overlaps)
```

## Practice
In an order-statistic tree, the root has left subtree size 5. Where is the 7th smallest key?

**Solution**
```text
k = 7 > 5 + 1, so it is the (7 − 6) = 1st smallest key in the right subtree.
```

## Connects to
- Before: [AVL Trees](assets/avl_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
