# Singly Linked List

> **In one line:** a singly linked list is a chain of nodes, each holding data and a reference to the next node; inserting at the head is O(1) but reaching index i costs O(i).

**Module 2 · Linked lists** · ⏱ 14 min · After: Arrays & Dynamic Arrays

## Why it matters
Linked lists teach you to think in **references**. That skill carries over to trees and graphs, and linked-list puzzles are interview favourites.

## The node
```java
class ListNode {
    int data;
    ListNode next;
    ListNode(int data) { this.data = data; }
}
```
```text
head → [10 | •] → [20 | •] → [30 | null]
```

## A complete singly linked list
```java
class SinglyLinkedList {
    private ListNode head;
    private int size;

    // Insert at the beginning: O(1)
    void addFirst(int x) {
        ListNode node = new ListNode(x);
        node.next = head;
        head = node;
        size++;
    }

    // Insert at the end: O(n) (O(1) if we also keep a tail reference)
    void addLast(int x) {
        ListNode node = new ListNode(x);
        if (head == null) { head = node; size++; return; }
        ListNode cur = head;
        while (cur.next != null) cur = cur.next;
        cur.next = node;
        size++;
    }

    // Insert at position pos (0-based): O(pos)
    void insertAt(int pos, int x) {
        if (pos < 0 || pos > size) throw new IndexOutOfBoundsException();
        if (pos == 0) { addFirst(x); return; }
        ListNode prev = head;
        for (int i = 0; i < pos - 1; i++) prev = prev.next;
        ListNode node = new ListNode(x);
        node.next = prev.next;      // 1. new node points forward
        prev.next = node;           // 2. previous node points to new node
        size++;
    }

    // Delete first occurrence of x: O(n)
    boolean remove(int x) {
        if (head == null) return false;
        if (head.data == x) { head = head.next; size--; return true; }
        ListNode prev = head;
        while (prev.next != null && prev.next.data != x) prev = prev.next;
        if (prev.next == null) return false;
        prev.next = prev.next.next; // unlink; the GC frees the node
        size--;
        return true;
    }

    // Traverse: O(n)
    void print() {
        StringBuilder sb = new StringBuilder();
        for (ListNode cur = head; cur != null; cur = cur.next) sb.append(cur.data).append(" → ");
        System.out.println(sb.append("null"));
    }
}
```

## Insertion order matters
When inserting after `prev`, always set `node.next = prev.next` **before** `prev.next = node`. Reverse the order and you lose the rest of the list.

## Complexity
| Operation | Cost |
|---|---|
| Access k-th element | O(k) |
| Insert / delete at head | O(1) |
| Insert at tail | O(n), or O(1) with a tail pointer |
| Delete at tail | O(n) (need the node before it) |
| Search | O(n) |
| Extra memory | one reference per node |

## In the Java library
`java.util.LinkedList` is actually **doubly** linked and implements both `List` and `Deque`. For stacks and queues, `ArrayDeque` is usually faster because it is array-backed.

## Common mistakes
- **Losing the head.** Traverse with a separate `cur` variable, never with `head` itself.
- **NullPointerException on `cur.next.data`.** Check `cur.next != null` first.
- **Forgetting the empty-list and single-node cases** in delete.
- **Using a dummy (sentinel) head avoids special cases:** `ListNode dummy = new ListNode(0); dummy.next = head;`.

## Remember it
> **"Link the new node first, then cut in."** `node.next = prev.next; prev.next = node;`

## Mind map
```text
Singly linked list
├── node = data + next
├── head (+ optional tail, size)
├── O(1): insert/delete at head
├── O(n): access, search, delete tail
├── order of pointer updates matters
└── dummy head removes edge cases
```

## Practice
Write `int length(ListNode head)` both iteratively and recursively.

**Solution**
```java
static int lengthIter(ListNode head) {
    int n = 0;
    for (ListNode c = head; c != null; c = c.next) n++;
    return n;
}
static int lengthRec(ListNode head) {
    return head == null ? 0 : 1 + lengthRec(head.next);
}
```

## Connects to
- Before: [Arrays & Dynamic Arrays](assets/arrays_basics.md)
- Next: [Doubly Linked List](assets/doubly_linked_list.md)
- Bridge to [Implementing a Stack](assets/stack_implementation.md): A linked list makes an unbounded stack
- Bridge to [Separate Chaining](assets/separate_chaining.md): Each bucket is a linked list

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 3, Linked Lists.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
