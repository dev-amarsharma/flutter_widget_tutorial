# Breadth-First Search

> **In one line:** breadth-first search explores a graph level by level from a source using a queue, visiting each vertex once in O(V + E); in unweighted graphs it finds shortest paths.

**Module 2 · Traversals** · ⏱ 12 min · After: Graph Representation

## Why it matters
BFS answers "what is the fewest number of steps?": degrees of separation, shortest moves in a puzzle, nearest exit in a maze, web crawling by depth.

## How it works
1. Put the source in a queue and mark it visited.
2. Repeatedly dequeue a vertex and enqueue all **unvisited** neighbours (marking them visited when enqueued).

```text
Graph: 0–1, 0–2, 1–3, 2–3, 3–4       BFS from 0
level 0: 0
level 1: 1 2
level 2: 3
level 3: 4
```

## Implementation
```java
static java.util.List<Integer> bfs(java.util.List<java.util.List<Integer>> adj, int src) {
    boolean[] visited = new boolean[adj.size()];
    java.util.List<Integer> order = new java.util.ArrayList<>();
    java.util.Queue<Integer> q = new java.util.ArrayDeque<>();
    visited[src] = true;                     // mark when ENQUEUED, not when dequeued
    q.offer(src);
    while (!q.isEmpty()) {
        int u = q.poll();
        order.add(u);
        for (int v : adj.get(u)) {
            if (!visited[v]) {
                visited[v] = true;
                q.offer(v);
            }
        }
    }
    return order;
}
```

## Distances and paths
```java
static int[] bfsDistances(java.util.List<java.util.List<Integer>> adj, int src, int[] parent) {
    int[] dist = new int[adj.size()];
    java.util.Arrays.fill(dist, -1);
    java.util.Arrays.fill(parent, -1);
    java.util.Queue<Integer> q = new java.util.ArrayDeque<>();
    dist[src] = 0;
    q.offer(src);
    while (!q.isEmpty()) {
        int u = q.poll();
        for (int v : adj.get(u)) {
            if (dist[v] == -1) {
                dist[v] = dist[u] + 1;
                parent[v] = u;
                q.offer(v);
            }
        }
    }
    return dist;
}

static java.util.List<Integer> path(int[] parent, int target) {
    java.util.LinkedList<Integer> p = new java.util.LinkedList<>();
    for (int v = target; v != -1; v = parent[v]) p.addFirst(v);
    return p;
}
```

## All components
```java
static int components(java.util.List<java.util.List<Integer>> adj) {
    boolean[] seen = new boolean[adj.size()];
    int count = 0;
    for (int s = 0; s < adj.size(); s++) {
        if (seen[s]) continue;
        count++;
        java.util.Queue<Integer> q = new java.util.ArrayDeque<>(java.util.List.of(s));
        seen[s] = true;
        while (!q.isEmpty()) for (int v : adj.get(q.poll())) if (!seen[v]) { seen[v] = true; q.offer(v); }
    }
    return count;
}
```

## BFS on a grid
```java
static int shortestInGrid(char[][] g, int sr, int sc, int tr, int tc) {
    int R = g.length, C = g[0].length;
    int[][] dist = new int[R][C];
    for (int[] row : dist) java.util.Arrays.fill(row, -1);
    int[][] dirs = { {1, 0}, {-1, 0}, {0, 1}, {0, -1} };
    java.util.Queue<int[]> q = new java.util.ArrayDeque<>();
    q.offer(new int[] {sr, sc});
    dist[sr][sc] = 0;
    while (!q.isEmpty()) {
        int[] cur = q.poll();
        if (cur[0] == tr && cur[1] == tc) return dist[tr][tc];
        for (int[] d : dirs) {
            int r = cur[0] + d[0], c = cur[1] + d[1];
            if (r >= 0 && c >= 0 && r < R && c < C && g[r][c] != '#' && dist[r][c] == -1) {
                dist[r][c] = dist[cur[0]][cur[1]] + 1;
                q.offer(new int[] {r, c});
            }
        }
    }
    return -1;
}
```

## Complexity
| | Adjacency list | Matrix |
|---|---|---|
| Time | O(V + E) | O(V²) |
| Space | O(V) (queue + visited) | O(V) |

## Uses
- Shortest path in **unweighted** graphs
- Connected components, bipartite check (2-colouring)
- Level-order traversal of trees
- Web crawlers, peer-to-peer search, garbage collection (mark phase)
- Multi-source BFS (rotting oranges, distance to nearest gate)

## Common mistakes
- **Marking visited when dequeuing:** a vertex can be enqueued many times → wrong distances, extra work.
- **Using BFS for weighted shortest paths.** Use Dijkstra.

## Remember it
> **"Queue it, mark it, ripple outwards."**

## Mind map
```text
BFS
├── queue + visited (mark on enqueue)
├── level by level → shortest path (unweighted)
├── dist[] and parent[] → rebuild paths
├── loop over all vertices → components
├── grids: 4 directions, walls
└── O(V + E) with lists
```

## Practice
How would you check if a graph is bipartite with BFS?

**Solution**
```java
static boolean bipartite(java.util.List<java.util.List<Integer>> adj) {
    int[] color = new int[adj.size()];                 // 0 = none, 1 / -1 = sides
    for (int s = 0; s < adj.size(); s++) {
        if (color[s] != 0) continue;
        color[s] = 1;
        java.util.Queue<Integer> q = new java.util.ArrayDeque<>(java.util.List.of(s));
        while (!q.isEmpty()) {
            int u = q.poll();
            for (int v : adj.get(u)) {
                if (color[v] == 0) { color[v] = -color[u]; q.offer(v); }
                else if (color[v] == color[u]) return false;   // same side → odd cycle
            }
        }
    }
    return true;
}
```

## Connects to
- Before: [Graph Representation](assets/graph_representation.md)
- Next: [Depth-First Search](assets/dfs.md)
- Bridge to [Queue ADT](assets/queue_basics.md): BFS uses a queue
- Bridge to [Tree Traversals](assets/tree_traversals.md): Level order = BFS on a tree

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
