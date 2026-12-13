# AVL Trees

> **In one line:** an AVL tree is a BST where every node's subtree heights differ by at most one; after each insert or delete, rotations restore balance so all operations stay O(log n).

**Module 3 · Search trees** · ⏱ 15 min · After: BST Problems

## Why it matters
A plain BST can degrade to O(n). AVL trees (Adelson-Velskii and Landis, 1962) were the first self-balancing BSTs and are still the clearest way to learn rotations.

## Balance factor
```text
balance(n) = height(n.left) − height(n.right)   ∈ {−1, 0, +1}
```
An AVL tree with n nodes has height < 1.44 log₂(n + 2), so search is **O(log n) guaranteed**. The minimum number of nodes in an AVL tree of height h follows `N(h) = N(h−1) + N(h−2) + 1`, Fibonacci-like growth.

## Rotations
```text
Right rotation at y (fixes Left-Left):
        y                x
       / \              / \
      x   C    →       A   y
     / \                  / \
    A   B                B   C
```
```java
class Node {
    int key, height = 1;        // height in nodes (leaf = 1)
    Node left, right;
    Node(int k) { key = k; }
}

static int h(Node n) { return n == null ? 0 : n.height; }
static void update(Node n) { n.height = 1 + Math.max(h(n.left), h(n.right)); }
static int balance(Node n) { return n == null ? 0 : h(n.left) - h(n.right); }

static Node rotateRight(Node y) {
    Node x = y.left;
    y.left = x.right;
    x.right = y;
    update(y); update(x);       // y first: it is now x's child
    return x;
}
static Node rotateLeft(Node x) {
    Node y = x.right;
    x.right = y.left;
    y.left = x;
    update(x); update(y);
    return y;
}
```

## The four cases
| Case | Imbalance | Fix |
|---|---|---|
| Left-Left (LL) | balance > 1, new key in left.left | rotateRight(node) |
| Right-Right (RR) | balance < −1, new key in right.right | rotateLeft(node) |
| Left-Right (LR) | balance > 1, new key in left.right | rotateLeft(node.left), then rotateRight(node) |
| Right-Left (RL) | balance < −1, new key in right.left | rotateRight(node.right), then rotateLeft(node) |

## Insert
```java
static Node insert(Node n, int key) {
    if (n == null) return new Node(key);
    if (key < n.key) n.left = insert(n.left, key);
    else if (key > n.key) n.right = insert(n.right, key);
    else return n;

    update(n);
    int b = balance(n);
    if (b > 1 && key < n.left.key) return rotateRight(n);                 // LL
    if (b < -1 && key > n.right.key) return rotateLeft(n);                // RR
    if (b > 1) { n.left = rotateLeft(n.left); return rotateRight(n); }    // LR
    if (b < -1) { n.right = rotateRight(n.right); return rotateLeft(n); } // RL
    return n;
}
```
Insert 10, 20, 30: plain BST → a chain; AVL → rotateLeft at 10 gives root 20 with children 10 and 30.

## Delete
Delete as in a BST, then walk back up and rebalance using the **child's balance** (not the key) to pick the case. Deletion may need rotations at several ancestors, still O(log n).

## Complexity
| Operation | AVL |
|---|---|
| Search | O(log n) |
| Insert | O(log n), at most one (single or double) rotation |
| Delete | O(log n), up to O(log n) rotations |
| Space | O(n) plus a height (or balance) field per node |

## AVL vs red-black
| | AVL | Red-black |
|---|---|---|
| Balance | Stricter (height ≤ 1.44 log n) | Looser (height ≤ 2 log n) |
| Lookups | Slightly faster | Slightly slower |
| Insert/delete | More rotations | Fewer rotations |
| Used in | Read-heavy indexes | `TreeMap`, Linux scheduler |

## Common mistakes
- **Updating heights in the wrong order** after a rotation (update the lower node first).
- **Forgetting the double-rotation cases** (LR, RL): a single rotation does not fix them.

## Remember it
> **"Straight line → one rotation; zig-zag → two."**

## Mind map
```text
AVL tree
├── |height(left) − height(right)| ≤ 1 everywhere
├── height < 1.44 log n → O(log n) guaranteed
├── rotations: right, left
├── cases: LL, RR (single) · LR, RL (double)
├── insert: ≤ 1 rebalancing step; delete: up to log n
└── vs red-black: stricter balance, more rotations
```

## Practice
Insert 30, 20, 25 into an empty AVL tree. Which case occurs and what is the final root?

**Solution**
```text
25 goes to the right of 20 under 30 → Left-Right case.
rotateLeft(20), then rotateRight(30) → root 25 with children 20 and 30.
```

## Connects to
- Before: [BST Problems](assets/bst_problems.md)
- Next: [Red-Black, Splay & Augmented Trees](assets/other_balanced_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
