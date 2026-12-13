# Binary Trees

> **In one line:** a binary tree gives each node at most two children, left and right; its shape (full, complete, perfect, skewed) decides how many nodes fit in a given height.

**Module 1 · Tree basics** · ⏱ 10 min · After: Tree Terminology

## Why it matters
Binary trees are the most used tree type: BSTs, heaps, AVL trees, expression trees and Huffman trees are all binary trees with extra rules.

## The node
```java
class Node {
    int data;
    Node left, right;
    Node(int data) { this.data = data; }
}

Node root = new Node(1);
root.left = new Node(2);
root.right = new Node(3);
root.left.left = new Node(4);
root.left.right = new Node(5);
```
```text
        1
       / \
      2   3
     / \
    4   5
```

## Types of binary trees
| Type | Rule | Example property |
|---|---|---|
| **Strict / full** | Every node has 0 or 2 children | leaves = internal + 1 |
| **Perfect** | Full and all leaves on the same level | 2^(h+1) − 1 nodes |
| **Complete** | All levels full except possibly the last, filled left to right | Fits perfectly in an array (heaps) |
| **Skewed** | Every node has one child | Height n − 1 |
| **Balanced** | Heights of subtrees differ by a small amount | Height O(log n) |

## Counting facts (height h in edges)
| Fact | Value |
|---|---|
| Max nodes at level l | 2^l |
| Max nodes in a tree of height h | 2^(h+1) − 1 |
| Min height for n nodes | ⌊log₂ n⌋ |
| Max height for n nodes | n − 1 |
| Null links in a tree of n nodes | n + 1 |
| Distinct binary tree shapes with n nodes | Catalan number Cₙ = (2n)! / ((n+1)! n!) |

## Array representation (for complete trees)
Store level by level. For index i (0-based):
```text
left(i)   = 2i + 1
right(i)  = 2i + 2
parent(i) = (i - 1) / 2
```
```java
int[] tree = {1, 2, 3, 4, 5};   // same tree as above
int leftOf2 = tree[2 * 1 + 1];  // children of index 1 (value 2) → 4
```
No pointers needed, which is why heaps use arrays.

## Basic operations (recursive)
```java
static int size(Node n)   { return n == null ? 0 : 1 + size(n.left) + size(n.right); }
static int height(Node n) { return n == null ? -1 : 1 + Math.max(height(n.left), height(n.right)); }
static int sum(Node n)    { return n == null ? 0 : n.data + sum(n.left) + sum(n.right); }
static int max(Node n) {
    if (n == null) return Integer.MIN_VALUE;
    return Math.max(n.data, Math.max(max(n.left), max(n.right)));
}
static boolean contains(Node n, int key) {
    return n != null && (n.data == key || contains(n.left, key) || contains(n.right, key));
}
```
Each visits every node once: **O(n) time**, **O(h) stack**.

## Applications
- Expression trees in compilers
- Huffman coding trees (compression)
- Binary search trees: search, insert, delete in O(log n) when balanced
- Priority queues (heaps): min/max in O(1), insert/delete in O(log n)

## Common mistakes
- **"Complete" vs "full".** Complete = filled left to right; full = 0 or 2 children.
- **Recursing without a null base case** → NullPointerException.

## Remember it
> **"Two kids max; null ends every path."**

## Mind map
```text
Binary tree
├── node: data, left, right
├── types: full · perfect · complete · skewed · balanced
├── counts: level l ≤ 2^l, height h ≤ 2^(h+1)-1 nodes, n+1 null links
├── array form (complete): 2i+1, 2i+2, (i-1)/2
└── recursive ops: size, height, sum, max, search → O(n)
```

## Practice
Count the leaves of a binary tree.

**Solution**
```java
static int leaves(Node n) {
    if (n == null) return 0;
    if (n.left == null && n.right == null) return 1;
    return leaves(n.left) + leaves(n.right);
}
```

## Connects to
- Before: [Tree Terminology](assets/tree_basics.md)
- Next: [Tree Traversals](assets/tree_traversals.md)
- Bridge to [Binary Heaps](assets/binary_heaps.md): A heap is a complete binary tree

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
