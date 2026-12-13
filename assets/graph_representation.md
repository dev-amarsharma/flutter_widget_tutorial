# Graph Representation

> **In one line:** store a graph as an adjacency matrix (V×V, O(1) edge lookup, O(V²) space) or adjacency lists (O(V + E) space, fast neighbour iteration); lists win for sparse graphs.

**Module 1 · Graph basics** · ⏱ 10 min · After: Graph Terminology

## Why it matters
Your choice of representation decides the cost of every graph algorithm. BFS is O(V + E) with lists but O(V²) with a matrix.

## 1. Adjacency matrix
`adj[u][v] = 1` (or the weight) if there is an edge u → v.
```java
class MatrixGraph {
    private final boolean[][] adj;
    MatrixGraph(int v) { adj = new boolean[v][v]; }
    void addEdge(int u, int v) { adj[u][v] = true; adj[v][u] = true; }   // undirected
    boolean hasEdge(int u, int v) { return adj[u][v]; }                   // O(1)
    java.util.List<Integer> neighbours(int u) {                           // O(V)
        java.util.List<Integer> res = new java.util.ArrayList<>();
        for (int v = 0; v < adj.length; v++) if (adj[u][v]) res.add(v);
        return res;
    }
}
```
For undirected graphs the matrix is symmetric.

## 2. Adjacency list
Each vertex keeps a list of its neighbours.
```java
class ListGraph {
    private final java.util.List<java.util.List<Integer>> adj = new java.util.ArrayList<>();
    ListGraph(int v) { for (int i = 0; i < v; i++) adj.add(new java.util.ArrayList<>()); }
    void addEdge(int u, int v) { adj.get(u).add(v); adj.get(v).add(u); }  // undirected
    java.util.List<Integer> neighbours(int u) { return adj.get(u); }       // O(degree)
    int vertices() { return adj.size(); }
}
```

## Weighted adjacency list
```java
record Edge(int to, int weight) {}

java.util.List<java.util.List<Edge>> g = new java.util.ArrayList<>();
for (int i = 0; i < 4; i++) g.add(new java.util.ArrayList<>());
g.get(0).add(new Edge(1, 5));    // 0 → 1 costs 5
g.get(0).add(new Edge(2, 3));
g.get(2).add(new Edge(1, 1));
```

## 3. Edge list
Just a list of `(u, v, w)` triples. Ideal for Kruskal (sort edges) and Bellman-Ford (relax all edges).
```java
int[][] edges = { {0, 1, 5}, {0, 2, 3}, {2, 1, 1} };
```

## Comparison
| | Matrix | Adjacency list | Edge list |
|---|---|---|---|
| Space | O(V²) | O(V + E) | O(E) |
| Is (u, v) an edge? | **O(1)** | O(deg u) | O(E) |
| Iterate neighbours of u | O(V) | **O(deg u)** | O(E) |
| Add edge | O(1) | O(1) | O(1) |
| Remove edge | O(1) | O(deg u) | O(E) |
| Best for | Dense graphs, Floyd-Warshall | Sparse graphs, BFS/DFS/Dijkstra | Kruskal, Bellman-Ford |

Most real graphs (roads, social networks) are **sparse**: use adjacency lists.

## Building from input
```java
static java.util.List<java.util.List<Integer>> build(int n, int[][] edges, boolean directed) {
    java.util.List<java.util.List<Integer>> adj = new java.util.ArrayList<>();
    for (int i = 0; i < n; i++) adj.add(new java.util.ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        if (!directed) adj.get(e[1]).add(e[0]);
    }
    return adj;
}
```

## Common mistakes
- **A 100,000 × 100,000 matrix** needs 10¹⁰ cells: out of memory. Use lists.
- **Creating `List<Integer>[]` with generics** gives warnings; prefer `List<List<Integer>>`.
- **Duplicate edges** in lists when input repeats them; dedupe with a `Set` if it matters.

## Remember it
> **"Dense → matrix, sparse → lists, sort edges → edge list."**

## Mind map
```text
Graph representation
├── adjacency matrix: V×V, O(1) edge test, O(V²) space
├── adjacency list: O(V+E) space, O(deg) neighbours  ← default
│   └── weighted: List<List<Edge(to, w)>>
└── edge list: (u, v, w) triples → Kruskal, Bellman-Ford
```

## Practice
Space for a graph with V = 10⁵ and E = 2·10⁵ as a matrix vs adjacency lists?

**Solution**
```text
Matrix: 10¹⁰ cells (≈ 10 GB as booleans) → impossible.
Lists: V + 2E ≈ 5·10⁵ entries → tiny.
```

## Connects to
- Before: [Graph Terminology](assets/graph_basics.md)
- Next: [Breadth-First Search](assets/bfs.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
