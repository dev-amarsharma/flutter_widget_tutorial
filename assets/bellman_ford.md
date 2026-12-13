# Bellman-Ford & Floyd-Warshall

> **In one line:** Bellman-Ford relaxes every edge V − 1 times to handle negative weights and detect negative cycles in O(VE); Floyd-Warshall finds all-pairs shortest paths in O(V³) with DP.

**Module 3 · Optimisation** · ⏱ 14 min · After: Dijkstra's Algorithm

## Why it matters
Currency arbitrage, some routing protocols (RIP) and problems with rebates or penalties have negative edges. Bellman-Ford handles them and tells you when "shortest" is meaningless because of a negative cycle.

## Bellman-Ford
A shortest simple path has at most V − 1 edges. Relaxing **all** edges V − 1 times propagates correct distances along any such path.
```java
static long[] bellmanFord(int n, int[][] edges, int src) {      // edges: {u, v, w}
    long INF = Long.MAX_VALUE / 4;
    long[] dist = new long[n];
    java.util.Arrays.fill(dist, INF);
    dist[src] = 0;
    for (int i = 1; i < n; i++) {                               // V - 1 rounds
        boolean changed = false;
        for (int[] e : edges) {
            if (dist[e[0]] != INF && dist[e[0]] + e[2] < dist[e[1]]) {
                dist[e[1]] = dist[e[0]] + e[2];
                changed = true;
            }
        }
        if (!changed) break;                                    // early exit
    }
    for (int[] e : edges)                                       // V-th round: still improving?
        if (dist[e[0]] != INF && dist[e[0]] + e[2] < dist[e[1]])
            throw new IllegalStateException("Negative cycle reachable from source");
    return dist;
}
```
**Time O(VE)**, space O(V).

## Negative cycles
A cycle whose total weight is negative lets you loop forever, decreasing the cost each time. Bellman-Ford detects one reachable from the source with the extra V-th pass.

**Arbitrage:** with exchange rates r, use weights `-log(r)`. A negative cycle means converting around the cycle multiplies your money.

## SPFA (queue optimisation)
Only re-relax edges of vertices whose distance changed. Often much faster in practice, same O(VE) worst case.

## Floyd-Warshall: all pairs
`dist[i][j]` using only intermediate vertices from `{0..k}`:
```text
dist[i][j] = min(dist[i][j], dist[i][k] + dist[k][j])
```
```java
static long[][] floydWarshall(long[][] w) {         // w[i][j] = weight or INF, w[i][i] = 0
    int n = w.length;
    long INF = Long.MAX_VALUE / 4;
    long[][] d = new long[n][];
    for (int i = 0; i < n; i++) d[i] = w[i].clone();
    for (int k = 0; k < n; k++)                     // k MUST be the outer loop
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                if (d[i][k] < INF && d[k][j] < INF && d[i][k] + d[k][j] < d[i][j])
                    d[i][j] = d[i][k] + d[k][j];
    return d;                                       // d[i][i] < 0 → i is on a negative cycle
}
```
**O(V³) time, O(V²) space.** Works with negative edges (no negative cycles).

## Which algorithm?
| Situation | Use | Time |
|---|---|---|
| Unweighted | BFS | O(V + E) |
| Non-negative weights, one source | Dijkstra | O((V + E) log V) |
| Negative weights, one source | Bellman-Ford | O(VE) |
| DAG | Topological relaxation | O(V + E) |
| All pairs, small dense graph (V ≤ ~500) | Floyd-Warshall | O(V³) |
| All pairs, sparse, negative edges | Johnson (Bellman-Ford + V × Dijkstra) | O(VE log V) |

## Common mistakes
- **Putting k as the inner loop** in Floyd-Warshall: gives wrong answers.
- **Adding to INF** → overflow. Guard with `dist[u] != INF`, or use INF = MAX/4.
- **Assuming Bellman-Ford finds every negative cycle** in the graph: only those reachable from the source.

## Remember it
> **"Bellman relaxes everything V − 1 times; Floyd tries every middle stop k."**

## Mind map
```text
Negative weights & all pairs
├── Bellman-Ford: relax all edges V-1 times, O(VE)
│   ├── V-th pass improves → negative cycle
│   └── SPFA: queue of changed vertices
├── Floyd-Warshall: DP over intermediate k, O(V³)
│   └── k outermost; d[i][i] < 0 → negative cycle
└── choose: BFS / Dijkstra / Bellman-Ford / DAG / Floyd / Johnson
```

## Practice
Edges: 0→1 (4), 0→2 (5), 1→2 (−3), 2→3 (2). Shortest distances from 0?

**Solution**
```text
dist[0]=0, dist[1]=4, dist[2]=min(5, 4−3)=1, dist[3]=1+2=3
```

## Connects to
- Before: [Dijkstra's Algorithm](assets/dijkstra.md)
- Next: [Minimum Spanning Trees](assets/minimum_spanning_tree.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
