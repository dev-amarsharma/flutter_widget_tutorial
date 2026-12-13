# Tree Terminology

> **In one line:** a tree is a hierarchy of nodes connected by edges with exactly one path between any two nodes; learn root, parent, child, leaf, depth and height.

**Module 1 · Tree basics** · ⏱ 8 min · Start here

## Why it matters
File systems, HTML documents, organisation charts, compilers' syntax trees and databases' B-trees are all trees. The vocabulary below is used in every tree lesson that follows.

## What is a tree?
A tree is a non-linear structure of **nodes** joined by **edges**, with one special **root** and no cycles. A tree with n nodes has exactly **n − 1 edges**.
```text
              A          ← root (depth 0)
            / | \
           B  C  D       ← depth 1
          / \     \
         E   F     G     ← depth 2 (E, F, G are leaves)
```

## Glossary
| Term | Meaning | In the picture |
|---|---|---|
| Root | Node with no parent | A |
| Edge | Link from parent to child | A–B |
| Parent / child | Directly connected, one level apart | B is parent of E |
| Siblings | Children of the same parent | E and F |
| Leaf | Node with no children | E, F, C, G |
| Internal node | Node with at least one child | A, B, D |
| Ancestor | Any node on the path up to the root | A is an ancestor of F |
| Descendant | Any node below | F is a descendant of A |
| Level | Set of nodes with the same depth | Level 1 = {B, C, D} |
| Depth of a node | Edges from the root to it | depth(F) = 2 |
| Height of a node | Edges on the longest path down to a leaf | height(B) = 1 |
| Height of the tree | Height of the root | 2 |
| Degree / size | Children of a node / nodes in a subtree | degree(A) = 3, size(B) = 3 |
| Skew tree | Every node has one child | a "linked list" tree |

## Representing a general tree in Java
```java
class TreeNode<T> {
    T data;
    java.util.List<TreeNode<T>> children = new java.util.ArrayList<>();
    TreeNode(T data) { this.data = data; }
    TreeNode<T> add(T child) {
        TreeNode<T> n = new TreeNode<>(child);
        children.add(n);
        return n;
    }
}

// height = longest path down to a leaf (in edges)
static <T> int height(TreeNode<T> n) {
    int h = -1;                                 // so a leaf gets 0
    for (TreeNode<T> c : n.children) h = Math.max(h, height(c));
    return h + 1;
}

// print with indentation (pre-order)
static <T> void print(TreeNode<T> n, int depth) {
    System.out.println("  ".repeat(depth) + n.data);
    for (TreeNode<T> c : n.children) print(c, depth + 1);
}
```

## Trees in the wild
| Use | Tree |
|---|---|
| Folders and files | General tree |
| HTML / XML DOM | General tree |
| `TreeMap`, `TreeSet` | Red-black tree (balanced BST) |
| `PriorityQueue` | Binary heap (complete binary tree) |
| Compilers | Abstract syntax trees |
| Databases, file systems | B-trees / B+ trees |
| Autocomplete | Tries |

## Common mistakes
- **Depth vs height confusion.** Depth is measured from the root down to the node; height from the node down to its deepest leaf.
- **Height conventions.** Some books count nodes, not edges (a single node has height 1). Always state your convention.

## Remember it
> **"Depth digs down from the root; height looks down from the node."**

## Mind map
```text
Tree
├── root, parent/child, siblings, leaves, internal nodes
├── n nodes → n-1 edges, no cycles
├── measures: depth (from root), height (to deepest leaf), level, size
├── shapes: skew (left/right), complete, full
└── uses: file systems, DOM, TreeMap, heaps, syntax trees, B-trees
```

## Practice
For the picture above: what is size(A), depth(G), height(D), and which nodes are on level 2?

**Solution**
```text
size(A) = 7, depth(G) = 2, height(D) = 1, level 2 = {E, F, G}
```

## Connects to
- Next: [Binary Trees](assets/binary_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
