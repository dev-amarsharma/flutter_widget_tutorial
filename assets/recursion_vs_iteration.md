# Recursion vs Iteration

> **In one line:** anything recursive can be written with a loop (and an explicit stack if needed); recursion is clearer for self-similar problems, iteration is leaner on memory.

**Module 1 · Recursion** · ⏱ 8 min · After: Recursion Basics

## Why it matters
Interviewers often ask "can you do it without recursion?". Knowing when each style wins, and how to convert between them, is a core skill.

## Side by side
```java
// Recursive
static long factRec(int n) {
    return n <= 1 ? 1 : n * factRec(n - 1);
}

// Iterative
static long factIter(int n) {
    long result = 1;
    for (int i = 2; i <= n; i++) result *= i;
    return result;
}
```

| | Recursion | Iteration |
|---|---|---|
| Ends when | Base case reached | Loop condition false |
| Memory | Stack frame per call: O(depth) | Usually O(1) |
| Overhead | Call setup and return | None |
| Failure mode | StackOverflowError | Infinite loop |
| Best for | Trees, graphs, divide and conquer, backtracking | Linear scans, simple counting |

## Notes on recursion
- Recursive algorithms have two cases: recursive and base.
- Every recursive call must move towards the base case.
- Recursion uses the **system stack**; iteration needs no extra stack.
- Some problems are naturally recursive (Towers of Hanoi, tree traversals); forcing a loop can make them messy.
- Any recursive solution **can** be written iteratively using an explicit stack.

## Converting recursion to iteration with a stack
In-order tree traversal is a good example. Java's `ArrayDeque` is the recommended stack.
```java
class Node {
    int val; Node left, right;
    Node(int v) { val = v; }
}

// Recursive
static void inorder(Node n, java.util.List<Integer> out) {
    if (n == null) return;
    inorder(n.left, out);
    out.add(n.val);
    inorder(n.right, out);
}

// Iterative: simulate the call stack yourself
static java.util.List<Integer> inorderIter(Node root) {
    java.util.List<Integer> out = new java.util.ArrayList<>();
    java.util.Deque<Node> stack = new java.util.ArrayDeque<>();
    Node cur = root;
    while (cur != null || !stack.isEmpty()) {
        while (cur != null) {        // go left as far as possible
            stack.push(cur);
            cur = cur.left;
        }
        cur = stack.pop();           // visit
        out.add(cur.val);
        cur = cur.right;             // then the right subtree
    }
    return out;
}
```

## Tail recursion
A call is a **tail call** when it is the very last thing a method does:
```java
static long factTail(int n, long acc) {
    if (n <= 1) return acc;
    return factTail(n - 1, acc * n);   // nothing left to do after the call
}
```
Some languages turn tail calls into loops automatically. **Java does not**, so `factTail(100_000, 1)` still overflows the stack. Convert to a loop yourself.

## Choosing
- Data is a tree or graph, or the problem splits into similar subproblems → **recursion** first, then optimise.
- Input can be huge and depth is O(n) → prefer **iteration** to avoid `StackOverflowError`.
- Need to pause and resume (e.g. an iterator over a tree) → **explicit stack**.

## Common mistakes
- **Assuming Java optimises tail calls.** It doesn't.
- **Recursing over a 10⁶-element linked list.** Fine in theory, crashes in practice.
- **Converting to a loop but forgetting the state each frame held.** Push everything the recursive call needed.

## Remember it
> **"Recursion borrows the system's stack; iteration brings its own (or none)."**

## Mind map
```text
Recursion vs iteration
├── recursion: elegant, O(depth) memory, StackOverflowError risk
├── iteration: O(1) memory, faster, can be messy for trees
├── convert: explicit Deque as the stack
└── tail calls: NOT optimised by the JVM
```

## Practice
1. Convert recursive `sum(a, i)` to a loop.
2. Write an iterative pre-order traversal with `ArrayDeque`.

**Solution**
```java
static int sum(int[] a) {
    int s = 0;
    for (int x : a) s += x;
    return s;
}

static java.util.List<Integer> preorder(Node root) {
    java.util.List<Integer> out = new java.util.ArrayList<>();
    if (root == null) return out;
    java.util.Deque<Node> stack = new java.util.ArrayDeque<>();
    stack.push(root);
    while (!stack.isEmpty()) {
        Node n = stack.pop();
        out.add(n.val);
        if (n.right != null) stack.push(n.right);   // right first so left is popped first
        if (n.left != null) stack.push(n.left);
    }
    return out;
}
```

## Connects to
- Before: [Recursion Basics](assets/recursion_basics.md)
- Next: [Classic Recursion Problems](assets/recursion_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 2, Recursion and Backtracking.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
