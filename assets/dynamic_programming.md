# Dynamic Programming

> **In one line:** dynamic programming solves problems with overlapping subproblems and optimal substructure by storing each subproblem's answer once, either top-down (memoization) or bottom-up (tabulation).

**Module 4 · Dynamic programming** · ⏱ 14 min · After: Divide & Conquer Problems

## Why it matters
DP turns exponential brute force into polynomial time. It powers diff tools, spell checkers, DNA alignment, route planning, resource allocation and countless interview questions.

## The two properties
- **Optimal substructure:** the best answer is built from best answers to smaller subproblems.
- **Overlapping subproblems:** the same subproblems recur many times.

## Top-down (memoization)
Write the recursion, cache results.
```java
static long fibMemo(int n, long[] memo) {
    if (n < 2) return n;
    if (memo[n] != 0) return memo[n];
    return memo[n] = fibMemo(n - 1, memo) + fibMemo(n - 2, memo);
}
// fibMemo(50, new long[51]) → 12586269025
```

## Bottom-up (tabulation)
Fill a table from the smallest subproblems up.
```java
static long fibTab(int n) {
    if (n < 2) return n;
    long[] dp = new long[n + 1];
    dp[1] = 1;
    for (int i = 2; i <= n; i++) dp[i] = dp[i - 1] + dp[i - 2];
    return dp[n];
}
```
Only the previous two values are needed, so space can drop to O(1).

| | Memoization | Tabulation |
|---|---|---|
| Style | Recursive | Iterative |
| Computes | Only needed states | All states |
| Risk | Stack overflow for deep recursion | Must find a valid fill order |
| Space optimisation | Hard | Easy (rolling arrays) |

## The 5-step DP recipe
1. **State:** what does `dp[i]` (or `dp[i][j]`) mean?
2. **Transition:** how is a state built from smaller ones?
3. **Base cases.**
4. **Order:** fill so dependencies are ready.
5. **Answer:** which cell holds the result?

## Example: coin change (minimum coins)
State `dp[x]` = fewest coins to make amount x.
```java
static int minCoins(int[] coins, int amount) {
    int[] dp = new int[amount + 1];
    java.util.Arrays.fill(dp, Integer.MAX_VALUE);
    dp[0] = 0;
    for (int x = 1; x <= amount; x++)
        for (int c : coins)
            if (c <= x && dp[x - c] != Integer.MAX_VALUE)
                dp[x] = Math.min(dp[x], dp[x - c] + 1);
    return dp[amount] == Integer.MAX_VALUE ? -1 : dp[amount];
}
// coins {1, 3, 4}, amount 6 → 2 (3 + 3), where greedy gave 3
```

## Example: number of ways (climbing stairs / coin combinations)
```java
static long countWays(int[] coins, int amount) {   // combinations, order doesn't matter
    long[] dp = new long[amount + 1];
    dp[0] = 1;
    for (int c : coins)                            // coins outer → each combination once
        for (int x = c; x <= amount; x++) dp[x] += dp[x - c];
    return dp[amount];
}
// coins {1, 2, 5}, amount 5 → 4
```
Swapping the loops counts **permutations** (ordered sequences) instead.

## Complexity of DP
`time = number of states × work per state`. Coin change: amount × coins.

## Reconstructing the solution
Store the choice made at each state (or re-derive it by checking which transition produced the optimum) and walk back from the answer.

## Common mistakes
- **Fuzzy state definition**: write it in one sentence before coding.
- **Using 0 as "not computed"** when 0 is a valid answer; use −1 or `Long.MIN_VALUE` sentinels.
- **Overflow** with `Integer.MAX_VALUE + 1`: check before adding.

## Remember it
> **"Those who cannot remember the past are condemned to recompute it."**

## Mind map
```text
Dynamic programming
├── needs: optimal substructure + overlapping subproblems
├── top-down: recursion + memo
├── bottom-up: table, fill order, rolling arrays
├── recipe: state, transition, base, order, answer
├── examples: Fibonacci, min coins, ways to make change
└── cost = states × work per state
```

## Practice
Count ways to climb n = 5 stairs taking 1 or 2 steps.

**Solution**
```text
ways: 1, 1, 2, 3, 5, 8 → ways(5) = 8
```

## Connects to
- Before: [Divide & Conquer Problems](assets/divide_conquer_problems.md)
- Next: [DP on Sequences (LIS, LCS, Edit Distance)](assets/dp_sequences.md)
- Bridge to [Classic Recursion Problems](assets/recursion_problems.md): Memoize the recursive Fibonacci
- Bridge to [Topological Sort](assets/topological_sort.md): DP on a DAG follows topological order

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
