# Shortest Path (Unweighted)

> **In one line:** in an unweighted graph every edge costs 1, so BFS from the source gives shortest distances; 0-1 BFS with a deque extends this to edge weights 0 and 1.

**Module 3 · Optimisation** · ⏱ 8 min · After: Topological Sort

## Why it matters
"Minimum number of moves / hops / transfers" problems are unweighted shortest paths. Using Dijkstra there is overkill; BFS is simpler and O(V + E).

## Shortest path problem variants
| Variant | Algorithm |
|---|---|
| Unweighted | **BFS** O(V + E) |
| Weights 0 or 1 | **0-1 BFS** with a deque, O(V + E) |
| Non-negative weights | Dijkstra O((V + E) log V) |
| Negative weights, no negative cycles | Bellman-Ford O(VE) |
| DAG (any weights) | Topological order O(V + E) |
| All pairs | Floyd-Warshall O(V³) |

## BFS shortest path
```java
static int[] shortest(java.util.List<java.util.List<Integer>> adj, int src) {
    int[] dist = new int[adj.size()];
    java.util.Arrays.fill(dist, -1);                 // -1 = unreachable
    java.util.Queue<Integer> q = new java.util.ArrayDeque<>();
    dist[src] = 0;
    q.offer(src);
    while (!q.isEmpty()) {
        int u = q.poll();
        for (int v : adj.get(u)) {
            if (dist[v] == -1) {                     // first time reached = shortest
                dist[v] = dist[u] + 1;
                q.offer(v);
            }
        }
    }
    return dist;
}
```
**Why correct?** BFS dequeues vertices in non-decreasing distance order. The first time v is reached, it is via a shortest path.

## Word ladder (implicit graph)
Transform "hit" into "cog" changing one letter at a time, each step a dictionary word.
```java
static int ladder(String begin, String end, java.util.Set<String> dict) {
    java.util.Queue<String> q = new java.util.ArrayDeque<>(java.util.List.of(begin));
    java.util.Set<String> seen = new java.util.HashSet<>(java.util.List.of(begin));
    for (int steps = 1; !q.isEmpty(); steps++) {
        for (int i = q.size(); i > 0; i--) {
            String w = q.poll();
            if (w.equals(end)) return steps;
            char[] cs = w.toCharArray();
            for (int p = 0; p < cs.length; p++) {
                char old = cs[p];
                for (char c = 'a'; c <= 'z'; c++) {
                    cs[p] = c;
                    String next = new String(cs);
                    if (dict.contains(next) && seen.add(next)) q.offer(next);
                }
                cs[p] = old;
            }
        }
    }
    return 0;
}
// hit → hot → dot → dog → cog : 5 words
```
The graph is never built; neighbours are generated on the fly.

## Multi-source BFS
Start with **all** sources in the queue at distance 0. Example: distance from every cell to the nearest gate, or minutes until all oranges rot.

## 0-1 BFS (weights 0 or 1)
Use a deque: push 0-weight neighbours to the **front**, 1-weight to the **back**.
```java
static int[] zeroOneBfs(java.util.List<java.util.List<int[]>> adj, int src) {   // int[]{to, w}
    int[] dist = new int[adj.size()];
    java.util.Arrays.fill(dist, Integer.MAX_VALUE);
    java.util.Deque<Integer> dq = new java.util.ArrayDeque<>();
    dist[src] = 0;
    dq.offerFirst(src);
    while (!dq.isEmpty()) {
        int u = dq.pollFirst();
        for (int[] e : adj.get(u)) {
            int v = e[0], w = e[1];
            if (dist[u] + w < dist[v]) {
                dist[v] = dist[u] + w;
                if (w == 0) dq.offerFirst(v); else dq.offerLast(v);
            }
        }
    }
    return dist;
}
```

## Common mistakes
- **Running DFS for shortest paths.** DFS finds *a* path, not the shortest.
- **Using BFS when edges have different positive weights.** Use Dijkstra.

## Remember it
> **"All edges equal? BFS is your GPS."**

## Mind map
```text
Unweighted shortest path
├── BFS: first visit = shortest, O(V + E)
├── implicit graphs: generate neighbours (word ladder, puzzles)
├── multi-source BFS: all sources start at 0
└── 0-1 BFS: deque, 0-edges to front, 1-edges to back
```

## Practice
A knight starts at (0, 0) on an 8×8 board. How would you find the minimum moves to (7, 7)?

**Solution**
```text
BFS over squares; each square has up to 8 knight-move neighbours. The answer is 6.
```

## Connects to
- Before: [Topological Sort](assets/topological_sort.md)
- Next: [Dijkstra's Algorithm](assets/dijkstra.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
