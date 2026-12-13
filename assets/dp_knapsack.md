# Knapsack & Coin Change

> **In one line:** knapsack-style DP chooses items under a capacity: 0/1 knapsack, unbounded knapsack, subset sum and partition all fill a table indexed by item and remaining capacity in O(n·W).

**Module 4 · Dynamic programming** · ⏱ 15 min · After: DP on Sequences (LIS, LCS, Edit Distance)

## Why it matters
Budget allocation, cargo loading, cutting stock and portfolio selection are knapsack problems. The same table solves subset sum, partition and target-sum questions.

## 0/1 knapsack
Each item can be taken once. `dp[i][w]` = best value using the first i items with capacity w.
```text
dp[i][w] = max( dp[i−1][w],                       // skip item i
                dp[i−1][w − wt[i]] + val[i] )     // take it (if it fits)
```
```java
static int knapsack01(int[] wt, int[] val, int W) {
    int[] dp = new int[W + 1];                      // 1D rolling array
    for (int i = 0; i < wt.length; i++)
        for (int w = W; w >= wt[i]; w--)            // backwards: each item used once
            dp[w] = Math.max(dp[w], dp[w - wt[i]] + val[i]);
    return dp[W];
}
// wt {10, 20, 30}, val {60, 100, 120}, W 50 → 220
```

## Unbounded knapsack (unlimited copies)
Same, but iterate capacity **forwards** so an item can be reused.
```java
static int knapsackUnbounded(int[] wt, int[] val, int W) {
    int[] dp = new int[W + 1];
    for (int i = 0; i < wt.length; i++)
        for (int w = wt[i]; w <= W; w++)
            dp[w] = Math.max(dp[w], dp[w - wt[i]] + val[i]);
    return dp[W];
}
```
Rod cutting is the unbounded knapsack with piece lengths as weights.

## Subset sum and partition
```java
static boolean subsetSum(int[] a, int target) {
    boolean[] dp = new boolean[target + 1];
    dp[0] = true;
    for (int x : a)
        for (int s = target; s >= x; s--) dp[s] |= dp[s - x];
    return dp[target];
}

static boolean canPartition(int[] a) {               // two subsets with equal sums
    int sum = java.util.Arrays.stream(a).sum();
    return sum % 2 == 0 && subsetSum(a, sum / 2);
}
// canPartition({1, 5, 11, 5}) → true ({11} vs {1, 5, 5})
```

## Recovering the chosen items
Keep the 2D table, then walk back: if `dp[i][w] != dp[i−1][w]`, item i was taken.
```java
static java.util.List<Integer> knapsackItems(int[] wt, int[] val, int W) {
    int n = wt.length;
    int[][] dp = new int[n + 1][W + 1];
    for (int i = 1; i <= n; i++)
        for (int w = 0; w <= W; w++) {
            dp[i][w] = dp[i - 1][w];
            if (wt[i - 1] <= w) dp[i][w] = Math.max(dp[i][w], dp[i - 1][w - wt[i - 1]] + val[i - 1]);
        }
    java.util.List<Integer> items = new java.util.ArrayList<>();
    for (int i = n, w = W; i > 0; i--)
        if (dp[i][w] != dp[i - 1][w]) { items.add(i - 1); w -= wt[i - 1]; }
    return items;
}
// → [2, 1] (items 20 and 30)
```

## Complexity: pseudo-polynomial
O(n·W) looks polynomial, but W is a **number**, encoded in log W bits. Doubling the number of bits squares W. That's why 0/1 knapsack is **NP-hard** even though this DP is fast for small capacities.

## Variants
| Variant | Change |
|---|---|
| 0/1 | Capacity loop backwards |
| Unbounded | Capacity loop forwards |
| Bounded (k copies) | Binary splitting into 1, 2, 4… copies |
| Subset sum | boolean table |
| Count subsets with sum | `dp[s] += dp[s − x]` |
| Target sum (±) | Reduce to subset sum: (total + target) / 2 |
| Min difference partition | Largest reachable s ≤ total/2 |

## Common mistakes
- **Forward loop in 0/1 knapsack** → items reused (silently becomes unbounded).
- **Huge W** (e.g. 10⁹) → table too large; use value-indexed DP or meet-in-the-middle.

## Remember it
> **"Backwards for once, forwards for forever."**

## Mind map
```text
Knapsack DP
├── 0/1: dp[w] = max(dp[w], dp[w−wt]+val), w descending
├── unbounded: w ascending (rod cutting, coin change)
├── subset sum / partition / count subsets: boolean / count tables
├── recover items by walking the 2D table back
└── O(nW) pseudo-polynomial; knapsack is NP-hard
```

## Practice
Can {3, 34, 4, 12, 5, 2} make sum 9?

**Solution**
```text
Yes: 4 + 5 (or 3 + 4 + 2). subsetSum returns true.
```

## Connects to
- Before: [DP on Sequences (LIS, LCS, Edit Distance)](assets/dp_sequences.md)
- Next: [DP on Grids & Matrix Chains](assets/dp_grids_matrices.md)
- Bridge to [Complexity Classes (P, NP)](assets/complexity_classes.md): 0/1 knapsack is NP-hard, DP is pseudo-polynomial

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
