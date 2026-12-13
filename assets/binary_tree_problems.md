# Binary Tree Problems

> **In one line:** most binary-tree problems are a post-order recursion that combines answers from the left and right subtrees: height, diameter, balance, LCA, paths and mirrors.

**Module 1 · Tree basics** · ⏱ 16 min · After: Tree Traversals

## Why it matters
Tree questions are interview staples. Once you see that each one is "ask both children, combine, return", they become routine.

```java
class Node { int data; Node left, right; Node(int d) { data = d; } }
```

## 1. Identical and mirror trees
```java
static boolean same(Node a, Node b) {
    if (a == null || b == null) return a == b;
    return a.data == b.data && same(a.left, b.left) && same(a.right, b.right);
}
static Node mirror(Node n) {
    if (n == null) return null;
    Node t = n.left; n.left = mirror(n.right); n.right = mirror(t);
    return n;
}
static boolean isSymmetric(Node a, Node b) {
    if (a == null || b == null) return a == b;
    return a.data == b.data && isSymmetric(a.left, b.right) && isSymmetric(a.right, b.left);
}
```

## 2. Diameter (longest path between any two nodes)
```java
static int diameter;
static int depth(Node n) {                    // returns height in nodes
    if (n == null) return 0;
    int l = depth(n.left), r = depth(n.right);
    diameter = Math.max(diameter, l + r);     // path through n (in edges)
    return 1 + Math.max(l, r);
}
```
O(n): one pass computes heights and updates the best path.

## 3. Is the tree height-balanced?
```java
static int checkBalanced(Node n) {            // -1 means "not balanced"
    if (n == null) return 0;
    int l = checkBalanced(n.left);  if (l < 0) return -1;
    int r = checkBalanced(n.right); if (r < 0) return -1;
    if (Math.abs(l - r) > 1) return -1;
    return 1 + Math.max(l, r);
}
```

## 4. Lowest common ancestor (LCA)
```java
static Node lca(Node root, int a, int b) {
    if (root == null || root.data == a || root.data == b) return root;
    Node l = lca(root.left, a, b), r = lca(root.right, a, b);
    if (l != null && r != null) return root;   // a and b on different sides
    return l != null ? l : r;
}
```

## 5. Root-to-leaf path with a given sum
```java
static boolean hasPathSum(Node n, int target) {
    if (n == null) return false;
    if (n.left == null && n.right == null) return target == n.data;
    return hasPathSum(n.left, target - n.data) || hasPathSum(n.right, target - n.data);
}
```

## 6. Maximum path sum (any node to any node)
```java
static int best = Integer.MIN_VALUE;
static int gain(Node n) {
    if (n == null) return 0;
    int l = Math.max(0, gain(n.left)), r = Math.max(0, gain(n.right)); // drop negative branches
    best = Math.max(best, n.data + l + r);
    return n.data + Math.max(l, r);
}
```

## 7. Minimum depth and maximum width
```java
static int minDepth(Node root) {               // BFS stops at the first leaf
    if (root == null) return 0;
    java.util.Queue<Node> q = new java.util.ArrayDeque<>(java.util.List.of(root));
    for (int depth = 1; ; depth++) {
        for (int i = q.size(); i > 0; i--) {
            Node n = q.poll();
            if (n.left == null && n.right == null) return depth;
            if (n.left != null) q.offer(n.left);
            if (n.right != null) q.offer(n.right);
        }
    }
}
```

## 8. Vertical sum, views and zig-zag
- **Left view:** first node of each level in BFS.
- **Zig-zag order:** level-order, reverse every other level.
- **Vertical sum:** DFS with a column index (left = col − 1, right = col + 1) into a `TreeMap<Integer, Integer>`.
```java
static void verticalSum(Node n, int col, java.util.TreeMap<Integer, Integer> sums) {
    if (n == null) return;
    sums.merge(col, n.data, Integer::sum);
    verticalSum(n.left, col - 1, sums);
    verticalSum(n.right, col + 1, sums);
}
```

## Pattern table
| Problem | Returns from children | Combine |
|---|---|---|
| Height | heights | 1 + max |
| Diameter | heights | update global l + r |
| Balanced | heights or −1 | check \|l − r\| ≤ 1 |
| LCA | found node or null | both non-null → root |
| Max path sum | best downward gain | update global n + l + r |

## Common mistakes
- **O(n²) balanced check** by calling `height()` at every node; return heights upward instead.
- **Treating a node with one child as a leaf** in path-sum and min-depth problems.

## Remember it
> **"Ask left, ask right, combine at the root."**

## Mind map
```text
Binary tree problems (post-order combine)
├── compare: same, mirror, symmetric
├── measure: height, diameter, balanced, min depth, width
├── paths: path sum, max path sum
├── ancestors: LCA
└── views: left/right view, zig-zag, vertical sum (column index)
```

## Practice
Print all root-to-leaf paths.

**Solution**
```java
static void paths(Node n, java.util.Deque<Integer> path) {
    if (n == null) return;
    path.addLast(n.data);
    if (n.left == null && n.right == null) System.out.println(path);
    paths(n.left, path);
    paths(n.right, path);
    path.removeLast();                       // backtrack
}
```

## Connects to
- Before: [Tree Traversals](assets/tree_traversals.md)
- Next: [Generic (N-ary) Trees](assets/generic_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
