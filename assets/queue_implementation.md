# Implementing a Queue

> **In one line:** a queue is built on a circular array (wrapping indices with modulo) or a linked list with head and tail pointers, giving O(1) enqueue and dequeue.

**Module 2 · Queues** · ⏱ 12 min · After: Queue ADT

## Why it matters
A naive array queue that shifts elements on every dequeue is O(n). The circular array trick is a small idea with a big pay-off, and it is exactly how `ArrayDeque` works.

## The problem with a simple array
If `front` only moves right, the array "runs out" even when earlier slots are free. Shifting everything left on each dequeue costs O(n).

## Circular array queue
Treat the array as a ring: indices wrap with `% capacity`.
```text
capacity 5, after enqueue A..E, dequeue A, B, enqueue F, G
index:  0   1   2   3   4
       [F] [G] [C] [D] [E]
            ↑rear   ↑front=2
```
```java
class CircularQueue {
    private final int[] data;
    private int front = 0, size = 0;

    CircularQueue(int capacity) { data = new int[capacity]; }

    void enqueue(int x) {
        if (size == data.length) throw new IllegalStateException("Queue full");
        int rear = (front + size) % data.length;    // wrap around
        data[rear] = x;
        size++;
    }
    int dequeue() {
        if (size == 0) throw new IllegalStateException("Queue empty");
        int x = data[front];
        front = (front + 1) % data.length;
        size--;
        return x;
    }
    int peek() {
        if (size == 0) throw new IllegalStateException("Queue empty");
        return data[front];
    }
    boolean isEmpty() { return size == 0; }
    boolean isFull()  { return size == data.length; }
}
```
**Full vs empty:** with only `front` and `rear`, both states look like `front == rear`. Keep a `size` counter (as above) or leave one slot unused.

## Dynamic circular array
When full, copy elements **in queue order** into an array twice as big:
```java
private int[] grow(int[] old, int front, int size) {
    int[] bigger = new int[old.length * 2];
    for (int i = 0; i < size; i++) bigger[i] = old[(front + i) % old.length];
    return bigger;                     // new front = 0
}
```

## Linked-list queue
Enqueue at the **tail**, dequeue at the **head**.
```java
class LinkedQueue<T> {
    private static class Node<T> { T val; Node<T> next; Node(T v) { val = v; } }
    private Node<T> head, tail;
    private int size;

    void enqueue(T x) {
        Node<T> n = new Node<>(x);
        if (tail == null) head = tail = n;
        else { tail.next = n; tail = n; }
        size++;
    }
    T dequeue() {
        if (head == null) throw new java.util.NoSuchElementException();
        T x = head.val;
        head = head.next;
        if (head == null) tail = null;    // queue became empty
        size--;
        return x;
    }
    boolean isEmpty() { return head == null; }
}
```

## Comparison
| | Circular array | Linked list |
|---|---|---|
| enqueue / dequeue | O(1) (amortized if resizing) | O(1) |
| Memory | Compact, may have spare slots | Node object + reference per item |
| Cache | Excellent | Poor |
| Max size | Fixed or resize | Unlimited |

## Stack from two queues
```java
class StackOfQueues {
    private java.util.Queue<Integer> q1 = new java.util.ArrayDeque<>(), q2 = new java.util.ArrayDeque<>();
    void push(int x) {                // O(n): new item goes to the front
        q2.offer(x);
        while (!q1.isEmpty()) q2.offer(q1.poll());
        java.util.Queue<Integer> t = q1; q1 = q2; q2 = t;
    }
    int pop() { return q1.poll(); }   // O(1)
}
```

## Common mistakes
- **Forgetting to reset `tail` to null** when the linked queue becomes empty.
- **Copying a circular array with `Arrays.copyOf`** when growing; the order breaks if it wraps.
- **Computing rear as `front + size` without `%`.**

## Remember it
> **"Wrap with modulo, count with size."**

## Mind map
```text
Queue implementations
├── circular array: (front + size) % cap, front = (front+1) % cap
│   ├── size counter separates full vs empty
│   └── grow by copying in queue order
├── linked list: enqueue at tail, dequeue at head
└── stack from 2 queues: push O(n), pop O(1)
```

## Practice
A circular queue of capacity 4 has `front = 3`, `size = 2`. Where does the next enqueue go?

**Solution**
```text
rear = (3 + 2) % 4 = 1
```

## Connects to
- Before: [Queue ADT](assets/queue_basics.md)
- Next: [Deques & Queue Problems](assets/deque_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
