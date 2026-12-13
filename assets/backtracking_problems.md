# Backtracking Problems

> **In one line:** N-Queens, subset sum, word search and the rat-in-a-maze all follow the same choose-explore-undo template with problem-specific pruning.

**Module 2 · Backtracking** · ⏱ 15 min · After: Backtracking

## Why it matters
Practising a few classic backtracking problems makes the pattern automatic. The only things that change are **what a choice is** and **when to prune**.

## 1. N-Queens
Place n queens on an n×n board so that no two attack each other.
```java
static int solveNQueens(int n) {
    return place(0, n, new boolean[n], new boolean[2 * n], new boolean[2 * n]);
}

static int place(int row, int n, boolean[] cols, boolean[] diag, boolean[] anti) {
    if (row == n) return 1;                         // all queens placed
    int count = 0;
    for (int c = 0; c < n; c++) {
        int d = row - c + n, a = row + c;           // diagonal ids
        if (cols[c] || diag[d] || anti[a]) continue; // prune: attacked
        cols[c] = diag[d] = anti[a] = true;         // choose
        count += place(row + 1, n, cols, diag, anti);
        cols[c] = diag[d] = anti[a] = false;        // un-choose
    }
    return count;
}
// solveNQueens(8) → 92
```
Boolean arrays make each "is it attacked?" check O(1).

## 2. Subset sum (does any subset add to target?)
```java
static boolean subsetSum(int[] a, int i, int target) {
    if (target == 0) return true;
    if (i == a.length || target < 0) return false;   // prune (positive numbers)
    return subsetSum(a, i + 1, target - a[i])        // take a[i]
        || subsetSum(a, i + 1, target);              // skip a[i]
}
```
Worst case O(2ⁿ). Dynamic programming later gives O(n·target).

## 3. Word search in a grid
```java
static boolean exist(char[][] g, String word) {
    for (int r = 0; r < g.length; r++)
        for (int c = 0; c < g[0].length; c++)
            if (dfs(g, word, 0, r, c)) return true;
    return false;
}

static boolean dfs(char[][] g, String w, int k, int r, int c) {
    if (k == w.length()) return true;
    if (r < 0 || c < 0 || r >= g.length || c >= g[0].length || g[r][c] != w.charAt(k))
        return false;                               // prune
    char saved = g[r][c];
    g[r][c] = '#';                                  // mark visited (choose)
    boolean found = dfs(g, w, k + 1, r + 1, c) || dfs(g, w, k + 1, r - 1, c)
                 || dfs(g, w, k + 1, r, c + 1) || dfs(g, w, k + 1, r, c - 1);
    g[r][c] = saved;                                // restore (un-choose)
    return found;
}
```

## 4. Connected cells (flood fill / largest region)
Count the largest group of 1s connected horizontally, vertically or diagonally.
```java
static int largestRegion(int[][] m) {
    int best = 0;
    for (int r = 0; r < m.length; r++)
        for (int c = 0; c < m[0].length; c++)
            if (m[r][c] == 1) best = Math.max(best, fill(m, r, c));
    return best;
}

static int fill(int[][] m, int r, int c) {
    if (r < 0 || c < 0 || r >= m.length || c >= m[0].length || m[r][c] != 1) return 0;
    m[r][c] = 2;                                    // visited
    int size = 1;
    for (int dr = -1; dr <= 1; dr++)
        for (int dc = -1; dc <= 1; dc++)
            if (dr != 0 || dc != 0) size += fill(m, r + dr, c + dc);
    return size;
}
```

## 5. Combination sum (reuse allowed)
```java
static void combos(int[] cand, int start, int remain, java.util.List<Integer> cur,
                   java.util.List<java.util.List<Integer>> out) {
    if (remain == 0) { out.add(new java.util.ArrayList<>(cur)); return; }
    for (int i = start; i < cand.length; i++) {
        if (cand[i] > remain) continue;             // prune
        cur.add(cand[i]);
        combos(cand, i, remain - cand[i], cur, out); // i, not i+1: reuse allowed
        cur.remove(cur.size() - 1);
    }
}
```

## Pruning checklist
| Signal | Prune |
|---|---|
| Out of bounds / visited | Return immediately |
| Partial sum exceeds target | Stop this branch (sort input to stop the loop early) |
| Constraint already broken | Skip the choice before recursing |
| Duplicate inputs | Sort, then skip `a[i] == a[i-1]` at the same depth |

## Common mistakes
- **Forgetting to restore the grid cell** after DFS; later starts see a corrupted board.
- **Using `i + 1` vs `i` incorrectly** in combination problems (no reuse vs reuse).

## Remember it
> **"Mark, recurse, unmark."** Every visited cell or used item must be released on the way back.

## Mind map
```text
Backtracking problems
├── N-Queens: cols + 2 diagonal arrays → O(1) checks
├── Subset sum: take / skip, prune target < 0
├── Word search: mark '#', 4 directions, restore
├── Flood fill: count connected cells (8 directions)
└── Combination sum: start index controls reuse
```

## Practice
How many solutions does 4-Queens have? Trace the first one found.

**Solution**
```text
2 solutions. First found (row → column): 0→1, 1→3, 2→0, 3→2
. Q . .
. . . Q
Q . . .
. . Q .
```

## Connects to
- Before: [Backtracking](assets/backtracking.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 2, Recursion and Backtracking.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
