# Skip, Unrolled & XOR Lists

> **In one line:** skip lists add express lanes for O(log n) search, unrolled lists store small arrays in each node, and XOR lists squeeze prev and next into one field.

**Module 2 · Linked lists** · ⏱ 10 min · After: Circular Linked List

## Why it matters
Plain linked lists have O(n) search and poor cache use. These variants fix those weaknesses, and skip lists power real systems such as Redis sorted sets and Java's `ConcurrentSkipListMap`.

## 1. Skip lists
A sorted linked list with extra **levels** of "express" pointers. Each node is promoted to the next level with probability ½.
```text
L3: head ──────────────────────────→ 50 ─────────→ null
L2: head ──────────→ 20 ───────────→ 50 ─────────→ null
L1: head ──→ 10 ──→ 20 ──→ 30 ──→ 40 → 50 ──→ 60 → null
```
Search: start at the top level, move right while the next key is smaller, otherwise drop down.
```java
class SkipList {
    static final int MAX = 16;
    static class Node {
        int key; Node[] next;
        Node(int key, int level) { this.key = key; next = new Node[level]; }
    }
    private final Node head = new Node(Integer.MIN_VALUE, MAX);
    private final java.util.Random rnd = new java.util.Random();
    private int level = 1;

    boolean contains(int key) {
        Node x = head;
        for (int i = level - 1; i >= 0; i--)
            while (x.next[i] != null && x.next[i].key < key) x = x.next[i];
        x = x.next[0];
        return x != null && x.key == key;
    }

    void insert(int key) {
        Node[] update = new Node[MAX];
        Node x = head;
        for (int i = level - 1; i >= 0; i--) {
            while (x.next[i] != null && x.next[i].key < key) x = x.next[i];
            update[i] = x;                       // last node before key on level i
        }
        int lvl = 1;
        while (lvl < MAX && rnd.nextBoolean()) lvl++;   // coin flips
        if (lvl > level) {
            for (int i = level; i < lvl; i++) update[i] = head;
            level = lvl;
        }
        Node n = new Node(key, lvl);
        for (int i = 0; i < lvl; i++) {
            n.next[i] = update[i].next[i];
            update[i].next[i] = n;
        }
    }
}
```
| | Expected | Worst |
|---|---|---|
| Search / insert / delete | O(log n) | O(n) (very unlikely) |
| Space | O(n) (about 2n pointers) | |

Java ships one: `java.util.concurrent.ConcurrentSkipListMap` / `ConcurrentSkipListSet`, sorted and thread-safe.

## 2. Unrolled linked lists
Each node stores a small **array** of up to B elements. With B ≈ √n, you skip whole blocks during search.
```java
class UnrolledNode {
    int[] items = new int[64];   // block
    int count;                   // used slots
    UnrolledNode next;
}
```
- Fewer nodes → less pointer overhead and **better cache locality**.
- Access the k-th element in O(n/B + B); with B = √n that is **O(√n)**.
- Insert shifts within one block (O(B)) and splits a full block in two.

## 3. Memory-efficient doubly linked list (XOR list)
Store `ptrdiff = prev XOR next` in one field. Walking forward: `next = prev XOR node.ptrdiff`.
```text
A.ptrdiff = null ⊕ B
B.ptrdiff = A ⊕ C
C.ptrdiff = B ⊕ null
```
This saves one pointer per node in C/C++. **It cannot be written in Java**: references are not integers and the garbage collector moves objects. It is shown here for completeness and interviews.

## Comparison
| Structure | Search | Insert (known spot) | Extra memory |
|---|---|---|---|
| Singly list | O(n) | O(1) | 1 ptr/node |
| Doubly list | O(n) | O(1) | 2 ptr/node |
| XOR list | O(n) | O(1) | 1 field/node (not in Java) |
| Unrolled list | O(√n) | O(√n) | 1 ptr/block |
| Skip list | O(log n) expected | O(log n) expected | ~2 ptr/node |

## Common mistakes
- **Treating skip-list bounds as worst case.** They are expected (probabilistic).
- **Trying XOR lists in Java.** Use indices into an array if you really need the trick.

## Remember it
> **"Skip = express lanes, Unrolled = boxes of items, XOR = two pointers in one."**

## Mind map
```text
Advanced lists
├── Skip list: levels, coin flips, O(log n) expected
│   └── Java: ConcurrentSkipListMap / Set
├── Unrolled: array blocks per node, cache-friendly, O(√n)
└── XOR list: prev ⊕ next in one field (C/C++ only)
```

## Practice
In a skip list, what is the expected number of levels for n = 1,000,000 keys?

**Solution**
```text
About log₂(1,000,000) ≈ 20 levels, because each level keeps ~half the nodes of the one below.
```

## Connects to
- Before: [Circular Linked List](assets/circular_linked_list.md)
- Next: [Linked List Problems](assets/linked_list_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 3, Linked Lists.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
