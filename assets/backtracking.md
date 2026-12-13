# Backtracking

> **In one line:** backtracking builds a solution one choice at a time, and as soon as a partial choice cannot lead to a valid answer it undoes that choice and tries the next one.

**Module 2 · Backtracking** · ⏱ 12 min · After: Classic Recursion Problems

## Why it matters
Many problems ask for *all* arrangements or *any* valid one: permutations, subsets, Sudoku, N-Queens, mazes. Backtracking is the systematic way to search those spaces without missing anything, and pruning makes it practical.

## What is backtracking?
Backtracking is **recursion + choose / explore / un-choose**. It is a smarter brute force: it abandons a branch the moment it becomes invalid (**pruning**).

## The template
```java
void backtrack(State state, List<Choice> choices) {
    if (isSolution(state)) {
        record(state);
        return;
    }
    for (Choice c : choices) {
        if (!isValid(state, c)) continue;   // prune
        apply(state, c);                    // choose
        backtrack(state, choices);          // explore
        undo(state, c);                     // un-choose (backtrack)
    }
}
```

## Example 1: all binary strings of n bits
```java
static void binaryStrings(char[] bits, int i) {
    if (i == bits.length) {
        System.out.println(new String(bits));
        return;
    }
    bits[i] = '0';
    binaryStrings(bits, i + 1);
    bits[i] = '1';
    binaryStrings(bits, i + 1);
}
// binaryStrings(new char[3], 0) → 000 001 010 011 100 101 110 111
```
`T(n) = 2T(n−1) + c` → **O(2ⁿ)**.

## Example 2: strings of length n over k symbols (0..k−1)
```java
static void kStrings(int[] a, int i, int k) {
    if (i == a.length) {
        System.out.println(java.util.Arrays.toString(a));
        return;
    }
    for (int d = 0; d < k; d++) {
        a[i] = d;
        kStrings(a, i + 1, k);
    }
}
```
**O(kⁿ)** strings.

## Example 3: all subsets (the power set)
```java
static void subsets(int[] nums, int i, java.util.List<Integer> cur,
                    java.util.List<java.util.List<Integer>> out) {
    if (i == nums.length) {
        out.add(new java.util.ArrayList<>(cur));   // copy!
        return;
    }
    subsets(nums, i + 1, cur, out);                // skip nums[i]
    cur.add(nums[i]);                              // choose
    subsets(nums, i + 1, cur, out);                // explore
    cur.remove(cur.size() - 1);                    // un-choose
}
```

## The state-space tree
```text
                 []
          /              \
       skip 1           take 1
       /    \           /     \
    [ ]     [2]      [1]     [1,2]
```
Each root-to-leaf path is one candidate. Pruning cuts whole subtrees.

## Where backtracking is used
| Problem | Choice at each step | Prune when |
|---|---|---|
| Permutations | Which unused element next | Element already used |
| N-Queens | Column for the queen in this row | Attacked square |
| Sudoku | Digit for this cell | Digit clashes in row/col/box |
| Subset sum | Take or skip | Sum exceeds target |
| Maze / path | Which neighbour | Wall or visited |

## Common mistakes
- **Storing `cur` instead of a copy.** `out.add(cur)` adds the same list object that you keep modifying; every result ends up empty. Use `new ArrayList<>(cur)`.
- **Forgetting to undo.** Without `remove`, choices leak into sibling branches.
- **No pruning.** Correct but exponentially slow; check validity *before* recursing.

## Remember it
> **"Choose, Explore, Un-choose."** And prune early.

## Mind map
```text
Backtracking
├── recursion over a state-space tree
├── template: choose → explore → un-choose
├── pruning: skip invalid branches early
├── costs: 2ⁿ subsets, kⁿ strings, n! permutations
└── uses: permutations, N-Queens, Sudoku, subset sum, mazes
```

## Practice
Generate all permutations of `{1, 2, 3}`.

**Solution**
```java
static void permute(int[] nums, boolean[] used, java.util.List<Integer> cur,
                    java.util.List<java.util.List<Integer>> out) {
    if (cur.size() == nums.length) {
        out.add(new java.util.ArrayList<>(cur));
        return;
    }
    for (int i = 0; i < nums.length; i++) {
        if (used[i]) continue;          // prune
        used[i] = true; cur.add(nums[i]);
        permute(nums, used, cur, out);
        used[i] = false; cur.remove(cur.size() - 1);
    }
}
// 6 permutations: n! = 3! = 6
```

## Connects to
- Before: [Classic Recursion Problems](assets/recursion_problems.md)
- Next: [Backtracking Problems](assets/backtracking_problems.md)
- Bridge to [Depth-First Search](assets/dfs.md): DFS is backtracking on a graph

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 2, Recursion and Backtracking.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
