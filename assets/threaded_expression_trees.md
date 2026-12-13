# Threaded & Expression Trees

> **In one line:** threaded binary trees reuse null links to point to in-order neighbours for stack-free traversal; expression trees store operators in internal nodes and operands in leaves.

**Module 2 · More trees** · ⏱ 12 min · After: Generic (N-ary) Trees

## Why it matters
A binary tree with n nodes wastes n + 1 null links. Threaded trees put them to work. Expression trees are how compilers and calculators represent formulas.

## Threaded binary trees
Replace null `right` links with a **thread** to the in-order successor (and optionally null `left` links with the predecessor). A flag says whether a link is a real child or a thread.
```java
class TNode {
    int data;
    TNode left, right;
    boolean rightThread;      // true: right points to in-order successor
    TNode(int d) { data = d; }
}

// In-order traversal with no stack and no recursion
static void inorderThreaded(TNode root) {
    TNode cur = root;
    while (cur != null && cur.left != null) cur = cur.left;   // leftmost
    while (cur != null) {
        System.out.print(cur.data + " ");
        if (cur.rightThread) {
            cur = cur.right;                                 // follow thread
        } else {
            cur = cur.right;                                 // go right, then leftmost
            while (cur != null && cur.left != null) cur = cur.left;
        }
    }
}
```
| Type | Threads |
|---|---|
| Right-threaded | null right → in-order successor |
| Left-threaded | null left → in-order predecessor |
| Fully threaded | both |

## Morris traversal: threads on the fly
Morris traversal creates temporary threads and removes them, giving **O(n) time and O(1) space** on an ordinary tree.
```java
class Node { int data; Node left, right; Node(int d) { data = d; } }

static void morrisInorder(Node root) {
    Node cur = root;
    while (cur != null) {
        if (cur.left == null) {
            System.out.print(cur.data + " ");
            cur = cur.right;
        } else {
            Node pred = cur.left;
            while (pred.right != null && pred.right != cur) pred = pred.right;
            if (pred.right == null) {        // create thread, go left
                pred.right = cur;
                cur = cur.left;
            } else {                         // thread exists: remove, visit, go right
                pred.right = null;
                System.out.print(cur.data + " ");
                cur = cur.right;
            }
        }
    }
}
```

## Expression trees
Leaves hold operands; internal nodes hold operators.
```text
Expression: (A + B) * (C - D)
        *
      /   \
     +     -
    / \   / \
   A   B C   D
```
| Traversal | Gives |
|---|---|
| In-order | Infix: A + B * C − D (add parentheses per subtree) |
| Pre-order | Prefix: * + A B − C D |
| Post-order | Postfix: A B + C D − * |

### Build from postfix with a stack
```java
class ENode {
    String val; ENode left, right;
    ENode(String v) { val = v; }
}

static ENode fromPostfix(String[] tokens) {
    java.util.Deque<ENode> st = new java.util.ArrayDeque<>();
    for (String t : tokens) {
        ENode n = new ENode(t);
        if ("+-*/".contains(t) && t.length() == 1) {
            n.right = st.pop();               // right operand popped first
            n.left = st.pop();
        }
        st.push(n);
    }
    return st.pop();
}

static double eval(ENode n) {
    if (n.left == null) return Double.parseDouble(n.val);
    double a = eval(n.left), b = eval(n.right);     // post-order
    return switch (n.val) {
        case "+" -> a + b; case "-" -> a - b; case "*" -> a * b; default -> a / b;
    };
}
// eval(fromPostfix("3 4 + 2 5 - *".split(" "))) → -21.0
```

## XOR trees (brief)
Like XOR linked lists, a node can store `parent XOR child` to navigate both ways with less memory. Not possible with Java references; it is a C/C++ trick.

## Common mistakes
- **Not restoring Morris threads** leaves the tree modified (or creates infinite loops).
- **Popping operands in the wrong order** when building from postfix.

## Remember it
> **"Null links become threads; operators sit above their operands."**

## Mind map
```text
Threaded & expression trees
├── threaded: null right → successor (flag needed)
│   └── in-order without stack or recursion
├── Morris: temporary threads → O(1) space
├── expression tree: operators inside, operands at leaves
│   ├── post-order = postfix, pre-order = prefix
│   └── build from postfix with a stack, evaluate post-order
└── XOR trees: C/C++ memory trick
```

## Practice
Draw the expression tree for `A * B + C` and give its prefix form.

**Solution**
```text
      +
     / \
    *   C
   / \
  A   B
Prefix: + * A B C
```

## Connects to
- Before: [Generic (N-ary) Trees](assets/generic_trees.md)
- Next: [Binary Search Trees](assets/binary_search_trees.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 6, Trees.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
