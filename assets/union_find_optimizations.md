# Union by Rank & Path Compression

> **In one line:** union by rank (or size) keeps union-find trees shallow and path compression flattens them during find; together each operation costs almost O(1), namely O(α(n)).

**Module 2 · Disjoint sets** · ⏱ 10 min · After: Disjoint Sets (Union-Find)

## Why it matters
Plain quick union can degrade to O(n) per find. Two small tweaks make union-find one of the fastest data structures known: effectively constant time for any realistic n.

## Optimisation 1: union by size (or rank)
Attach the **smaller** tree under the **larger** tree's root. Tree height then stays ≤ log₂ n, because a node's depth only grows when its tree at least doubles in size.

- **By size:** track the number of nodes in each tree.
- **By rank:** track an upper bound on height; link lower rank under higher rank, and increase rank only on ties.
- **By height:** like rank but exact; harder to maintain with path compression, so rank is used instead.

## Optimisation 2: path compression
During `find`, make every node on the path point **directly to the root**.
```text
before find(4):  0 ← 1 ← 2 ← 4        after:   0
                                             /  |  \
                                            1   2   4
```

## The optimised structure
```java
class UnionFind {
    private final int[] parent, rank;
    private int components;

    UnionFind(int n) {
        parent = new int[n];
        rank = new int[n];
        components = n;
        for (int i = 0; i < n; i++) parent[i] = i;
    }

    int find(int x) {                         // path compression (recursive)
        if (parent[x] != x) parent[x] = find(parent[x]);
        return parent[x];
    }

    boolean union(int x, int y) {             // union by rank
        int rx = find(x), ry = find(y);
        if (rx == ry) return false;           // already together
        if (rank[rx] < rank[ry]) { int t = rx; rx = ry; ry = t; }
        parent[ry] = rx;                      // attach lower rank under higher
        if (rank[rx] == rank[ry]) rank[rx]++;
        components--;
        return true;
    }

    boolean connected(int x, int y) { return find(x) == find(y); }
    int components() { return components; }
}
```

Iterative find with **path halving** (no recursion, avoids stack overflow on huge inputs):
```java
int findIter(int[] parent, int x) {
    while (parent[x] != x) {
        parent[x] = parent[parent[x]];        // point to grandparent
        x = parent[x];
    }
    return x;
}
```

## Complexity summary
| Version | union | find |
|---|---|---|
| Quick find | O(n) | O(1) |
| Quick union | O(n) worst | O(n) worst |
| Union by rank/size | O(log n) | O(log n) |
| Path compression only | amortized O(log n) | amortized O(log n) |
| **Rank + path compression** | **O(α(n))** amortized | **O(α(n))** amortized |

α(n) is the **inverse Ackermann function**: α(n) ≤ 4 for any n you could ever store (even 2^65536). In practice: constant.

## Example: number of islands (grid → union-find)
```java
static int islands(char[][] g) {
    int rows = g.length, cols = g[0].length, water = 0;
    UnionFind uf = new UnionFind(rows * cols);
    for (int r = 0; r < rows; r++)
        for (int c = 0; c < cols; c++) {
            if (g[r][c] == '0') { water++; continue; }
            if (r + 1 < rows && g[r + 1][c] == '1') uf.union(r * cols + c, (r + 1) * cols + c);
            if (c + 1 < cols && g[r][c + 1] == '1') uf.union(r * cols + c, r * cols + c + 1);
        }
    return uf.components() - water;           // water cells were counted as components
}
```

## Example: accounts merge / equations
"a == b, b == c, a != c" is unsatisfiable: union all `==` pairs first, then check every `!=` pair with `connected`.

## Common mistakes
- **Incrementing rank on every union** instead of only when ranks are equal.
- **Recursive find on 10⁶ chained nodes** before compression can overflow the stack; use path halving.

## Remember it
> **"Small tree under big tree; everyone points to the boss."**

## Mind map
```text
Union-find optimisations
├── union by size / rank → height ≤ log n
├── path compression → flatten during find
│   └── variants: full (recursive), halving (iterative)
├── together → O(α(n)) ≈ O(1) amortized
└── uses: islands, Kruskal, equation satisfiability, accounts merge
```

## Practice
With union by size, what is the maximum height of a tree containing 16 elements?

**Solution**
```text
log₂ 16 = 4. A node's depth increases only when its tree at least doubles.
```

## Connects to
- Before: [Disjoint Sets (Union-Find)](assets/disjoint_sets.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 7 and 8, Priority Queues and Heaps; Disjoint Sets ADT.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
