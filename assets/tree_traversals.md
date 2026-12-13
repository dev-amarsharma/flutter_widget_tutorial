# Tree Traversals

> **In one line:** pre-order visits root-left-right, in-order left-root-right, post-order left-right-root, and level-order goes level by level with a queue.

**Module 1 · Tree basics** · ⏱ 14 min · After: Binary Trees

## Why it matters
Almost every tree algorithm is a traversal with a little extra work at each node. Pick the right order and the problem often solves itself.

```text
        1
       / \
      2   3
     / \   \
    4   5   6
```
| Traversal | Order | Result |
|---|---|---|
| Pre-order | Root, Left, Right | 1 2 4 5 3 6 |
| In-order | Left, Root, Right | 4 2 5 1 3 6 |
| Post-order | Left, Right, Root | 4 5 2 6 3 1 |
| Level-order | Level by level | 1 2 3 4 5 6 |

## Recursive versions
```java
class Node { int data; Node left, right; Node(int d) { data = d; } }

static void preorder(Node n, java.util.List<Integer> out) {
    if (n == null) return;
    out.add(n.data);              // root first
    preorder(n.left, out);
    preorder(n.right, out);
}
static void inorder(Node n, java.util.List<Integer> out) {
    if (n == null) return;
    inorder(n.left, out);
    out.add(n.data);              // root in the middle
    inorder(n.right, out);
}
static void postorder(Node n, java.util.List<Integer> out) {
    if (n == null) return;
    postorder(n.left, out);
    postorder(n.right, out);
    out.add(n.data);              // root last
}
```

## Level-order (BFS) with a queue
```java
static java.util.List<java.util.List<Integer>> levelOrder(Node root) {
    java.util.List<java.util.List<Integer>> levels = new java.util.ArrayList<>();
    if (root == null) return levels;
    java.util.Queue<Node> q = new java.util.ArrayDeque<>();
    q.offer(root);
    while (!q.isEmpty()) {
        int count = q.size();                       // nodes on this level
        java.util.List<Integer> level = new java.util.ArrayList<>();
        for (int i = 0; i < count; i++) {
            Node n = q.poll();
            level.add(n.data);
            if (n.left != null) q.offer(n.left);
            if (n.right != null) q.offer(n.right);
        }
        levels.add(level);
    }
    return levels;
}
```

## Iterative post-order (two stacks)
```java
static java.util.List<Integer> postorderIter(Node root) {
    java.util.LinkedList<Integer> out = new java.util.LinkedList<>();
    if (root == null) return out;
    java.util.Deque<Node> st = new java.util.ArrayDeque<>();
    st.push(root);
    while (!st.isEmpty()) {
        Node n = st.pop();
        out.addFirst(n.data);                       // reverse of root-right-left
        if (n.left != null) st.push(n.left);
        if (n.right != null) st.push(n.right);
    }
    return out;
}
```

## Which traversal for which job?
| Job | Traversal |
|---|---|
| Copy / serialise a tree | Pre-order |
| Sorted output of a BST | In-order |
| Delete a tree, compute heights, evaluate an expression tree | Post-order |
| Shortest path in levels, print by level, min depth | Level-order |

## Rebuilding a tree
In-order + pre-order (or in-order + post-order) uniquely determines a binary tree with distinct values. Pre-order + post-order alone does not (unless the tree is full).
```java
static int preIdx;
static Node build(int[] pre, int[] in) {
    java.util.Map<Integer, Integer> pos = new java.util.HashMap<>();
    for (int i = 0; i < in.length; i++) pos.put(in[i], i);
    preIdx = 0;
    return build(pre, pos, 0, in.length - 1);
}
static Node build(int[] pre, java.util.Map<Integer, Integer> pos, int lo, int hi) {
    if (lo > hi) return null;
    Node root = new Node(pre[preIdx++]);            // next pre-order value is the root
    int mid = pos.get(root.data);                   // split in-order around it
    root.left = build(pre, pos, lo, mid - 1);
    root.right = build(pre, pos, mid + 1, hi);
    return root;
}
```

## Complexity
All traversals: **O(n) time**. Space: O(h) for recursion/stack (O(log n) balanced, O(n) skewed); level-order uses O(w) for the widest level.

## Common mistakes
- **Pushing left before right in iterative pre-order** → right subtree is visited first.
- **Calling `q.size()` inside the for-loop condition** while adding children; capture it first.

## Remember it
> **"Pre = root first, In = root in the middle, Post = root last."**

## Mind map
```text
Traversals (all O(n))
├── DFS
│   ├── pre-order  (N L R) → copy, serialise
│   ├── in-order   (L N R) → BST sorted
│   └── post-order (L R N) → delete, heights, evaluate
├── BFS level-order (queue) → levels, min depth
├── iterative: explicit stack(s)
└── rebuild: in-order + pre/post-order
```

## Practice
Pre-order is `A B D E C F`, in-order is `D B E A F C`. What is the post-order?

**Solution**
```text
Root A; left subtree in-order D B E (root B), right subtree F C (root C, F on its left).
Post-order: D E B F C A
```

## Connects to
- Before: [Binary Trees](assets/binary_trees.md)
- Next: [Binary Tree Problems](assets/binary_tree_problems.md)
- Bridge to [Recursion Basics](assets/recursion_basics.md): Traversals are recursive by nature
- Bridge to [Breadth-First Search](assets/bfs.md): Level order = BFS on a tree

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
