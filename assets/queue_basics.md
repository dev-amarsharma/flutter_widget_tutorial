# Queue ADT

> **In one line:** a queue is a First-In-First-Out (FIFO) line: enqueue at the rear, dequeue from the front, both O(1).

**Module 2 · Queues** · ⏱ 8 min · After: Monotonic Stack

## Why it matters
Whenever work must be handled in arrival order you need a queue: print jobs, network packets, message brokers, task schedulers and breadth-first search.

## The idea
Think of people waiting at a ticket counter. New people join at the **rear**; the person at the **front** is served first: **FIFO**.
```text
enqueue A, B, C          dequeue → A
front → [A][B][C] ← rear   front → [B][C] ← rear
```

## Queue ADT
| Operation | Meaning | Cost |
|---|---|---|
| `enqueue(x)` | Insert at rear | O(1) |
| `dequeue()` | Remove and return front | O(1) |
| `front()` / `peek()` | Look at front | O(1) |
| `size()`, `isEmpty()` | Status | O(1) |
| `isFull()` | For fixed-capacity queues | O(1) |

**Exceptions:** dequeue on an empty queue is *underflow*; enqueue on a full fixed queue is *overflow*.

## Queues in Java
```java
java.util.Queue<String> q = new java.util.ArrayDeque<>();
q.offer("A");                     // enqueue
q.offer("B");
q.offer("C");
System.out.println(q.peek());     // A
System.out.println(q.poll());     // A (dequeue)
System.out.println(q.size());     // 2
```

| | Throws on failure | Returns special value |
|---|---|---|
| Insert | `add(e)` | `offer(e)` → false |
| Remove | `remove()` | `poll()` → null |
| Examine | `element()` | `peek()` → null |

Implementations: `ArrayDeque` (fast, general), `LinkedList` (allows nulls), `PriorityQueue` (**not FIFO**: ordered by priority), `ArrayBlockingQueue` / `LinkedBlockingQueue` (thread-safe producer–consumer).

## Applications
**Direct**
- Operating-system job scheduling (FIFO order)
- Simulating real-world lines (ticket counters, call centres)
- Multiprogramming and asynchronous data transfer (pipes, file IO, sockets)
- Waiting time estimation at a call centre

**Indirect**
- Helper for algorithms: **BFS**, level-order tree traversal
- Component of other structures (a stack from two queues)

## Example: hot potato (simulation)
```java
static String hotPotato(java.util.List<String> names, int passes) {
    java.util.Queue<String> q = new java.util.ArrayDeque<>(names);
    while (q.size() > 1) {
        for (int i = 0; i < passes; i++) q.offer(q.poll());  // pass the potato
        q.poll();                                            // holder is out
    }
    return q.peek();
}
```

## Common mistakes
- **Using `PriorityQueue` expecting FIFO.**
- **`ArrayDeque` rejects `null` elements**; use `LinkedList` if you truly need nulls (rarely a good idea).
- **Using `remove()` when the queue may be empty**; prefer `poll()` and check for `null`.

## Remember it
> **"First come, first served."**

## Mind map
```text
Queue (FIFO)
├── enqueue at rear · dequeue at front (O(1))
├── Java: Queue<T> q = new ArrayDeque<>()
│   ├── offer / poll / peek (no exceptions)
│   └── add / remove / element (throw)
├── variants: PriorityQueue (not FIFO), BlockingQueue (threads)
└── uses: scheduling, buffering, BFS, simulations
```

## Practice
Print the first n binary numbers ("1", "10", "11", ...) using a queue.

**Solution**
```java
static void binaries(int n) {
    java.util.Queue<String> q = new java.util.ArrayDeque<>();
    q.offer("1");
    for (int i = 0; i < n; i++) {
        String s = q.poll();
        System.out.println(s);
        q.offer(s + "0");
        q.offer(s + "1");
    }
}
```

## Connects to
- Before: [Monotonic Stack](assets/monotonic_stack.md)
- Next: [Implementing a Queue](assets/queue_implementation.md)
- Bridge to [Breadth-First Search](assets/bfs.md): BFS uses a queue

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
