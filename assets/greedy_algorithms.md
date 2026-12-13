# Greedy Algorithms

> **In one line:** a greedy algorithm builds a solution by repeatedly taking the choice that looks best right now; it is correct only when the problem has the greedy-choice property and optimal substructure.

**Module 2 · Greedy** · ⏱ 12 min · After: Algorithm Design Techniques

## Why it matters
Greedy algorithms are simple and fast (often just a sort plus a scan). Huffman coding (ZIP, JPEG), Dijkstra, Prim, Kruskal and many scheduling systems are greedy.

## The recipe
1. Decide the greedy rule (earliest finish, highest ratio, smallest weight…).
2. Sort or use a priority queue by that rule.
3. Scan, taking each item if it keeps the solution feasible.
4. **Prove** it: an exchange argument shows any optimal solution can be transformed to the greedy one without getting worse.

## Activity selection (interval scheduling)
Choose the maximum number of non-overlapping activities. Greedy rule: **earliest finish time first**.
```java
static int maxActivities(int[][] acts) {          // acts[i] = {start, end}
    int[][] a = acts.clone();
    java.util.Arrays.sort(a, java.util.Comparator.comparingInt(x -> x[1]));
    int count = 0, lastEnd = Integer.MIN_VALUE;
    for (int[] x : a) {
        if (x[0] >= lastEnd) { count++; lastEnd = x[1]; }
    }
    return count;
}
// {{1,4},{3,5},{0,6},{5,7},{3,9},{5,9},{6,10},{8,11},{8,12},{2,14},{12,16}} → 4
```
**Why it works:** the activity that finishes first leaves the most room; swapping it into any optimal schedule keeps the schedule valid (exchange argument).

## Fractional knapsack
Items can be split. Rule: **highest value/weight ratio first**.
```java
static double fractionalKnapsack(int[] w, int[] v, int cap) {
    Integer[] idx = new Integer[w.length];
    for (int i = 0; i < idx.length; i++) idx[i] = i;
    java.util.Arrays.sort(idx, (i, j) -> Double.compare((double) v[j] / w[j], (double) v[i] / w[i]));
    double total = 0;
    for (int i : idx) {
        if (cap == 0) break;
        int take = Math.min(w[i], cap);
        total += (double) v[i] * take / w[i];
        cap -= take;
    }
    return total;
}
// w = {10, 20, 30}, v = {60, 100, 120}, cap 50 → 240.0
```
The **0/1** knapsack (no splitting) is *not* greedy-solvable; it needs DP.

## Huffman coding
Build an optimal prefix code: repeatedly merge the two least frequent nodes.
```java
static int huffmanCost(int[] freq) {               // total bits = sum of merge costs
    java.util.PriorityQueue<Integer> pq = new java.util.PriorityQueue<>();
    for (int f : freq) pq.add(f);
    int cost = 0;
    while (pq.size() > 1) {
        int a = pq.poll(), b = pq.poll();
        cost += a + b;
        pq.add(a + b);
    }
    return cost;
}
// freq {5, 9, 12, 13, 16, 45} → 224 bits
```

## When greedy fails
| Problem | Greedy rule | Counterexample |
|---|---|---|
| Coin change {1, 3, 4}, amount 6 | Largest coin first | 4+1+1 (3 coins) vs 3+3 (2) |
| 0/1 knapsack | Best ratio first | Cap 50: ratio picks 10+20 (160) vs 20+30 (220) |
| Longest path | Heaviest edge first | Easily trapped |

Canonical coin systems (1, 5, 10, 25) do work greedily.

## Greedy algorithms you already know
| Algorithm | Greedy rule |
|---|---|
| Dijkstra | Settle the closest unsettled vertex |
| Prim | Add the cheapest edge leaving the tree |
| Kruskal | Add the cheapest edge that makes no cycle |
| Huffman | Merge the two rarest symbols |

## Common mistakes
- **Wrong greedy key**: sorting activities by start time or by duration fails.
- **No proof**: always look for a small counterexample before trusting greedy.

## Remember it
> **"Grab the best now — but only if you can prove you'll never regret it."**

## Mind map
```text
Greedy
├── rule + sort/heap + scan
├── needs greedy-choice property + optimal substructure
├── proof: exchange argument
├── examples: activity selection, fractional knapsack, Huffman, MST, Dijkstra
└── fails: arbitrary coin systems, 0/1 knapsack
```

## Practice
Find the minimum number of platforms or rooms needed for intervals {{0,30},{5,10},{15,20}}.

**Solution**
```text
Sort starts and ends, sweep: max overlap = 2 rooms.
```

## Connects to
- Before: [Algorithm Design Techniques](assets/design_techniques_intro.md)
- Next: [Greedy Problems](assets/greedy_problems.md)
- Bridge to [Minimum Spanning Trees](assets/minimum_spanning_tree.md): Prim and Kruskal are greedy
- Bridge to [Dijkstra's Algorithm](assets/dijkstra.md): Dijkstra greedily settles the nearest vertex

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
