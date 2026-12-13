# Dijkstra's Algorithm

> **In one line:** Dijkstra's algorithm finds shortest paths from one source in graphs with non-negative weights by repeatedly settling the closest unsettled vertex, using a priority queue for O((V + E) log V).

**Module 3 · Optimisation** · ⏱ 14 min · After: Shortest Path (Unweighted)

## Why it matters
GPS navigation, network routing (OSPF) and game path-finding all solve weighted shortest paths. Dijkstra is the standard tool whenever weights are non-negative.

## Idea
- `dist[src] = 0`, all others ∞.
- Repeatedly take the unsettled vertex u with the **smallest** `dist` (greedy choice) and **relax** its edges:
```text
if dist[u] + w(u, v) < dist[v]:  dist[v] = dist[u] + w(u, v)
```
- Once a vertex is taken from the queue, its distance is final.

## Implementation (lazy deletion with PriorityQueue)
```java
record Edge(int to, int w) {}

static long[] dijkstra(java.util.List<java.util.List<Edge>> adj, int src) {
    int n = adj.size();
    long[] dist = new long[n];
    java.util.Arrays.fill(dist, Long.MAX_VALUE);
    dist[src] = 0;
    java.util.PriorityQueue<long[]> pq =
        new java.util.PriorityQueue<>(java.util.Comparator.comparingLong(a -> a[1]));  // {vertex, dist}
    pq.offer(new long[] {src, 0});
    while (!pq.isEmpty()) {
        long[] top = pq.poll();
        int u = (int) top[0];
        if (top[1] > dist[u]) continue;           // stale entry: a shorter path was found
        for (Edge e : adj.get(u)) {
            long nd = dist[u] + e.w();
            if (nd < dist[e.to()]) {
                dist[e.to()] = nd;
                pq.offer(new long[] {e.to(), nd});
            }
        }
    }
    return dist;
}
```
Java's `PriorityQueue` has no decrease-key, so we insert a new entry and skip stale ones ("lazy deletion").

## Trace
```text
Edges: A→B 4, A→C 1, C→B 2, B→D 1, C→D 5
settle A (0): B = 4, C = 1
settle C (1): B = min(4, 1+2) = 3, D = 6
settle B (3): D = min(6, 3+1) = 4
settle D (4)
Result: A 0, B 3, C 1, D 4      Path to D: A → C → B → D
```

## Why negative weights break it
Once settled, a vertex is never revisited. A later negative edge could have made it cheaper:
```text
A→B 2, A→C 3, C→B -2   Dijkstra settles B at 2, true answer 1.
```
Use Bellman-Ford for negative weights.

## Complexity
| Priority queue | Time |
|---|---|
| Unsorted array (dense graphs) | O(V²) |
| Binary heap (`PriorityQueue`) | **O((V + E) log V)** |
| Fibonacci heap | O(E + V log V) |

Space: O(V + E).

## Variations
- **Single target:** stop as soon as the target is polled.
- **Path reconstruction:** store `parent[v] = u` when relaxing.
- **A\* search:** add a heuristic h(v) (e.g. straight-line distance) to the priority: explores fewer vertices on maps.
- **Network delay time:** max of all Dijkstra distances.

## Common mistakes
- **Using `int` distances** that overflow when adding to `Integer.MAX_VALUE`.
- **Not skipping stale entries** → O(E log E) extra work or wrong results with a `visited` mix-up.
- **Applying it to negative edges.**

## Remember it
> **"Settle the nearest, relax its roads."**

## Mind map
```text
Dijkstra
├── non-negative weights only
├── greedy: pop smallest dist, relax edges
├── PriorityQueue + lazy deletion (skip stale)
├── O((V + E) log V)
├── parent[] → paths; early exit for single target
└── A* = Dijkstra + heuristic
```

## Practice
Why does Dijkstra on an unweighted graph behave like BFS?

**Solution**
```text
All weights are 1, so the priority queue pops vertices in the same non-decreasing distance order as BFS's FIFO queue.
```

## Connects to
- Before: [Shortest Path (Unweighted)](assets/shortest_path_unweighted.md)
- Next: [Bellman-Ford & Floyd-Warshall](assets/bellman_ford.md)
- Bridge to [Binary Heaps](assets/binary_heaps.md): Priority queue picks the next vertex
- Bridge to [Greedy Algorithms](assets/greedy_algorithms.md): Dijkstra greedily settles the nearest vertex

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
