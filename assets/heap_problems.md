# Heap Problems

> **In one line:** heaps shine at 'k' problems: k-th largest, top-k frequent, merge k sorted lists, a running median with two heaps, and scheduling by earliest time.

**Module 1 · Priority queues** · ⏱ 14 min · After: Binary Heaps

## Why it matters
Whenever a problem mentions **k**, **top**, **closest**, **stream** or **merge sorted**, a heap is usually the intended tool.

## 1. k-th largest element (min-heap of size k)
```java
static int kthLargest(int[] a, int k) {
    java.util.PriorityQueue<Integer> pq = new java.util.PriorityQueue<>();
    for (int x : a) {
        pq.offer(x);
        if (pq.size() > k) pq.poll();   // keep the k largest seen so far
    }
    return pq.peek();                    // smallest of the k largest
}
// {3,2,1,5,6,4}, k = 2 → 5
```
O(n log k) time, O(k) space. (Quickselect does O(n) average; see Selection.)

## 2. Merge k sorted lists
```java
class ListNode { int val; ListNode next; ListNode(int v) { val = v; } }

static ListNode mergeK(ListNode[] lists) {
    java.util.PriorityQueue<ListNode> pq =
        new java.util.PriorityQueue<>(java.util.Comparator.comparingInt(n -> n.val));
    for (ListNode l : lists) if (l != null) pq.offer(l);
    ListNode dummy = new ListNode(0), tail = dummy;
    while (!pq.isEmpty()) {
        ListNode n = pq.poll();
        tail.next = n; tail = n;
        if (n.next != null) pq.offer(n.next);
    }
    return dummy.next;
}
```
N total nodes, k lists → **O(N log k)**.

## 3. Running median (two heaps)
A max-heap holds the smaller half, a min-heap the larger half. Keep their sizes within one.
```java
class MedianFinder {
    private final java.util.PriorityQueue<Integer> low =
        new java.util.PriorityQueue<>(java.util.Comparator.reverseOrder());   // max-heap
    private final java.util.PriorityQueue<Integer> high = new java.util.PriorityQueue<>(); // min-heap

    void add(int x) {
        low.offer(x);
        high.offer(low.poll());                 // move the largest of low to high
        if (high.size() > low.size()) low.offer(high.poll());   // rebalance
    }
    double median() {
        return low.size() > high.size() ? low.peek() : (low.peek() + high.peek()) / 2.0;
    }
}
// add 5, 15, 1, 3 → medians 5, 10, 5, 4
```
add: O(log n), median: O(1).

## 4. Top-k frequent elements
```java
static java.util.List<Integer> topKFrequent(int[] a, int k) {
    java.util.Map<Integer, Integer> freq = new java.util.HashMap<>();
    for (int x : a) freq.merge(x, 1, Integer::sum);
    java.util.PriorityQueue<java.util.Map.Entry<Integer, Integer>> pq =
        new java.util.PriorityQueue<>(java.util.Map.Entry.comparingByValue());
    for (var e : freq.entrySet()) {
        pq.offer(e);
        if (pq.size() > k) pq.poll();
    }
    java.util.List<Integer> res = new java.util.ArrayList<>();
    for (var e : pq) res.add(e.getKey());
    return res;
}
```

## 5. k closest points to the origin
```java
static int[][] kClosest(int[][] pts, int k) {
    java.util.PriorityQueue<int[]> pq = new java.util.PriorityQueue<>(
        (p, q) -> Long.compare((long) q[0] * q[0] + (long) q[1] * q[1],
                               (long) p[0] * p[0] + (long) p[1] * p[1]));   // max-heap by distance
    for (int[] p : pts) {
        pq.offer(p);
        if (pq.size() > k) pq.poll();
    }
    return pq.toArray(new int[0][]);
}
```

## 6. Is the array a min-heap?
```java
static boolean isMinHeap(int[] a) {
    for (int i = 0; 2 * i + 1 < a.length; i++) {
        if (a[i] > a[2 * i + 1]) return false;
        if (2 * i + 2 < a.length && a[i] > a[2 * i + 2]) return false;
    }
    return true;
}
```

## 7. Connect ropes with minimum cost (greedy + heap)
Always join the two shortest ropes:
```java
static long minCost(int[] ropes) {
    java.util.PriorityQueue<Long> pq = new java.util.PriorityQueue<>();
    for (int r : ropes) pq.offer((long) r);
    long cost = 0;
    while (pq.size() > 1) {
        long joined = pq.poll() + pq.poll();
        cost += joined;
        pq.offer(joined);
    }
    return cost;
}
// {4, 3, 2, 6} → 29
```
This is the same idea as Huffman coding.

## Which heap?
| Want | Use |
|---|---|
| k largest | min-heap of size k |
| k smallest | max-heap of size k |
| Median | max-heap (low) + min-heap (high) |
| Repeatedly combine smallest | min-heap |

## Common mistakes
- **Using a max-heap for k largest** (then you store all n elements).
- **Distance overflow** in `x*x + y*y`; use `long`.

## Remember it
> **"For the k biggest, guard the door with a min-heap of size k."**

## Mind map
```text
Heap problems
├── k-th largest: min-heap size k → O(n log k)
├── merge k sorted lists: heap of heads → O(N log k)
├── running median: max-heap low + min-heap high
├── top-k frequent: count map + heap
├── k closest points: max-heap by distance
└── min cost ropes / Huffman: combine two smallest
```

## Practice
Sort a nearly sorted array where each element is at most k positions from its place.

**Solution**
```java
static void sortK(int[] a, int k) {
    java.util.PriorityQueue<Integer> pq = new java.util.PriorityQueue<>();
    int idx = 0;
    for (int x : a) {
        pq.offer(x);
        if (pq.size() > k) a[idx++] = pq.poll();
    }
    while (!pq.isEmpty()) a[idx++] = pq.poll();   // O(n log k)
}
```

## Connects to
- Before: [Binary Heaps](assets/binary_heaps.md)
- Next: [Disjoint Sets (Union-Find)](assets/disjoint_sets.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 7 and 8, Priority Queues and Heaps; Disjoint Sets ADT.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
