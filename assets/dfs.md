# Depth-First Search

> **In one line:** depth-first search goes as deep as possible along one path before backtracking, using recursion or a stack; it powers cycle detection, components, topological sort and bridges.

**Module 2 · Traversals** · ⏱ 12 min · After: Breadth-First Search

## Why it matters
DFS is the Swiss-army knife of graph algorithms: maze solving, detecting cycles, finding connected and strongly connected components, articulation points and topological order all start from DFS.

## Recursive DFS
```java
static void dfs(java.util.List<java.util.List<Integer>> adj, int u, boolean[] visited,
                java.util.List<Integer> order) {
    visited[u] = true;
    order.add(u);                            // pre-order visit
    for (int v : adj.get(u)) {
        if (!visited[v]) dfs(adj, v, visited, order);
    }
}
```
```text
Graph: 0–1, 0–2, 1–3, 2–3, 3–4
DFS from 0 (neighbours in order): 0 1 3 2 4
```

## Iterative DFS (explicit stack)
```java
static java.util.List<Integer> dfsIter(java.util.List<java.util.List<Integer>> adj, int src) {
    boolean[] visited = new boolean[adj.size()];
    java.util.List<Integer> order = new java.util.ArrayList<>();
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();
    st.push(src);
    while (!st.isEmpty()) {
        int u = st.pop();
        if (visited[u]) continue;            // may be pushed several times
        visited[u] = true;
        order.add(u);
        java.util.List<Integer> nb = adj.get(u);
        for (int i = nb.size() - 1; i >= 0; i--)   // reverse so the first neighbour is visited first
            if (!visited[nb.get(i)]) st.push(nb.get(i));
    }
    return order;
}
```

## Discovery and finish times; edge types
Record `in[u]` when you enter u and `out[u]` when you leave. In a directed graph, an edge u → v is a:
| Edge | Condition |
|---|---|
| Tree edge | v first discovered from u |
| **Back edge** | v is an ancestor still on the stack → **cycle** |
| Forward edge | v is a descendant already finished |
| Cross edge | v is in another finished branch |

## Cycle detection in a directed graph (three colours)
```java
static boolean hasCycle(java.util.List<java.util.List<Integer>> adj) {
    int[] state = new int[adj.size()];           // 0 white, 1 grey (on stack), 2 black (done)
    for (int u = 0; u < adj.size(); u++)
        if (state[u] == 0 && cycleFrom(adj, u, state)) return true;
    return false;
}
static boolean cycleFrom(java.util.List<java.util.List<Integer>> adj, int u, int[] state) {
    state[u] = 1;
    for (int v : adj.get(u)) {
        if (state[v] == 1) return true;          // back edge
        if (state[v] == 0 && cycleFrom(adj, v, state)) return true;
    }
    state[u] = 2;
    return false;
}
```
For **undirected** graphs, a cycle exists if you reach a visited vertex that is not your parent.

## Articulation points and bridges (Tarjan, low-link)
`low[u]` = smallest discovery time reachable from u's subtree using at most one back edge.
```java
static int timer;
static void bridges(java.util.List<java.util.List<Integer>> adj, int u, int parent,
                    int[] disc, int[] low, java.util.List<int[]> out) {
    disc[u] = low[u] = ++timer;
    for (int v : adj.get(u)) {
        if (v == parent) continue;
        if (disc[v] == 0) {
            bridges(adj, v, u, disc, low, out);
            low[u] = Math.min(low[u], low[v]);
            if (low[v] > disc[u]) out.add(new int[] {u, v});   // no way back around → bridge
        } else {
            low[u] = Math.min(low[u], disc[v]);                 // back edge
        }
    }
}
```
A vertex u (not the root) is an **articulation point** if some child v has `low[v] >= disc[u]`; the root is one if it has two or more DFS children.

## Complexity
O(V + E) time with adjacency lists; O(V) space for visited plus recursion depth.

## BFS vs DFS
| | BFS | DFS |
|---|---|---|
| Container | Queue | Stack / recursion |
| Order | Level by level | Deep first |
| Shortest path (unweighted) | ✅ | ❌ |
| Cycle detection, topo sort, bridges, SCC | possible but awkward | ✅ natural |
| Memory | Width of graph | Depth of graph |

## Common mistakes
- **Using a single visited flag for directed cycles.** A visited-but-finished vertex is not a cycle; you need the grey state.
- **Deep recursion** on 10⁵+ vertices → `StackOverflowError`; switch to the iterative version.

## Remember it
> **"Go deep, hit a wall, back up, try the next door."**

## Mind map
```text
DFS
├── recursion or explicit stack, O(V + E)
├── discovery / finish times → edge types
├── directed cycle: grey (on stack) → back edge
├── undirected cycle: visited non-parent neighbour
├── low-link → bridges, articulation points
└── base of topological sort and SCC
```

## Practice
Count the number of islands in a grid of '1' (land) and '0' (water) with DFS.

**Solution**
```java
static int islands(char[][] g) {
    int count = 0;
    for (int r = 0; r < g.length; r++)
        for (int c = 0; c < g[0].length; c++)
            if (g[r][c] == '1') { count++; sink(g, r, c); }
    return count;
}
static void sink(char[][] g, int r, int c) {
    if (r < 0 || c < 0 || r >= g.length || c >= g[0].length || g[r][c] != '1') return;
    g[r][c] = '0';
    sink(g, r + 1, c); sink(g, r - 1, c); sink(g, r, c + 1); sink(g, r, c - 1);
}
```

## Connects to
- Before: [Breadth-First Search](assets/bfs.md)
- Next: [Topological Sort](assets/topological_sort.md)
- Bridge to [Backtracking](assets/backtracking.md): DFS is backtracking on a graph
- Bridge to [Stack ADT](assets/stack_basics.md): Iterative DFS uses a stack

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
