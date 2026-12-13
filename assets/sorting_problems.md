# Sorting Problems

> **In one line:** many problems become easy after sorting or with a sorting idea: duplicates, merging intervals, meeting rooms, Dutch national flag, k-th element, and minimum swaps.

**Module 4 · Beyond comparisons** · ⏱ 14 min · After: Comparing Sorts & External Sorting

## Why it matters
"Sort first, then scan" is one of the most productive problem-solving moves. Partitioning ideas from quick sort solve several classics in O(n).

## 1. Any duplicates? (sort, then compare neighbours)
```java
static boolean hasDuplicates(int[] a) {
    int[] b = a.clone();
    java.util.Arrays.sort(b);                 // O(n log n), O(1) extra beyond the copy
    for (int i = 1; i < b.length; i++) if (b[i] == b[i - 1]) return true;
    return false;
}
```
(A HashSet gives O(n) time but O(n) space.)

## 2. Merge overlapping intervals
```java
static int[][] merge(int[][] intervals) {
    java.util.Arrays.sort(intervals, java.util.Comparator.comparingInt(x -> x[0]));
    java.util.List<int[]> out = new java.util.ArrayList<>();
    for (int[] cur : intervals) {
        if (out.isEmpty() || out.get(out.size() - 1)[1] < cur[0]) out.add(cur);
        else out.get(out.size() - 1)[1] = Math.max(out.get(out.size() - 1)[1], cur[1]);
    }
    return out.toArray(new int[0][]);
}
// [[1,3],[2,6],[8,10],[15,18]] → [[1,6],[8,10],[15,18]]
```

## 3. Minimum meeting rooms (sweep line)
```java
static int minRooms(int[][] meetings) {
    int n = meetings.length;
    int[] start = new int[n], end = new int[n];
    for (int i = 0; i < n; i++) { start[i] = meetings[i][0]; end[i] = meetings[i][1]; }
    java.util.Arrays.sort(start);
    java.util.Arrays.sort(end);
    int rooms = 0, best = 0;
    for (int i = 0, j = 0; i < n; i++) {
        if (start[i] < end[j]) rooms++;        // a new meeting starts before one ends
        else j++;                               // reuse a room
        best = Math.max(best, rooms);
    }
    return best;
}
```

## 4. Dutch national flag (sort 0s, 1s, 2s in one pass)
```java
static void sortColors(int[] a) {
    int lo = 0, mid = 0, hi = a.length - 1;
    while (mid <= hi) {
        if (a[mid] == 0) swap(a, lo++, mid++);
        else if (a[mid] == 1) mid++;
        else swap(a, mid, hi--);               // don't advance mid: new a[mid] unchecked
    }
}
static void swap(int[] a, int i, int j) { int t = a[i]; a[i] = a[j]; a[j] = t; }
```
O(n) time, O(1) space.

## 5. Move all negatives before positives (partition)
Same idea as Lomuto partition with pivot 0: O(n), not stable.

## 6. Two arrays: is one a permutation of the other? / anagrams
Sort both and compare (O(n log n)) or count characters (O(n)).

## 7. Largest number from digits / custom comparator
```java
static String largestNumber(int[] nums) {
    String[] s = java.util.Arrays.stream(nums).mapToObj(String::valueOf).toArray(String[]::new);
    java.util.Arrays.sort(s, (x, y) -> (y + x).compareTo(x + y));   // which concatenation is bigger?
    return s[0].equals("0") ? "0" : String.join("", s);
}
// {3, 30, 34, 5, 9} → "9534330"
```

## 8. Minimum swaps to sort (cycle decomposition)
```java
static int minSwaps(int[] a) {
    int n = a.length;
    Integer[] idx = new Integer[n];
    for (int i = 0; i < n; i++) idx[i] = i;
    java.util.Arrays.sort(idx, java.util.Comparator.comparingInt(i -> a[i]));  // where each element belongs
    boolean[] seen = new boolean[n];
    int swaps = 0;
    for (int i = 0; i < n; i++) {
        int len = 0;
        for (int j = i; !seen[j]; j = idx[j]) { seen[j] = true; len++; }
        if (len > 1) swaps += len - 1;           // a cycle of length L needs L-1 swaps
    }
    return swaps;
}
// {4, 3, 2, 1} → 2
```

## 9. Pair with given sum (sort + two pointers)
After sorting: move `i` right if the sum is too small, `j` left if too big. O(n log n).

## 10. Sort a nearly sorted (k-sorted) array
Min-heap of size k + 1 → O(n log k) (see Heap Problems).

## Common mistakes
- **Sorting a `int[][]` with `a[0] - b[0]`** comparators that overflow; use `Integer.compare` / `comparingInt`.
- **Advancing `mid` after swapping with `hi`** in the Dutch flag.

## Remember it
> **"Sort to reveal structure; partition to finish in one pass."**

## Mind map
```text
Sorting problems
├── sort + scan: duplicates, anagrams, merge intervals, meeting rooms
├── partition (quick sort idea): Dutch flag, negatives first
├── custom comparator: largest number, multi-key sorts
├── cycles: minimum swaps
├── two pointers after sorting: pair sum
└── heap: k-sorted arrays
```

## Practice
Given meeting times [[0,30],[5,10],[15,20]], how many rooms are needed?

**Solution**
```text
2 rooms: [0,30] overlaps both others, but [5,10] and [15,20] don't overlap each other.
```

## Connects to
- Before: [Comparing Sorts & External Sorting](assets/sorting_comparison.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
