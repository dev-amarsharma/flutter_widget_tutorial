# Comparing Sorts & External Sorting

> **In one line:** choose a sort by size, memory, stability and data shape; when data doesn't fit in RAM, external merge sort sorts chunks then k-way merges them.

**Module 4 · Beyond comparisons** · ⏱ 10 min · After: Counting, Bucket & Radix Sort

## Why it matters
Interviewers ask "which sort would you use and why?". Real systems sort data bigger than memory (logs, database tables). This lesson puts everything side by side.

## The big table
| Algorithm | Best | Average | Worst | Space | Stable | Notes |
|---|---|---|---|---|---|---|
| Bubble | n | n² | n² | 1 | ✅ | Teaching only |
| Selection | n² | n² | n² | 1 | ❌ | Fewest swaps |
| Insertion | n | n² | n² | 1 | ✅ | Small / nearly sorted |
| Shell | n log n | ~n^1.25 | n^1.5 | 1 | ❌ | No recursion |
| Merge | n log n | n log n | n log n | n | ✅ | Linked lists, external |
| Quick | n log n | n log n | n² | log n | ❌ | Fastest in practice |
| Heap | n log n | n log n | n log n | 1 | ❌ | Guaranteed + in-place |
| Tree sort (BST) | n log n | n log n | n² | n | ✅* | Balanced BST → n log n |
| Counting | n + k | n + k | n + k | n + k | ✅ | Small integer range |
| Radix | d(n + b) | d(n + b) | d(n + b) | n + b | ✅ | Fixed-length keys |
| Bucket | n | n | n² | n | ✅ | Uniform data |
| TimSort | n | n log n | n log n | n | ✅ | Java objects, Python |

*Tree sort is stable if equal keys go right and you traverse in-order.

## Decision guide
| Situation | Choose |
|---|---|
| General purpose, primitives | Quick sort (`Arrays.sort(int[])`) |
| Objects, need stability | Merge / TimSort (`List.sort`) |
| Guaranteed O(n log n), O(1) memory | Heap sort |
| n ≤ ~20 or nearly sorted | Insertion sort |
| Linked list | Merge sort |
| Small integer keys | Counting sort |
| Fixed-width keys (phone numbers, IDs) | Radix sort |
| Data larger than RAM | External merge sort |
| Only top k needed | Heap / quickselect, not a full sort |

## TimSort in one paragraph
Java's object sort finds natural **runs** (already ascending or descending stretches), extends short runs to a minimum length with insertion sort, then merges runs with a stack-based policy and "galloping" mode. Real data is often partly sorted, so TimSort is O(n) on sorted input and O(n log n) worst case.

## External sorting
Sort 100 GB on a machine with 8 GB RAM:
1. **Run creation:** read 8 GB chunks, sort each in memory, write sorted runs to disk (13 runs).
2. **k-way merge:** open all runs, keep the current head of each in a min-heap, repeatedly output the smallest and refill from its run.
```java
// k-way merge of sorted runs (lists here stand in for files)
static java.util.List<Integer> kWayMerge(java.util.List<java.util.List<Integer>> runs) {
    java.util.PriorityQueue<int[]> pq =
        new java.util.PriorityQueue<>(java.util.Comparator.comparingInt(x -> x[0]));  // {value, run, index}
    for (int r = 0; r < runs.size(); r++)
        if (!runs.get(r).isEmpty()) pq.offer(new int[] {runs.get(r).get(0), r, 0});
    java.util.List<Integer> out = new java.util.ArrayList<>();
    while (!pq.isEmpty()) {
        int[] top = pq.poll();
        out.add(top[0]);
        int r = top[1], next = top[2] + 1;
        if (next < runs.get(r).size()) pq.offer(new int[] {runs.get(r).get(next), r, next});
    }
    return out;
}
```
Cost is dominated by disk I/O: about 2 passes over the data (read + write) per merge phase. Replacement selection makes runs ~2× memory size on average; polyphase merges reduce passes further.

## Topological sort is not a sorting algorithm
It orders vertices by dependencies, not by key values (see Graphs).

## Common mistakes
- **Sorting to answer a question that needs only one pass** (min, max, k-th element).
- **Forgetting stability** when sorting objects by multiple keys in passes.

## Remember it
> **"Small → insertion, general → quick, stable → merge, guaranteed → heap, integers → counting/radix, huge → external."**

## Mind map
```text
Choosing a sort
├── complexity table: best / avg / worst / space / stable
├── Java: quick (primitives), TimSort (objects)
├── special cases: linked list → merge, tiny → insertion, ints → counting/radix
├── external sort: sorted runs + k-way heap merge
└── don't sort when a heap/selection suffices
```

## Practice
You must sort 1 billion 32-bit integers in memory as fast as possible, stability not needed. Options?

**Solution**
```text
Radix sort with base 2^16 (2 passes) or 2^8 (4 passes) is linear and very fast;
Arrays.parallelSort (multi-threaded) is a strong comparison-based alternative.
```

## Connects to
- Before: [Counting, Bucket & Radix Sort](assets/linear_sorting.md)
- Next: [Sorting Problems](assets/sorting_problems.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
