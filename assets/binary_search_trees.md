# Binary Search Trees

> **In one line:** in a binary search tree every key in a node's left subtree is smaller and every key in its right subtree is larger, so search, insert and delete take O(h).

**Module 3 · Search trees** · ⏱ 14 min · After: Threaded & Expression Trees

## Why it matters
A BST keeps data sorted while supporting fast insert and delete, something neither arrays (slow insert) nor hash tables (no order) do alone. `TreeMap` and `TreeSet` are balanced BSTs.

## The BST property
```text
          8
        /   \
       3     10
      / \      \
     1   6      14
        / \     /
       4   7   13
```
For every node: **left subtree < node < right subtree**. In-order traversal therefore yields sorted keys: 1 3 4 6 7 8 10 13 14.

## Search
```java
class Node { int key; Node left, right; Node(int k) { key = k; } }

static Node search(Node n, int key) {
    while (n != null && n.key != key) {
        n = key < n.key ? n.left : n.right;   // discard half the tree
    }
    return n;
}
```

## Min and max
```java
static Node min(Node n) { while (n.left != null) n = n.left; return n; }
static Node max(Node n) { while (n.right != null) n = n.right; return n; }
```

## Insert
```java
static Node insert(Node n, int key) {
    if (n == null) return new Node(key);
    if (key < n.key) n.left = insert(n.left, key);
    else if (key > n.key) n.right = insert(n.right, key);
    return n;                                 // duplicates ignored
}
```

## Delete: three cases
1. **Leaf**: remove it.
2. **One child**: replace the node by its child.
3. **Two children**: copy the in-order successor (min of right subtree) into the node, then delete the successor.
```java
static Node delete(Node n, int key) {
    if (n == null) return null;
    if (key < n.key) n.left = delete(n.left, key);
    else if (key > n.key) n.right = delete(n.right, key);
    else {
        if (n.left == null) return n.right;   // cases 1 and 2
        if (n.right == null) return n.left;
        Node succ = min(n.right);             // case 3
        n.key = succ.key;
        n.right = delete(n.right, succ.key);
    }
    return n;
}
```

## Complexity depends on height
| Operation | Balanced (h = log n) | Skewed (h = n) |
|---|---|---|
| Search / insert / delete | O(log n) | O(n) |
| Min / max | O(log n) | O(n) |
| In-order traversal | O(n) | O(n) |

Inserting sorted data (1, 2, 3, 4, ...) builds a skewed "linked list" tree. **Balanced** BSTs (AVL, red-black) fix this.

## Java's ordered collections
```java
java.util.TreeMap<String, Integer> ages = new java.util.TreeMap<>();
ages.put("Ravi", 30); ages.put("Asha", 25); ages.put("Meera", 28);
System.out.println(ages.firstKey());          // Asha (smallest)
System.out.println(ages.floorKey("N"));       // Meera (largest ≤ "N")
System.out.println(ages.headMap("Ravi"));     // {Asha=25, Meera=28}
```
`TreeMap` is a red-black tree: guaranteed O(log n) for `get`, `put`, `remove`, `floorKey`, `ceilingKey`.

## Common mistakes
- **Checking only the immediate children** to validate a BST. Every key in the left *subtree* must be smaller, not just the left child. See the next lesson.
- **Forgetting to reassign `n.left = insert(...)`** so the new node is never linked.

## Remember it
> **"Smaller left, bigger right, in-order is sorted."**

## Mind map
```text
Binary search tree
├── property: left < node < right (whole subtrees)
├── in-order → sorted keys
├── search / min / max: follow one path
├── insert: walk down, attach as leaf
├── delete: leaf · one child · two children (successor)
├── cost O(h): log n balanced, n skewed
└── Java: TreeMap / TreeSet (red-black)
```

## Practice
Insert 50, 30, 70, 20, 40, 60, 80 into an empty BST, then delete 50. What is the new root?

**Solution**
```text
The successor of 50 is 60 (min of the right subtree). New root: 60.
```

## Connects to
- Before: [Threaded & Expression Trees](assets/threaded_expression_trees.md)
- Next: [BST Problems](assets/bst_problems.md)
- Bridge to [Symbol Tables](assets/symbol_tables.md): A BST is an ordered symbol table

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
