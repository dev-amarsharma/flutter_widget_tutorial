# Disjoint Sets (Union-Find)

> **In one line:** a disjoint-set (union-find) structure keeps elements in non-overlapping groups and answers 'are x and y in the same group?' with two operations, find and union.

**Module 2 · Disjoint sets** · ⏱ 12 min · After: Heap Problems

## Why it matters
Union-find is the engine behind Kruskal's minimum spanning tree, detecting cycles in undirected graphs, counting connected components (friends networks, islands), and image segmentation.

## Equivalence relations
A relation R is an **equivalence relation** when it is:
- **Reflexive:** a R a
- **Symmetric:** a R b ⇒ b R a
- **Transitive:** a R b and b R c ⇒ a R c

"Is connected to" and "is in the same group as" are equivalence relations. They split elements into **equivalence classes**: disjoint sets.

## Disjoint Sets ADT
| Operation | Meaning |
|---|---|
| `makeSet(x)` | Put x in its own set |
| `find(x)` | Return the representative (root) of x's set |
| `union(x, y)` | Merge the sets containing x and y |

Two elements are in the same set ⇔ `find(x) == find(y)`.

## Representation: a forest in an array
Each set is a tree; `parent[i]` points up; a root points to itself.
```text
parent: [0, 0, 1, 3, 3]
sets:   {0, 1, 2} (root 0)   {3, 4} (root 3)
        0        3
        |        |
        1        4
        |
        2
```

## Implementation 1: quick find (slow union)
Store the set id directly: `find` is O(1), but `union` must relabel every member: **O(n)**.
```java
class QuickFind {
    private final int[] id;
    QuickFind(int n) { id = new int[n]; for (int i = 0; i < n; i++) id[i] = i; }
    int find(int x) { return id[x]; }
    void union(int x, int y) {
        int a = id[x], b = id[y];
        if (a == b) return;
        for (int i = 0; i < id.length; i++) if (id[i] == a) id[i] = b;
    }
}
```

## Implementation 2: quick union (slow find)
Link roots: `union` is cheap but trees can become tall chains: `find` is **O(n)** worst case.
```java
class QuickUnion {
    private final int[] parent;
    QuickUnion(int n) { parent = new int[n]; for (int i = 0; i < n; i++) parent[i] = i; }
    int find(int x) {
        while (parent[x] != x) x = parent[x];
        return x;
    }
    void union(int x, int y) { parent[find(x)] = find(y); }
    boolean connected(int x, int y) { return find(x) == find(y); }
}
```
The next lesson adds **union by rank** and **path compression** to make both nearly O(1).

## Example: count friend groups
```java
static int countGroups(int n, int[][] friendships) {
    QuickUnion uf = new QuickUnion(n);
    int groups = n;
    for (int[] f : friendships) {
        if (!uf.connected(f[0], f[1])) {
            uf.union(f[0], f[1]);
            groups--;                     // two groups became one
        }
    }
    return groups;
}
// n = 5, {{0,1},{1,2},{3,4}} → 2
```

## Example: cycle detection in an undirected graph
If an edge connects two vertices already in the same set, adding it creates a cycle.
```java
static boolean hasCycle(int n, int[][] edges) {
    QuickUnion uf = new QuickUnion(n);
    for (int[] e : edges) {
        if (uf.connected(e[0], e[1])) return true;
        uf.union(e[0], e[1]);
    }
    return false;
}
```

## Applications
- Kruskal's minimum spanning tree
- Connected components / number of islands / friend circles
- Cycle detection in undirected graphs
- Percolation, maze generation, image segmentation
- Checking equivalence of finite-state automata

## Common mistakes
- **Linking x to y instead of root to root:** `parent[x] = y` can break other members' paths. Always link `find(x)` to `find(y)`.
- **Using union-find for directed graphs.** It models undirected connectivity only.

## Remember it
> **"Find the boss, then merge the bosses."**

## Mind map
```text
Disjoint sets (union-find)
├── equivalence: reflexive, symmetric, transitive → classes
├── ops: makeSet, find (representative), union
├── forest: parent[] array, root points to itself
├── quick find: find O(1), union O(n)
├── quick union: union cheap, find O(n) worst
└── uses: Kruskal, components, cycle detection, percolation
```

## Practice
After `union(0,1)`, `union(2,3)`, `union(1,3)` with quick union, are 0 and 2 connected?

**Solution**
```text
Yes. Roots: 0→1, 2→3, then find(1)=1 is linked to find(3)=3. 0 → 1 → 3 and 2 → 3.
```

## Connects to
- Before: [Heap Problems](assets/heap_problems.md)
- Next: [Union by Rank & Path Compression](assets/union_find_optimizations.md)
- Bridge to [Minimum Spanning Trees](assets/minimum_spanning_tree.md): Kruskal joins sets

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 7 and 8, Priority Queues and Heaps; Disjoint Sets ADT.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
