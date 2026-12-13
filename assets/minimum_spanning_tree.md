# Minimum Spanning Trees

> **In one line:** a minimum spanning tree connects all vertices of a weighted undirected graph with the least total edge weight; Prim grows one tree with a heap, Kruskal adds cheapest safe edges with union-find.

**Module 3 · Optimisation** · ⏱ 15 min · After: Bellman-Ford & Floyd-Warshall

## Why it matters
Laying cable, building road or pipe networks, clustering and approximation algorithms all need the cheapest way to connect everything without loops.

## Definitions
- **Spanning tree:** a subgraph that is a tree and includes all V vertices (V − 1 edges).
- **MST:** a spanning tree with minimum total weight. If all weights are distinct, the MST is unique.

**Cut property:** for any split of the vertices into two groups, the cheapest edge crossing the split belongs to some MST. Both algorithms below are greedy applications of this.

## Kruskal's algorithm
Sort edges by weight; add an edge if it joins two different components (union-find).
```java
static long kruskal(int n, int[][] edges) {                 // {u, v, w}
    java.util.Arrays.sort(edges, java.util.Comparator.comparingInt(e -> e[2]));
    int[] parent = new int[n];
    for (int i = 0; i < n; i++) parent[i] = i;
    long total = 0;
    int used = 0;
    for (int[] e : edges) {
        int a = find(parent, e[0]), b = find(parent, e[1]);
        if (a == b) continue;                               // would form a cycle
        parent[a] = b;
        total += e[2];
        if (++used == n - 1) break;
    }
    if (used != n - 1) throw new IllegalStateException("Graph is not connected");
    return total;
}
static int find(int[] p, int x) {
    while (p[x] != x) { p[x] = p[p[x]]; x = p[x]; }       // path halving
    return x;
}
```
**O(E log E)** (sorting dominates).

## Prim's algorithm
Grow a single tree from any vertex; always add the cheapest edge leaving the tree.
```java
record Edge(int to, int w) {}

static long prim(java.util.List<java.util.List<Edge>> adj) {
    int n = adj.size();
    boolean[] inTree = new boolean[n];
    java.util.PriorityQueue<int[]> pq =
        new java.util.PriorityQueue<>(java.util.Comparator.comparingInt(a -> a[1]));  // {vertex, weight}
    pq.offer(new int[] {0, 0});
    long total = 0;
    int added = 0;
    while (!pq.isEmpty() && added < n) {
        int[] top = pq.poll();
        int u = top[0];
        if (inTree[u]) continue;                 // stale
        inTree[u] = true;
        total += top[1];
        added++;
        for (Edge e : adj.get(u)) if (!inTree[e.to()]) pq.offer(new int[] {e.to(), e.w()});
    }
    return total;
}
```
**O(E log V)** with a binary heap; O(V²) with an array (good for dense graphs).

## Trace
```text
Edges: A-B 4, A-C 1, B-C 2, B-D 5, C-D 8
Kruskal: A-C (1) ✓, B-C (2) ✓, A-B (4) ✗ cycle, B-D (5) ✓ → total 8
Prim from A: A-C 1, C-B 2, B-D 5 → total 8
```

## Prim vs Kruskal
| | Prim | Kruskal |
|---|---|---|
| Grows | One tree | A forest that merges |
| Needs | Priority queue, adjacency list | Sorted edge list, union-find |
| Best for | Dense graphs | Sparse graphs |
| Time | O(E log V) | O(E log E) |

## Prim vs Dijkstra
Same skeleton, different priority: Prim uses the **edge weight** to the tree, Dijkstra the **total distance** from the source.

## Common mistakes
- **Running MST algorithms on directed graphs.** MST is for undirected graphs (directed version: minimum arborescence).
- **Confusing MST with shortest paths.** The MST path between two vertices is not necessarily their shortest path.

## Remember it
> **"Kruskal: cheapest edge that joins two islands. Prim: cheapest edge that grows my island."**

## Mind map
```text
Minimum spanning tree
├── V-1 edges, all vertices, minimum total weight
├── cut property → greedy is safe
├── Kruskal: sort edges + union-find, O(E log E)
├── Prim: heap of edges leaving the tree, O(E log V)
└── not the same as shortest paths
```

## Practice
Can an MST contain the single heaviest edge of a graph?

**Solution**
```text
Yes, if that edge is a bridge (the only connection to some vertex). Otherwise, if it lies on a cycle, it can be excluded.
```

## Connects to
- Before: [Bellman-Ford & Floyd-Warshall](assets/bellman_ford.md)
- Next: [Graph Problems](assets/graph_problems.md)
- Bridge to [Disjoint Sets (Union-Find)](assets/disjoint_sets.md): Kruskal joins sets
- Bridge to [Greedy Algorithms](assets/greedy_algorithms.md): Prim and Kruskal are greedy

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
