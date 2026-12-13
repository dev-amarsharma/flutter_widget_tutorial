# Graph Terminology

> **In one line:** a graph is a set of vertices joined by edges; edges may be directed or undirected, weighted or unweighted, and graphs model networks of every kind.

**Module 1 · Graph basics** · ⏱ 10 min · Start here

## Why it matters
Road maps, social networks, the web, airline routes, task dependencies, circuits and recommendation engines are all graphs. Learn the vocabulary once and every graph algorithm reads naturally.

## Definition
A graph **G = (V, E)**: a set of **vertices** V and a set of **edges** E, each edge joining two vertices.
```text
Undirected                 Directed (digraph)
  A ─── B                    A ──→ B
  │   / │                    ↑   ↙ │
  │  /  │                    │  ↙  ↓
  C ─── D                    C ←── D
```

## Glossary
| Term | Meaning |
|---|---|
| Directed edge | (u, v) ≠ (v, u); has a direction u → v |
| Undirected edge | {u, v}; both directions |
| Weighted graph | Each edge has a cost / distance |
| Adjacent | u and v are joined by an edge |
| Degree | Number of edges at a vertex (in-degree / out-degree for digraphs) |
| Path | Sequence of vertices joined by edges |
| Simple path | No repeated vertices |
| Cycle | Path that starts and ends at the same vertex |
| Connected | Every pair of vertices has a path (undirected) |
| Strongly connected | Every pair has a path **both ways** (directed) |
| Acyclic | No cycles; a directed acyclic graph is a **DAG** |
| Self-loop / parallel edges | Edge to itself / several edges between the same pair |
| Tree | Connected acyclic undirected graph (V − 1 edges) |
| Forest | Set of trees |
| Spanning tree | Subgraph that is a tree containing all vertices |
| Bipartite | Vertices split into two sides; edges only go across |
| Dense / sparse | E close to V² / E close to V |
| Complete graph | Every pair adjacent: V(V − 1)/2 edges |

## Key counting facts
- Sum of degrees = 2E (handshake lemma) → the number of odd-degree vertices is even.
- A simple undirected graph has at most V(V − 1)/2 edges; a directed one at most V(V − 1).
- A tree has exactly V − 1 edges; adding any edge creates exactly one cycle.

## Applications
| Domain | Vertices | Edges |
|---|---|---|
| Maps | Intersections | Roads (weighted by distance) |
| Social networks | People | Friendships (undirected) / follows (directed) |
| Web | Pages | Links (directed) |
| Build systems | Tasks | "must run before" (DAG) |
| Networks | Routers | Cables (weighted by latency) |
| Games | Positions | Legal moves |

## A tiny graph in Java
```java
java.util.Map<String, java.util.List<String>> g = new java.util.HashMap<>();
g.computeIfAbsent("A", k -> new java.util.ArrayList<>()).add("B");
g.computeIfAbsent("B", k -> new java.util.ArrayList<>()).add("A");   // undirected: add both ways
g.computeIfAbsent("A", k -> new java.util.ArrayList<>()).add("C");
g.computeIfAbsent("C", k -> new java.util.ArrayList<>()).add("A");
System.out.println(g.get("A"));    // [B, C]
```

## Common mistakes
- **Adding only one direction** for undirected graphs.
- **Assuming connected.** Many algorithms must loop over all vertices to cover every component.
- **Mixing up weak and strong connectivity** for directed graphs.

## Remember it
> **"Vertices are things, edges are relationships."**

## Mind map
```text
Graph G = (V, E)
├── edges: directed / undirected, weighted / unweighted
├── vertex: degree (in / out)
├── paths, cycles, DAGs
├── connectivity: connected, strongly connected, components
├── special: tree (V-1 edges), bipartite, complete, dense vs sparse
└── uses: maps, social, web, dependencies, networks
```

## Practice
A simple undirected graph has degrees {3, 3, 2, 2, 2}. How many edges?

**Solution**
```text
Sum of degrees = 12 = 2E → E = 6.
```

## Connects to
- Next: [Graph Representation](assets/graph_representation.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 9, Graph Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
