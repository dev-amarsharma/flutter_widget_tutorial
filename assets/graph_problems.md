# Graph Problems

> **In one line:** common graph problems combine BFS, DFS and union-find: clone a graph, detect cycles, check bipartiteness, find strongly connected components, Euler paths and the number of provinces.

**Module 3 · Optimisation** · ⏱ 16 min · After: Minimum Spanning Trees

## Why it matters
Interview and contest graph problems rarely say "run BFS". Recognising which traversal or structure fits is the real skill.

## 1. Clone a graph (DFS + map)
```java
class GNode {
    int val; java.util.List<GNode> neighbors = new java.util.ArrayList<>();
    GNode(int v) { val = v; }
}
static GNode clone(GNode node, java.util.Map<GNode, GNode> copies) {
    if (node == null) return null;
    if (copies.containsKey(node)) return copies.get(node);
    GNode copy = new GNode(node.val);
    copies.put(node, copy);                         // register before recursing (handles cycles)
    for (GNode nb : node.neighbors) copy.neighbors.add(clone(nb, copies));
    return copy;
}
```

## 2. Strongly connected components (Kosaraju)
1. DFS the graph, push vertices by finish time.
2. Reverse all edges.
3. Pop vertices; each DFS in the reversed graph collects one SCC.
```java
static int scc(java.util.List<java.util.List<Integer>> adj) {
    int n = adj.size();
    boolean[] seen = new boolean[n];
    java.util.Deque<Integer> order = new java.util.ArrayDeque<>();
    for (int u = 0; u < n; u++) if (!seen[u]) fill(adj, u, seen, order);
    java.util.List<java.util.List<Integer>> rev = new java.util.ArrayList<>();
    for (int i = 0; i < n; i++) rev.add(new java.util.ArrayList<>());
    for (int u = 0; u < n; u++) for (int v : adj.get(u)) rev.get(v).add(u);
    java.util.Arrays.fill(seen, false);
    int count = 0;
    while (!order.isEmpty()) {
        int u = order.pop();
        if (!seen[u]) { count++; mark(rev, u, seen); }
    }
    return count;
}
static void fill(java.util.List<java.util.List<Integer>> g, int u, boolean[] s, java.util.Deque<Integer> st) {
    s[u] = true;
    for (int v : g.get(u)) if (!s[v]) fill(g, v, s, st);
    st.push(u);
}
static void mark(java.util.List<java.util.List<Integer>> g, int u, boolean[] s) {
    s[u] = true;
    for (int v : g.get(u)) if (!s[v]) mark(g, v, s);
}
```
O(V + E). Tarjan's algorithm does it in one DFS with low-link values.

## 3. Euler path / circuit
Uses every **edge** exactly once.
| Graph | Euler circuit | Euler path |
|---|---|---|
| Undirected (connected) | All degrees even | Exactly 0 or 2 odd-degree vertices |
| Directed | in = out for all | One start (out = in + 1), one end (in = out + 1) |

(Königsberg's bridges have four odd-degree land masses → no Euler path.)
A **Hamiltonian** path visits every **vertex** once: NP-complete, no known fast algorithm.

## 4. Number of provinces (union-find on a matrix)
```java
static int provinces(int[][] isConnected) {
    int n = isConnected.length, groups = n;
    int[] p = new int[n];
    for (int i = 0; i < n; i++) p[i] = i;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)
            if (isConnected[i][j] == 1) {
                int a = root(p, i), b = root(p, j);
                if (a != b) { p[a] = b; groups--; }
            }
    return groups;
}
static int root(int[] p, int x) { while (p[x] != x) x = p[x] = p[p[x]]; return x; }
```

## 5. Is the graph a tree?
Connected **and** E = V − 1 (equivalently: connected and acyclic).

## 6. Rotting oranges (multi-source BFS)
Put all rotten oranges in the queue at time 0; each BFS level is one minute.

## 7. Graph colouring / bipartite
2-colourable ⇔ no odd cycle (BFS lesson). k-colouring for k ≥ 3 is NP-complete.

## 8. Travelling salesman (TSP)
Shortest tour visiting all cities: NP-hard. Exact DP over subsets O(2ⁿ · n²); MST-based 2-approximation for metric graphs.

## Problem → tool
| Clue | Tool |
|---|---|
| Fewest steps | BFS |
| Explore all / components / cycles | DFS or union-find |
| Dependencies / order | Topological sort |
| Weighted cheapest route | Dijkstra / Bellman-Ford |
| Connect everything cheaply | MST |
| Groups merging over time | Union-find |
| Mutual reachability | SCC |

## Common mistakes
- **Registering a clone after recursing** → infinite recursion on cycles.
- **Confusing Euler (edges) with Hamiltonian (vertices).**

## Remember it
> **"Steps → BFS, structure → DFS, groups → union-find, order → topo, cost → Dijkstra."**

## Mind map
```text
Graph problems
├── clone graph: DFS + HashMap (register first)
├── SCC: Kosaraju (2 DFS + reverse) / Tarjan
├── Euler: degree parity; Hamiltonian: NP-complete
├── provinces / islands: union-find or DFS
├── tree check: connected and E = V-1
├── rotting oranges: multi-source BFS
└── TSP / k-colouring: NP-hard
```

## Practice
Does a graph with degrees {2, 2, 3, 3, 4} (connected, undirected) have an Euler path? A circuit?

**Solution**
```text
Exactly two odd-degree vertices → Euler path yes (between them), circuit no.
```

## Connects to
- Before: [Minimum Spanning Trees](assets/minimum_spanning_tree.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
