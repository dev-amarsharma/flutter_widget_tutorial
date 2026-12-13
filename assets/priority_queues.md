# Priority Queues

> **In one line:** a priority queue always removes the element with the highest priority (smallest or largest key) rather than the oldest; Java provides PriorityQueue, a binary min-heap.

**Module 1 · Priority queues** · ⏱ 8 min · Start here

## Why it matters
Emergency rooms treat the most urgent patient first, operating systems run high-priority jobs first, Dijkstra always expands the closest vertex. All of these need "give me the best item" quickly.

## Priority Queue ADT
| Operation | Meaning |
|---|---|
| `insert(key, data)` | Add an element with a priority |
| `deleteMin()` / `deleteMax()` | Remove and return the best element |
| `getMin()` / `getMax()` | Look at the best element |
| `size()`, `isEmpty()` | Status |
| Auxiliary: k-th smallest, change priority, merge | Optional |

A **min priority queue** returns the smallest key first; a **max priority queue** returns the largest.

## Implementations compared
| Implementation | Insert | deleteMin | getMin |
|---|---|---|---|
| Unordered array | O(1) | O(n) | O(n) |
| Unordered linked list | O(1) | O(n) | O(n) |
| Ordered array | O(n) | O(1) | O(1) |
| Ordered linked list | O(n) | O(1) | O(1) |
| Balanced BST | O(log n) | O(log n) | O(log n) |
| **Binary heap** | **O(log n)** | **O(log n)** | **O(1)** |
| Binomial / Fibonacci heap | O(1) amortized | O(log n) | O(1) |

The **binary heap** is the sweet spot: simple, array-based, fast.

## Java's PriorityQueue
```java
// Min-heap of integers (natural order)
java.util.PriorityQueue<Integer> minPq = new java.util.PriorityQueue<>();
minPq.add(5); minPq.add(1); minPq.add(8);
System.out.println(minPq.poll());   // 1
System.out.println(minPq.peek());   // 5

// Max-heap
java.util.PriorityQueue<Integer> maxPq = new java.util.PriorityQueue<>(java.util.Comparator.reverseOrder());
```

Custom priorities with a `Comparator`:
```java
record Task(String name, int priority) {}

java.util.PriorityQueue<Task> tasks =
    new java.util.PriorityQueue<>(java.util.Comparator.comparingInt(Task::priority));
tasks.add(new Task("email", 3));
tasks.add(new Task("server down", 1));
tasks.add(new Task("lunch", 5));
while (!tasks.isEmpty()) System.out.println(tasks.poll().name());
// server down, email, lunch
```

| Method | Cost |
|---|---|
| `add` / `offer` | O(log n) |
| `poll` | O(log n) |
| `peek` | O(1) |
| `remove(Object)`, `contains` | O(n) |
| Iteration order | **Not sorted!** |

## Applications
- Data compression (Huffman coding)
- Shortest paths (Dijkstra) and minimum spanning trees (Prim)
- Event-driven simulation (next event by time)
- Selection: k-th smallest, top-k, merging k sorted lists
- Job scheduling by priority

## Common mistakes
- **Printing a PriorityQueue expecting sorted order.** Only `poll()` order is sorted.
- **Comparator overflow:** `(a, b) -> a - b` overflows for large values; use `Integer.compare(a, b)` or `Comparator.comparingInt`.
- **Changing an element's priority while it is inside the queue.** Remove and re-insert instead.

## Remember it
> **"Not first-come, but most-important-first."**

## Mind map
```text
Priority queue
├── ops: insert, deleteMin/Max, getMin/Max
├── implementations: arrays/lists O(n) · BST O(log n) · heap O(log n), peek O(1)
├── Java: PriorityQueue (min-heap), Comparator.reverseOrder() for max
├── pitfalls: iteration not sorted, comparator overflow
└── uses: Dijkstra, Prim, Huffman, top-k, scheduling
```

## Practice
Return the k largest numbers of an array using a priority queue.

**Solution**
```java
static java.util.List<Integer> topK(int[] a, int k) {
    java.util.PriorityQueue<Integer> pq = new java.util.PriorityQueue<>();   // min-heap of size k
    for (int x : a) {
        pq.offer(x);
        if (pq.size() > k) pq.poll();             // drop the smallest
    }
    return new java.util.ArrayList<>(pq);         // O(n log k)
}
```

## Connects to
- Next: [Binary Heaps](assets/binary_heaps.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 7 and 8, Priority Queues and Heaps; Disjoint Sets ADT.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
