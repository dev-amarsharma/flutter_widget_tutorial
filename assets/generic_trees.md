# Generic (N-ary) Trees

> **In one line:** a generic (N-ary) tree lets a node have any number of children; store them in a list, or use first-child/next-sibling links to turn it into a binary tree.

**Module 2 · More trees** · ⏱ 10 min · After: Binary Tree Problems

## Why it matters
Real hierarchies rarely stop at two children: folders contain many files, a manager has many reports, a game position has many moves. You need a representation that handles any number of children.

## Option 1: list of children
```java
class GNode {
    int data;
    java.util.List<GNode> children = new java.util.ArrayList<>();
    GNode(int d) { data = d; }
}
```
Simple and flexible; each node carries a list object.

## Option 2: first-child / next-sibling
Each node has just two references:
```java
class FCNSNode {
    int data;
    FCNSNode firstChild;   // leftmost child
    FCNSNode nextSibling;  // next child of the same parent
    FCNSNode(int d) { data = d; }
}
```
```text
Generic:            First-child / next-sibling:
     A                 A
   / | \               |
  B  C  D              B → C → D
 / \                   |
E   F                  E → F
```
Rotate the picture 45° and it is a **binary tree** (left = first child, right = next sibling). Every generic tree can be stored this way.

## Operations
```java
// Sum of all nodes (list representation)
static int sum(GNode n) {
    int s = n.data;
    for (GNode c : n.children) s += sum(c);
    return s;
}

// Height (edges)
static int height(GNode n) {
    int h = -1;
    for (GNode c : n.children) h = Math.max(h, height(c));
    return h + 1;
}

// Count children with first-child / next-sibling
static int childCount(FCNSNode n) {
    int count = 0;
    for (FCNSNode c = n.firstChild; c != null; c = c.nextSibling) count++;
    return count;
}

// Sum with first-child / next-sibling: exactly like a binary tree
static int sum(FCNSNode n) {
    if (n == null) return 0;
    return n.data + sum(n.firstChild) + sum(n.nextSibling);
}
```

## Level-order on an N-ary tree
```java
static void levelOrder(GNode root) {
    java.util.Queue<GNode> q = new java.util.ArrayDeque<>();
    q.offer(root);
    while (!q.isEmpty()) {
        for (int i = q.size(); i > 0; i--) {
            GNode n = q.poll();
            System.out.print(n.data + " ");
            q.addAll(n.children);
        }
        System.out.println();
    }
}
```

## Parent-array representation
Given `parent[i]` (−1 for the root), the depth of the tree is the longest chain to the root:
```java
static int maxDepth(int[] parent) {
    int best = 0;
    for (int i = 0; i < parent.length; i++) {
        int d = 0;
        for (int j = i; parent[j] != -1; j = parent[j]) d++;
        best = Math.max(best, d);
    }
    return best;          // O(n²) worst case; memoise depths for O(n)
}
```

## Facts
- A full k-ary tree with n internal nodes has `k·n + 1` nodes in total.
- Siblings can be compared in O(1) with first-child/next-sibling, but finding the parent needs an extra pointer.

## Common mistakes
- **Using a fixed-size child array** (`children = new GNode[10]`) wastes memory and caps the degree.
- **Forgetting siblings** when converting algorithms to the first-child/next-sibling form.

## Remember it
> **"Many children? Point to the first, let siblings point onward."**

## Mind map
```text
Generic (N-ary) tree
├── list of children (simple)
├── first-child / next-sibling (binary-tree shape)
├── parent array (compact, upward only)
├── ops: sum, height, child count, level-order
└── full k-ary: n internal → k·n + 1 nodes
```

## Practice
Are two generic trees (first-child / next-sibling form) structurally the same?

**Solution**
```java
static boolean sameShape(FCNSNode a, FCNSNode b) {
    if (a == null || b == null) return a == b;
    return sameShape(a.firstChild, b.firstChild) && sameShape(a.nextSibling, b.nextSibling);
}
```

## Connects to
- Before: [Binary Tree Problems](assets/binary_tree_problems.md)
- Next: [Threaded & Expression Trees](assets/threaded_expression_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
