# Circular Linked List

> **In one line:** in a circular linked list the last node points back to the first, so there is no null at the end and you can loop forever; it suits round-robin scheduling.

**Module 2 · Linked lists** · ⏱ 10 min · After: Doubly Linked List

## Why it matters
Operating systems give each process a time slice in turn; multiplayer games rotate turns; a music app repeats a playlist. All of these are circles, not lines.

## Structure
```text
      ┌──────────────────────────┐
      ↓                          │
tail.next → [A] → [B] → [C] ─────┘
                         ↑ tail
```
Keeping a reference to the **tail** is handy: `tail.next` is the head, so both ends are O(1).

## Implementation
```java
class CircularList {
    private static class Node {
        int data; Node next;
        Node(int d) { data = d; }
    }
    private Node tail;          // tail.next is the head
    private int size;

    void addFirst(int x) {      // O(1)
        Node n = new Node(x);
        if (tail == null) { tail = n; n.next = n; }
        else { n.next = tail.next; tail.next = n; }
        size++;
    }
    void addLast(int x) {       // O(1): add at front, then move tail
        addFirst(x);
        tail = tail.next;
    }
    int removeFirst() {         // O(1)
        if (tail == null) throw new java.util.NoSuchElementException();
        Node head = tail.next;
        if (head == tail) tail = null; else tail.next = head.next;
        size--;
        return head.data;
    }
    void rotate() { if (tail != null) tail = tail.next; }   // head moves to the back

    void print() {
        if (tail == null) { System.out.println("empty"); return; }
        Node cur = tail.next;
        do {                                    // do-while: visit head even if it is tail
            System.out.print(cur.data + " ");
            cur = cur.next;
        } while (cur != tail.next);
        System.out.println();
    }
}
```

## Traversal needs a different stop condition
There is no `null`, so stop when you are **back at the start**. A `do { } while (cur != start)` loop is the natural fit.

## Round-robin example
```java
CircularList queue = new CircularList();
queue.addLast(1); queue.addLast(2); queue.addLast(3);   // processes
for (int t = 0; t < 5; t++) {
    queue.print();      // the head runs for one time slice
    queue.rotate();     // then goes to the back
}
```

## Josephus problem
n people stand in a circle; every m-th person is eliminated. Who survives? A circular list simulates it in O(n·m):
```java
static int josephus(int n, int m) {
    java.util.ArrayDeque<Integer> q = new java.util.ArrayDeque<>();
    for (int i = 1; i <= n; i++) q.add(i);
    while (q.size() > 1) {
        for (int i = 1; i < m; i++) q.add(q.poll());   // rotate m-1 times
        q.poll();                                      // eliminate the m-th
    }
    return q.peek();
}
// josephus(7, 3) → 4
```

## Variants
| Variant | Description |
|---|---|
| Circular singly | last.next = first |
| Circular doubly | also first.prev = last; Java's `ArrayDeque` uses a circular *array* |

## Common mistakes
- **`while (cur != null)` on a circular list** → infinite loop.
- **Forgetting the single-node case** where `node.next == node`.
- **Losing the tail** after `addLast`; remember to advance it.

## Remember it
> **"No null, so stop where you started."**

## Mind map
```text
Circular linked list
├── last node → first node
├── keep tail: tail.next = head → O(1) both ends
├── traverse with do-while until back at start
├── single node points to itself
└── uses: round-robin, Josephus, repeating playlists
```

## Practice
Count the nodes in a circular list given any node `start`.

**Solution**
```java
static int count(ListNode start) {
    if (start == null) return 0;
    int n = 0;
    ListNode cur = start;
    do { n++; cur = cur.next; } while (cur != start);
    return n;
}
```

## Connects to
- Before: [Doubly Linked List](assets/doubly_linked_list.md)
- Next: [Skip, Unrolled & XOR Lists](assets/advanced_linked_lists.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 3, Linked Lists.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
