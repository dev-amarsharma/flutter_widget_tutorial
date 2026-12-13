# Topological Sort

> **In one line:** a topological order lists a DAG's vertices so every edge goes from earlier to later; get it with Kahn's in-degree queue or by reversing DFS finish order, both O(V + E).

**Module 2 · Traversals** · ⏱ 12 min · After: Depth-First Search

## Why it matters
Build systems (Gradle, Maven), course prerequisites, spreadsheet recalculation and task schedulers must do things in dependency order. That order is a topological sort.

## Definition
For a **DAG** (directed acyclic graph), a topological order is a linear ordering of vertices such that for every edge u → v, u comes before v. A graph with a cycle has **no** topological order. There can be many valid orders.
```text
Courses: math → algorithms, programming → algorithms, programming → databases
Valid orders: math, programming, algorithms, databases
              programming, databases, math, algorithms
```

## Kahn's algorithm (BFS with in-degrees)
```java
static java.util.List<Integer> kahn(java.util.List<java.util.List<Integer>> adj) {
    int n = adj.size();
    int[] indeg = new int[n];
    for (java.util.List<Integer> out : adj) for (int v : out) indeg[v]++;
    java.util.Queue<Integer> q = new java.util.ArrayDeque<>();
    for (int i = 0; i < n; i++) if (indeg[i] == 0) q.offer(i);   // no prerequisites
    java.util.List<Integer> order = new java.util.ArrayList<>();
    while (!q.isEmpty()) {
        int u = q.poll();
        order.add(u);
        for (int v : adj.get(u)) if (--indeg[v] == 0) q.offer(v);
    }
    if (order.size() != n) throw new IllegalStateException("Graph has a cycle");
    return order;
}
```
Bonus: if `order.size() < n`, the leftover vertices are on or behind a cycle, so Kahn's doubles as **cycle detection**.

## DFS-based (reverse post-order)
```java
static java.util.List<Integer> topoDfs(java.util.List<java.util.List<Integer>> adj) {
    boolean[] seen = new boolean[adj.size()];
    java.util.Deque<Integer> stack = new java.util.ArrayDeque<>();
    for (int u = 0; u < adj.size(); u++) if (!seen[u]) visit(adj, u, seen, stack);
    return new java.util.ArrayList<>(stack);       // pop order = reverse finish order
}
static void visit(java.util.List<java.util.List<Integer>> adj, int u, boolean[] seen,
                  java.util.Deque<Integer> stack) {
    seen[u] = true;
    for (int v : adj.get(u)) if (!seen[v]) visit(adj, v, seen, stack);
    stack.push(u);                                 // after all descendants are done
}
```
(Add the grey/black cycle check from the DFS lesson if the input may not be a DAG.)

## Course schedule example
```java
static boolean canFinish(int courses, int[][] prereq) {   // prereq[i] = {course, needs}
    java.util.List<java.util.List<Integer>> adj = new java.util.ArrayList<>();
    for (int i = 0; i < courses; i++) adj.add(new java.util.ArrayList<>());
    for (int[] p : prereq) adj.get(p[1]).add(p[0]);       // needs → course
    try { kahn(adj); return true; } catch (IllegalStateException e) { return false; }
}
```

## Applications
- Build and package dependency resolution
- Course and task scheduling
- Spreadsheet cell evaluation
- Instruction scheduling in compilers
- **Shortest / longest path in a DAG** in O(V + E): relax edges in topological order (works with negative weights too)

```java
// Longest path in a weighted DAG (e.g., critical path of a project)
static long[] longestFrom(int src, java.util.List<Integer> topo, java.util.List<java.util.List<int[]>> w) {
    long[] dist = new long[topo.size()];
    java.util.Arrays.fill(dist, Long.MIN_VALUE);
    dist[src] = 0;
    for (int u : topo) {
        if (dist[u] == Long.MIN_VALUE) continue;
        for (int[] e : w.get(u)) dist[e[0]] = Math.max(dist[e[0]], dist[u] + e[1]);
    }
    return dist;
}
```

## Complexity
Both methods: **O(V + E)** time, O(V) space.

## Common mistakes
- **Reversing the edge direction** for prerequisites: "B needs A" is the edge A → B.
- **Forgetting that a cycle means no answer.**
- **Returning DFS finish order without reversing it.**

## Remember it
> **"No prerequisites first; remove them and repeat."**

## Mind map
```text
Topological sort (DAG only)
├── Kahn: in-degree 0 queue, decrement neighbours
│   └── order.size() < V → cycle
├── DFS: push on finish, reverse finish order
├── many valid orders possible
├── O(V + E)
└── uses: builds, courses, spreadsheets, DAG shortest/longest path
```

## Practice
Edges: 5→2, 5→0, 4→0, 4→1, 2→3, 3→1. Give one topological order with Kahn's algorithm (smallest index first among ready vertices).

**Solution**
```text
In-degree 0 at start: 4, 5 → take 4, then 5, then 0 and 2 ... → 4 5 0 2 3 1
```

## Connects to
- Before: [Depth-First Search](assets/dfs.md)
- Next: [Shortest Path (Unweighted)](assets/shortest_path_unweighted.md)
- Bridge to [Dynamic Programming](assets/dynamic_programming.md): DP on a DAG follows topological order

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
