# DP on Sequences (LIS, LCS, Edit Distance)

> **In one line:** DP on sequences handles problems over one or two strings/arrays: longest increasing subsequence, longest common subsequence, edit distance, maximum subarray and palindromic subsequences.

**Module 4 · Dynamic programming** · ⏱ 16 min · After: Dynamic Programming

## Why it matters
`git diff` uses LCS-like algorithms, spell checkers use edit distance, and bioinformatics aligns DNA with the same tables.

## 1. Maximum subarray (Kadane's algorithm), O(n)
State: best sum of a subarray **ending at i**.
```java
static int kadane(int[] a) {
    int best = a[0], cur = a[0];
    for (int i = 1; i < a.length; i++) {
        cur = Math.max(a[i], cur + a[i]);          // extend or start fresh
        best = Math.max(best, cur);
    }
    return best;
}
// {-2,1,-3,4,-1,2,1,-5,4} → 6
```

## 2. Longest increasing subsequence
O(n²) DP: `dp[i]` = length of the LIS ending at i.
```java
static int lisQuadratic(int[] a) {
    int[] dp = new int[a.length];
    int best = 0;
    for (int i = 0; i < a.length; i++) {
        dp[i] = 1;
        for (int j = 0; j < i; j++) if (a[j] < a[i]) dp[i] = Math.max(dp[i], dp[j] + 1);
        best = Math.max(best, dp[i]);
    }
    return best;
}
```
O(n log n) with patience sorting: `tails[k]` = smallest tail of an increasing subsequence of length k+1.
```java
static int lis(int[] a) {
    int[] tails = new int[a.length];
    int len = 0;
    for (int x : a) {
        int i = java.util.Arrays.binarySearch(tails, 0, len, x);
        if (i < 0) i = -(i + 1);                    // insertion point
        tails[i] = x;
        if (i == len) len++;
    }
    return len;
}
// {10, 9, 2, 5, 3, 7, 101, 18} → 4 (2, 3, 7, 18)
```

## 3. Longest common subsequence
`dp[i][j]` = LCS of `a[0..i)` and `b[0..j)`.
```java
static int lcs(String a, String b) {
    int[][] dp = new int[a.length() + 1][b.length() + 1];
    for (int i = 1; i <= a.length(); i++)
        for (int j = 1; j <= b.length(); j++)
            dp[i][j] = a.charAt(i - 1) == b.charAt(j - 1)
                    ? dp[i - 1][j - 1] + 1
                    : Math.max(dp[i - 1][j], dp[i][j - 1]);
    return dp[a.length()][b.length()];
}
// lcs("ABCBDAB", "BDCABA") → 4 (e.g. "BCBA")
```

## 4. Edit distance (Levenshtein)
Minimum inserts, deletes and replacements to turn a into b.
```java
static int editDistance(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m + 1][n + 1];
    for (int i = 0; i <= m; i++) dp[i][0] = i;      // delete all
    for (int j = 0; j <= n; j++) dp[0][j] = j;      // insert all
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++)
            dp[i][j] = a.charAt(i - 1) == b.charAt(j - 1)
                    ? dp[i - 1][j - 1]
                    : 1 + Math.min(dp[i - 1][j - 1],            // replace
                               Math.min(dp[i - 1][j], dp[i][j - 1]));   // delete, insert
    return dp[m][n];
}
// editDistance("kitten", "sitting") → 3
```

## 5. Longest palindromic subsequence
`dp[i][j]` for substring i..j; fill by increasing length.
```java
static int lps(String s) {
    int n = s.length();
    int[][] dp = new int[n][n];
    for (int i = n - 1; i >= 0; i--) {
        dp[i][i] = 1;
        for (int j = i + 1; j < n; j++)
            dp[i][j] = s.charAt(i) == s.charAt(j)
                    ? dp[i + 1][j - 1] + 2
                    : Math.max(dp[i + 1][j], dp[i][j - 1]);
    }
    return n == 0 ? 0 : dp[0][n - 1];
}
// "bbbab" → 4 ("bbbb")
```

## 6. Word break
```java
static boolean wordBreak(String s, java.util.Set<String> dict) {
    boolean[] dp = new boolean[s.length() + 1];
    dp[0] = true;                                   // empty prefix
    for (int i = 1; i <= s.length(); i++)
        for (int j = 0; j < i && !dp[i]; j++)
            dp[i] = dp[j] && dict.contains(s.substring(j, i));
    return dp[s.length()];
}
// "leetcode", {leet, code} → true
```

## Summary
| Problem | State | Time |
|---|---|---|
| Kadane | best ending at i | O(n) |
| LIS | tails / ending at i | O(n log n) / O(n²) |
| LCS | prefixes i, j | O(mn) |
| Edit distance | prefixes i, j | O(mn) |
| Palindromic subsequence | interval i..j | O(n²) |
| Word break | prefix i | O(n²) lookups |

Two-string tables only need the previous row: space O(min(m, n)).

## Common mistakes
- **Off-by-one between dp indices and string indices** (`dp[i]` ↔ `charAt(i − 1)`).
- **Confusing subsequence (gaps allowed) with substring (contiguous).**

## Remember it
> **"Match → diagonal, mismatch → best neighbour."**

## Mind map
```text
DP on sequences
├── one sequence: Kadane, LIS, word break, palindromic subsequence
├── two sequences: LCS, edit distance (prefix i × prefix j)
├── interval DP: dp[i][j] over substrings, fill by length
├── LIS O(n log n) with tails + binary search
└── rolling rows → O(min(m, n)) space
```

## Practice
Edit distance between "horse" and "ros"?

**Solution**
```text
3: horse → rorse (replace h) → rose (delete r) → ros (delete e)
```

## Connects to
- Before: [Dynamic Programming](assets/dynamic_programming.md)
- Next: [Knapsack & Coin Change](assets/dp_knapsack.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
