# BST Problems

> **In one line:** BST problems exploit ordering: validate with min/max bounds, find k-th smallest with in-order, LCA by comparing keys, and floor/ceiling or range queries by pruning.

**Module 3 · Search trees** · ⏱ 14 min · After: Binary Search Trees

## Why it matters
The BST property turns many O(n) tree problems into O(h) ones. Interviewers love checking whether you use the ordering.

```java
class Node { int key; Node left, right; Node(int k) { key = k; } }
```

## 1. Validate a BST (bounds)
```java
static boolean isBST(Node n, long lo, long hi) {
    if (n == null) return true;
    if (n.key <= lo || n.key >= hi) return false;
    return isBST(n.left, lo, n.key) && isBST(n.right, n.key, hi);
}
// isBST(root, Long.MIN_VALUE, Long.MAX_VALUE)
```
Checking only `left.key < n.key < right.key` is **wrong**: a large key deep in the left subtree would slip through. Alternative: in-order traversal must be strictly increasing.

## 2. k-th smallest (in-order with a counter)
```java
static int count, answer;
static void kthSmallest(Node n, int k) {
    if (n == null || count >= k) return;
    kthSmallest(n.left, k);
    if (++count == k) { answer = n.key; return; }
    kthSmallest(n.right, k);
}
```
O(h + k). If each node stores its subtree size, it becomes O(h).

## 3. LCA in a BST: no recursion on both sides needed
```java
static Node lca(Node n, int a, int b) {
    while (n != null) {
        if (a < n.key && b < n.key) n = n.left;
        else if (a > n.key && b > n.key) n = n.right;
        else return n;                         // split point
    }
    return null;
}
```

## 4. Floor and ceiling
```java
static Integer floor(Node n, int x) {          // largest key ≤ x
    Integer best = null;
    while (n != null) {
        if (n.key == x) return x;
        if (n.key < x) { best = n.key; n = n.right; }
        else n = n.left;
    }
    return best;
}
static Integer ceiling(Node n, int x) {        // smallest key ≥ x
    Integer best = null;
    while (n != null) {
        if (n.key == x) return x;
        if (n.key > x) { best = n.key; n = n.left; }
        else n = n.right;
    }
    return best;
}
```

## 5. Range query: print keys in [lo, hi]
```java
static void range(Node n, int lo, int hi, java.util.List<Integer> out) {
    if (n == null) return;
    if (lo < n.key) range(n.left, lo, hi, out);        // prune left if impossible
    if (lo <= n.key && n.key <= hi) out.add(n.key);
    if (n.key < hi) range(n.right, lo, hi, out);       // prune right if impossible
}
```
O(h + number of results).

## 6. Sorted array → balanced BST
```java
static Node fromSorted(int[] a, int lo, int hi) {
    if (lo > hi) return null;
    int mid = (lo + hi) >>> 1;
    Node n = new Node(a[mid]);
    n.left = fromSorted(a, lo, mid - 1);
    n.right = fromSorted(a, mid + 1, hi);
    return n;
}
```
O(n), height ⌈log₂(n+1)⌉ − 1.

## 7. Two-sum in a BST
Do an in-order traversal into a list, then use two pointers: O(n) time, O(n) space.
```java
static boolean twoSum(Node root, int target) {
    java.util.List<Integer> keys = new java.util.ArrayList<>();
    inorder(root, keys);
    int i = 0, j = keys.size() - 1;
    while (i < j) {
        int s = keys.get(i) + keys.get(j);
        if (s == target) return true;
        if (s < target) i++; else j--;
    }
    return false;
}
static void inorder(Node n, java.util.List<Integer> out) {
    if (n == null) return;
    inorder(n.left, out); out.add(n.key); inorder(n.right, out);
}
```

## 8. In-order successor
- If the node has a right subtree: the leftmost node there.
- Otherwise: the lowest ancestor for which the node is in the left subtree (walk from the root, remember the last time you went left).

## Common mistakes
- **Using `int` bounds in `isBST`** fails for keys equal to `Integer.MIN_VALUE`/`MAX_VALUE`; use `long` or nullable bounds.
- **Visiting the whole tree** for range queries; prune with the ordering.

## Remember it
> **"Bounds to validate, in-order to rank, compare keys to navigate."**

## Mind map
```text
BST problems
├── validate: (lo, hi) bounds or increasing in-order
├── k-th smallest: in-order counter (or subtree sizes)
├── LCA: first node between a and b
├── floor / ceiling: walk and remember best
├── range [lo, hi]: prune by ordering
├── sorted array → balanced BST: middle as root
└── two-sum: in-order + two pointers
```

## Practice
Find the k-th **largest** element.

**Solution**
```java
// Reverse in-order: right, node, left.
static int cnt, res;
static void kthLargest(Node n, int k) {
    if (n == null || cnt >= k) return;
    kthLargest(n.right, k);
    if (++cnt == k) { res = n.key; return; }
    kthLargest(n.left, k);
}
```

## Connects to
- Before: [Binary Search Trees](assets/binary_search_trees.md)
- Next: [AVL Trees](assets/avl_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
