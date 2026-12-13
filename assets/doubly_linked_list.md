# Doubly Linked List

> **In one line:** a doubly linked list gives every node both next and prev references, so you can walk both ways and delete a known node in O(1).

**Module 2 · Linked lists** · ⏱ 12 min · After: Singly Linked List

## Why it matters
Browser history, music playlists, undo/redo and LRU caches all need to move both ways or remove an item from the middle quickly. That is exactly what a doubly linked list offers.

## The node
```java
class DNode {
    int data;
    DNode prev, next;
    DNode(int data) { this.data = data; }
}
```
```text
null ← [10] ⇄ [20] ⇄ [30] → null
       head             tail
```

## Implementation with sentinels
Two dummy nodes (head and tail sentinels) remove every null check.
```java
class DoublyLinkedList {
    private final DNode head = new DNode(0), tail = new DNode(0);  // sentinels
    private int size;

    DoublyLinkedList() { head.next = tail; tail.prev = head; }

    private void insertBetween(DNode a, DNode node, DNode b) {   // O(1)
        node.prev = a; node.next = b;
        a.next = node; b.prev = node;
        size++;
    }
    void addFirst(int x) { insertBetween(head, new DNode(x), head.next); }
    void addLast(int x)  { insertBetween(tail.prev, new DNode(x), tail); }

    void unlink(DNode node) {                                    // O(1) given the node
        node.prev.next = node.next;
        node.next.prev = node.prev;
        size--;
    }
    int removeFirst() {
        if (size == 0) throw new java.util.NoSuchElementException();
        DNode n = head.next; unlink(n); return n.data;
    }
    int removeLast() {
        if (size == 0) throw new java.util.NoSuchElementException();
        DNode n = tail.prev; unlink(n); return n.data;
    }
    void printBackward() {
        for (DNode c = tail.prev; c != head; c = c.prev) System.out.print(c.data + " ");
        System.out.println();
    }
}
```

## Singly vs doubly
| | Singly | Doubly |
|---|---|---|
| Pointers per node | 1 | 2 |
| Traverse backwards | ❌ | ✅ |
| Delete a given node | O(n) (find previous) | **O(1)** |
| Delete at tail (with tail ref) | O(n) | **O(1)** |
| Memory | Less | More |
| Pointer updates per insert | 2 | 4 |

## Real use: LRU cache
`LinkedHashMap` is a hash map plus a doubly linked list. With `accessOrder = true` it moves each accessed entry to the end, and `removeEldestEntry` evicts the least recently used.
```java
class LRUCache<K, V> extends java.util.LinkedHashMap<K, V> {
    private final int capacity;
    LRUCache(int capacity) {
        super(16, 0.75f, true);            // true = access order
        this.capacity = capacity;
    }
    @Override
    protected boolean removeEldestEntry(java.util.Map.Entry<K, V> eldest) {
        return size() > capacity;
    }
}
```

## Common mistakes
- **Updating only two of the four pointers** on insert. Draw the boxes and arrows before coding.
- **Unlinking in the wrong order** when not using sentinels; check for null neighbours at the ends.
- **Forgetting `size` bookkeeping.**

## Remember it
> **"Two links, four updates."** Every insert or delete touches four references.

## Mind map
```text
Doubly linked list
├── node = prev + data + next
├── sentinels (head, tail) → no null checks
├── O(1): add/remove at both ends, unlink a known node
├── costs: extra reference per node
└── uses: LRU cache (LinkedHashMap), undo/redo, playlists, Deque
```

## Practice
Reverse a doubly linked list in place (no sentinels) and return the new head.

**Solution**
```java
static DNode reverse(DNode head) {
    DNode cur = head, last = null;
    while (cur != null) {
        DNode tmp = cur.prev;   // swap prev and next
        cur.prev = cur.next;
        cur.next = tmp;
        last = cur;
        cur = cur.prev;         // old next
    }
    return last;
}
```

## Connects to
- Before: [Singly Linked List](assets/singly_linked_list.md)
- Next: [Circular Linked List](assets/circular_linked_list.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 3, Linked Lists.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
