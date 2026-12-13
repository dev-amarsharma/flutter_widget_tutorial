# Greedy Problems

> **In one line:** greedy shines on scheduling, interval, jump and coin problems: sort by the right key or scan while tracking the best reachable state.

**Module 2 · Greedy** · ⏱ 15 min · After: Greedy Algorithms

## Why it matters
These patterns appear constantly in interviews and contests; each is O(n log n) or better.

## 1. Minimum meeting rooms
```java
static int minRooms(int[][] iv) {
    int n = iv.length;
    int[] s = new int[n], e = new int[n];
    for (int i = 0; i < n; i++) { s[i] = iv[i][0]; e[i] = iv[i][1]; }
    java.util.Arrays.sort(s); java.util.Arrays.sort(e);
    int rooms = 0, best = 0;
    for (int i = 0, j = 0; i < n; ) {
        if (s[i] < e[j]) { rooms++; i++; best = Math.max(best, rooms); }
        else { rooms--; j++; }
    }
    return best;
}
// {{0,30},{5,10},{15,20}} → 2
```

## 2. Jump game (can you reach the end?)
```java
static boolean canJump(int[] nums) {
    int reach = 0;
    for (int i = 0; i < nums.length; i++) {
        if (i > reach) return false;              // stuck before i
        reach = Math.max(reach, i + nums[i]);
    }
    return true;
}
// {2,3,1,1,4} → true, {3,2,1,0,4} → false
```

## 3. Minimum jumps (BFS by levels, greedy)
```java
static int minJumps(int[] nums) {
    int jumps = 0, curEnd = 0, far = 0;
    for (int i = 0; i < nums.length - 1; i++) {
        far = Math.max(far, i + nums[i]);
        if (i == curEnd) { jumps++; curEnd = far; }
    }
    return jumps;
}
// {2,3,1,1,4} → 2
```

## 4. Gas station
If the total gas ≥ total cost, a solution exists; start after the last point where the running tank went negative.
```java
static int gasStation(int[] gas, int[] cost) {
    int total = 0, tank = 0, start = 0;
    for (int i = 0; i < gas.length; i++) {
        int d = gas[i] - cost[i];
        total += d; tank += d;
        if (tank < 0) { start = i + 1; tank = 0; }
    }
    return total >= 0 ? start : -1;
}
// gas {1,2,3,4,5}, cost {3,4,5,1,2} → 3
```

## 5. Minimum arrows to burst balloons / non-overlapping intervals
Sort by end; shoot at the end of the first balloon; skip all balloons it covers.
```java
static int minArrows(int[][] pts) {
    if (pts.length == 0) return 0;
    int[][] p = pts.clone();
    java.util.Arrays.sort(p, java.util.Comparator.comparingInt(x -> x[1]));
    int arrows = 1, end = p[0][1];
    for (int[] b : p) if (b[0] > end) { arrows++; end = b[1]; }
    return arrows;
}
// {{10,16},{2,8},{1,6},{7,12}} → 2
```

## 6. Job sequencing with deadlines
Each job takes one unit of time and has a deadline and profit. Take jobs in decreasing profit, place each in the latest free slot before its deadline.
```java
static int jobSequencing(int[] deadline, int[] profit) {
    Integer[] idx = new Integer[profit.length];
    for (int i = 0; i < idx.length; i++) idx[i] = i;
    java.util.Arrays.sort(idx, (a, b) -> profit[b] - profit[a]);
    int maxD = 0;
    for (int d : deadline) maxD = Math.max(maxD, d);
    boolean[] used = new boolean[maxD + 1];
    int total = 0;
    for (int i : idx)
        for (int t = deadline[i]; t >= 1; t--)
            if (!used[t]) { used[t] = true; total += profit[i]; break; }
    return total;
}
// deadlines {4,1,1,1}, profits {20,10,40,30} → 60
```

## 7. Assign cookies / two sorted lists
Sort both; match the smallest cookie that satisfies each child.
```java
static int assignCookies(int[] greed, int[] size) {
    java.util.Arrays.sort(greed); java.util.Arrays.sort(size);
    int child = 0;
    for (int s = 0; s < size.length && child < greed.length; s++)
        if (size[s] >= greed[child]) child++;
    return child;
}
```

## Pattern table
| Problem | Greedy key |
|---|---|
| Max non-overlapping intervals / arrows | Sort by end |
| Rooms needed | Sorted starts vs ends |
| Jump game | Furthest reach so far |
| Gas station | Reset start when tank < 0 |
| Job sequencing | Highest profit, latest free slot |
| Matching two lists | Sort both, two pointers |

## Common mistakes
- **Sorting intervals by start** when the proof needs the end.
- **Integer overflow in comparators** (`a[1] - b[1]` with large values); use `Integer.compare`.

## Remember it
> **"Find the key, sort by it, sweep once."**

## Mind map
```text
Greedy problems
├── intervals: sort by end (arrows, non-overlap), starts vs ends (rooms)
├── reach: jump game, min jumps
├── running sum reset: gas station
├── profit + deadline: job sequencing
└── two sorted lists: assign cookies
```

## Practice
Minimum number of intervals to remove so the rest don't overlap: {{1,2},{2,3},{3,4},{1,3}}.

**Solution**
```text
Max non-overlapping (sort by end) = 3 → remove 4 − 3 = 1 interval ({1,3}).
```

## Connects to
- Before: [Greedy Algorithms](assets/greedy_algorithms.md)
- Next: [Divide and Conquer](assets/divide_and_conquer.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
