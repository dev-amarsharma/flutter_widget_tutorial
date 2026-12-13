# Binary Heaps

> **In one line:** a binary heap is a complete binary tree stored in an array where every parent is smaller (min-heap) or larger (max-heap) than its children; insert sifts up and delete sifts down in O(log n).

**Module 1 · Priority queues** · ⏱ 15 min · After: Priority Queues

## Why it matters
Heaps power `PriorityQueue`, heap sort, Dijkstra and top-k problems. Implementing one yourself is a classic interview task.

## Two rules
1. **Shape:** a complete binary tree (filled level by level, left to right).
2. **Heap order:** in a min-heap, every parent ≤ its children (max-heap: ≥).

```text
Min-heap               Array (0-based)
        1              [1, 3, 2, 7, 4, 5]
      /   \             0  1  2  3  4  5
     3     2
    / \   /            parent(i) = (i - 1) / 2
   7   4 5             left(i)   = 2i + 1
                       right(i)  = 2i + 2
```
The root holds the minimum. Siblings are **not** ordered relative to each other.

## Implementation (min-heap)
```java
class MinHeap {
    private int[] a = new int[16];
    private int size;

    int peek() {
        if (size == 0) throw new java.util.NoSuchElementException();
        return a[0];
    }

    void insert(int x) {                                 // O(log n)
        if (size == a.length) a = java.util.Arrays.copyOf(a, size * 2);
        a[size] = x;
        siftUp(size++);
    }

    int poll() {                                         // O(log n)
        int min = peek();
        a[0] = a[--size];                                // last element to root
        siftDown(0);
        return min;
    }

    private void siftUp(int i) {
        while (i > 0 && a[(i - 1) / 2] > a[i]) {         // parent bigger → swap
            swap(i, (i - 1) / 2);
            i = (i - 1) / 2;
        }
    }

    private void siftDown(int i) {
        while (true) {
            int l = 2 * i + 1, r = l + 1, smallest = i;
            if (l < size && a[l] < a[smallest]) smallest = l;
            if (r < size && a[r] < a[smallest]) smallest = r;
            if (smallest == i) return;                   // heap order restored
            swap(i, smallest);
            i = smallest;
        }
    }

    private void swap(int i, int j) { int t = a[i]; a[i] = a[j]; a[j] = t; }
    int size() { return size; }
}
```

## Trace: insert 0 into [1, 3, 2, 7, 4, 5]
```text
append at index 6 → parent index 2 (value 2) > 0 → swap
index 2 → parent index 0 (value 1) > 0 → swap
result: [0, 3, 1, 7, 4, 5, 2]
```

## Build a heap in O(n) (heapify)
Sift down every non-leaf, from the last one up to the root:
```java
static void heapify(int[] a) {
    for (int i = a.length / 2 - 1; i >= 0; i--) siftDown(a, i, a.length);
}
static void siftDown(int[] a, int i, int n) {
    while (true) {
        int l = 2 * i + 1, r = l + 1, m = i;
        if (l < n && a[l] < a[m]) m = l;
        if (r < n && a[r] < a[m]) m = r;
        if (m == i) return;
        int t = a[i]; a[i] = a[m]; a[m] = t;
        i = m;
    }
}
```
**Why O(n), not O(n log n)?** Half the nodes are leaves (no work), a quarter sift down one level, an eighth two levels... Σ n/2^(h+1) · h = O(n).

## Complexity
| Operation | Cost |
|---|---|
| peek (min) | O(1) |
| insert | O(log n) |
| poll (delete min) | O(log n) |
| build heap from n items | O(n) |
| search arbitrary key | O(n) |
| delete arbitrary index | O(log n) (swap with last, sift up or down) |
| height | ⌊log₂ n⌋ |

## Facts worth knowing
- In a max-heap, the minimum is in one of the **leaves** (indices n/2 .. n−1).
- The second smallest in a min-heap is one of the root's children.
- A sorted array is a valid min-heap (but not every heap is sorted).

## Common mistakes
- **Forgetting the bounds check `l < size`** before comparing children.
- **Using `2i` and `2i + 1`** (1-based formulas) with a 0-based array.
- **Calling insert n times to build a heap** (O(n log n)) when heapify is O(n).

## Remember it
> **"Add at the bottom, bubble up. Take the top, sink down."**

## Mind map
```text
Binary heap
├── complete tree in an array: parent (i-1)/2, children 2i+1, 2i+2
├── min-heap: parent ≤ children (max-heap: ≥)
├── insert: append + sift up, O(log n)
├── poll: last → root + sift down, O(log n)
├── heapify: sift down non-leaves bottom-up, O(n)
└── peek O(1); arbitrary search O(n)
```

## Practice
Is `[10, 15, 30, 40, 50, 100, 40]` a min-heap? Is `[10, 20, 15, 12, 25]`?

**Solution**
```text
First: yes (every parent ≤ its children).
Second: no. Index 1 (20) has child index 3 (12) < 20.
```

## Connects to
- Before: [Priority Queues](assets/priority_queues.md)
- Next: [Heap Problems](assets/heap_problems.md)
- Bridge to [Binary Trees](assets/binary_trees.md): A heap is a complete binary tree
- Bridge to [Heap Sort](assets/heap_sort.md): Build a heap, then pop the max
- Bridge to [Dijkstra's Algorithm](assets/dijkstra.md): Priority queue picks the next vertex

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 7 and 8, Priority Queues and Heaps; Disjoint Sets ADT.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
