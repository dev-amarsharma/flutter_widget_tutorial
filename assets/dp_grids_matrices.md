# DP on Grids & Matrix Chains

> **In one line:** grid and matrix DP fills a 2D table where each cell depends on neighbours (paths, minimum path sum, largest square) or on split points (matrix chain multiplication, Floyd-Warshall).

**Module 4 · Dynamic programming** · ⏱ 15 min · After: Knapsack & Coin Change

## Why it matters
Robot path planning, image processing, compiler optimisation of matrix expressions and all-pairs shortest paths are grid/interval DP.

## 1. Unique paths in a grid (with obstacles)
Move only right or down. `dp[r][c] = dp[r−1][c] + dp[r][c−1]`.
```java
static long uniquePaths(int[][] grid) {          // 1 = obstacle
    int R = grid.length, C = grid[0].length;
    long[] dp = new long[C];
    dp[0] = grid[0][0] == 0 ? 1 : 0;
    for (int r = 0; r < R; r++)
        for (int c = 0; c < C; c++) {
            if (grid[r][c] == 1) dp[c] = 0;
            else if (c > 0) dp[c] += dp[c - 1];  // dp[c] (from above) + left
        }
    return dp[C - 1];
}
// 3×3 grid with centre obstacle → 2
```

## 2. Minimum path sum
```java
static int minPathSum(int[][] g) {
    int R = g.length, C = g[0].length;
    int[][] dp = new int[R][C];
    for (int r = 0; r < R; r++)
        for (int c = 0; c < C; c++) {
            if (r == 0 && c == 0) dp[r][c] = g[0][0];
            else if (r == 0) dp[r][c] = dp[r][c - 1] + g[r][c];
            else if (c == 0) dp[r][c] = dp[r - 1][c] + g[r][c];
            else dp[r][c] = Math.min(dp[r - 1][c], dp[r][c - 1]) + g[r][c];
        }
    return dp[R - 1][C - 1];
}
// {{1,3,1},{1,5,1},{4,2,1}} → 7
```

## 3. Largest square of 1s
`dp[r][c]` = side of the largest all-1 square with bottom-right corner (r, c).
```java
static int largestSquare(char[][] m) {
    int R = m.length, C = m[0].length, best = 0;
    int[][] dp = new int[R + 1][C + 1];
    for (int r = 1; r <= R; r++)
        for (int c = 1; c <= C; c++)
            if (m[r - 1][c - 1] == '1') {
                dp[r][c] = 1 + Math.min(dp[r - 1][c - 1], Math.min(dp[r - 1][c], dp[r][c - 1]));
                best = Math.max(best, dp[r][c]);
            }
    return best * best;                           // area
}
```

## 4. Matrix chain multiplication (interval DP)
Matrices A1..An with dimensions p[0]×p[1], p[1]×p[2], …. Choose the parenthesisation that minimises scalar multiplications.
```text
cost[i][j] = min over k in [i, j) of cost[i][k] + cost[k+1][j] + p[i−1]·p[k]·p[j]
```
```java
static int matrixChain(int[] p) {
    int n = p.length - 1;                          // number of matrices
    int[][] cost = new int[n + 1][n + 1];
    for (int len = 2; len <= n; len++)             // fill by chain length
        for (int i = 1; i + len - 1 <= n; i++) {
            int j = i + len - 1;
            cost[i][j] = Integer.MAX_VALUE;
            for (int k = i; k < j; k++)
                cost[i][j] = Math.min(cost[i][j],
                        cost[i][k] + cost[k + 1][j] + p[i - 1] * p[k] * p[j]);
        }
    return cost[1][n];
}
// p {10, 30, 5, 60} → 4500  ((A1·A2)·A3)
```
O(n³) time, O(n²) space. The same "best split point" pattern solves optimal BST, burst balloons and polygon triangulation.

## 5. Floyd-Warshall: all-pairs shortest paths
`d[i][j]` improves by allowing vertex k as an intermediate stop.
```java
static final int INF = Integer.MAX_VALUE / 2;

static int[][] floydWarshall(int[][] w) {          // w[i][j] = INF if no edge
    int n = w.length;
    int[][] d = new int[n][];
    for (int i = 0; i < n; i++) d[i] = w[i].clone();
    for (int k = 0; k < n; k++)                     // k MUST be the outer loop
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                if (d[i][k] + d[k][j] < d[i][j]) d[i][j] = d[i][k] + d[k][j];
    return d;
}
```
O(V³); handles negative edges, and a negative `d[i][i]` reveals a negative cycle.

## Patterns
| Pattern | Dependency | Examples |
|---|---|---|
| Grid | up / left / diagonal | Paths, min path sum, largest square, LCS |
| Interval | all split points k | Matrix chain, burst balloons, palindrome partition |
| Intermediate vertex | k outer loop | Floyd-Warshall, transitive closure |

## Common mistakes
- **Wrong fill order in interval DP**: iterate by **length**, not by i.
- **Floyd-Warshall with k as an inner loop** gives wrong answers.
- **INF + INF overflow**: use `MAX_VALUE / 2` as infinity.

## Remember it
> **"Grids look back, intervals look inside, Floyd looks through k."**

## Mind map
```text
Grid & matrix DP
├── grid paths: up + left (obstacles → 0)
├── min path sum, largest square (min of 3 neighbours + 1)
├── interval DP: matrix chain, fill by length, O(n³)
├── Floyd-Warshall: k outer, O(V³), negative cycle check
└── pitfalls: fill order, INF overflow
```

## Practice
How many unique paths are there in an empty 3 × 3 grid (right/down moves)?

**Solution**
```text
C(4, 2) = 6
```

## Connects to
- Before: [Knapsack & Coin Change](assets/dp_knapsack.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
