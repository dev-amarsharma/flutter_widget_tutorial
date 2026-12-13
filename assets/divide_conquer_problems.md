# Divide & Conquer Problems

> **In one line:** classic divide-and-conquer problems include counting inversions, closest pair of points, the skyline, majority element and building balanced structures from sorted data.

**Module 3 · Divide and conquer** · ⏱ 15 min · After: Divide and Conquer

## Why it matters
These problems turn naive O(n²) solutions into O(n log n) by solving halves and doing clever work in the combine step.

## 1. Count inversions (modified merge sort)
An inversion is a pair i < j with a[i] > a[j]. During the merge, when a right element is taken before remaining left elements, it forms inversions with all of them.
```java
static long countInversions(int[] a) {
    return sortCount(a.clone(), new int[a.length], 0, a.length - 1);
}
static long sortCount(int[] a, int[] tmp, int lo, int hi) {
    if (lo >= hi) return 0;
    int mid = (lo + hi) >>> 1;
    long count = sortCount(a, tmp, lo, mid) + sortCount(a, tmp, mid + 1, hi);
    int i = lo, j = mid + 1, k = lo;
    while (i <= mid && j <= hi) {
        if (a[i] <= a[j]) tmp[k++] = a[i++];
        else { tmp[k++] = a[j++]; count += mid - i + 1; }   // all of a[i..mid] > a[j]
    }
    while (i <= mid) tmp[k++] = a[i++];
    while (j <= hi) tmp[k++] = a[j++];
    System.arraycopy(tmp, lo, a, lo, hi - lo + 1);
    return count;
}
// {8, 4, 2, 1} → 6, {2, 4, 1, 3, 5} → 3
```

## 2. Closest pair of points: O(n log n)
Sort by x, split at the median, recurse; then check the vertical strip of width 2δ around the split, where each point needs comparing with at most ~7 neighbours sorted by y.
```java
static double closestPair(double[][] pts) {
    double[][] p = pts.clone();
    java.util.Arrays.sort(p, java.util.Comparator.comparingDouble(q -> q[0]));
    return closest(p, 0, p.length);
}
static double closest(double[][] p, int lo, int hi) {
    if (hi - lo <= 3) {                                     // brute force small cases
        double best = Double.MAX_VALUE;
        for (int i = lo; i < hi; i++)
            for (int j = i + 1; j < hi; j++) best = Math.min(best, dist(p[i], p[j]));
        return best;
    }
    int mid = (lo + hi) >>> 1;
    double midX = p[mid][0];
    double d = Math.min(closest(p, lo, mid), closest(p, mid, hi));
    java.util.List<double[]> strip = new java.util.ArrayList<>();
    for (int i = lo; i < hi; i++) if (Math.abs(p[i][0] - midX) < d) strip.add(p[i]);
    strip.sort(java.util.Comparator.comparingDouble(q -> q[1]));
    for (int i = 0; i < strip.size(); i++)
        for (int j = i + 1; j < strip.size() && strip.get(j)[1] - strip.get(i)[1] < d; j++)
            d = Math.min(d, dist(strip.get(i), strip.get(j)));
    return d;
}
static double dist(double[] a, double[] b) { return Math.hypot(a[0] - b[0], a[1] - b[1]); }
```
(Sorting the strip each time gives O(n log² n); merging by y as in merge sort gives O(n log n).)

## 3. Majority element (D&C)
```java
static int majority(int[] a, int lo, int hi) {
    if (lo == hi) return a[lo];
    int mid = (lo + hi) >>> 1;
    int left = majority(a, lo, mid), right = majority(a, mid + 1, hi);
    if (left == right) return left;
    int cl = 0, cr = 0;
    for (int i = lo; i <= hi; i++) { if (a[i] == left) cl++; else if (a[i] == right) cr++; }
    return cl > cr ? left : right;
}
// {2, 2, 1, 1, 2, 2, 3} → 2 — O(n log n); Boyer-Moore voting does O(n)
```

## 4. Sorted array → balanced BST
```java
static TreeNode toBst(int[] sorted, int lo, int hi) {
    if (lo > hi) return null;
    int mid = (lo + hi) >>> 1;
    TreeNode root = new TreeNode(sorted[mid]);         // middle becomes the root
    root.left = toBst(sorted, lo, mid - 1);
    root.right = toBst(sorted, mid + 1, hi);
    return root;
}
```

## 5. Skyline problem (idea)
Split buildings in half, compute each half's skyline, then **merge** the two skylines like merge sort, tracking the current height of each side: O(n log n).

## 6. Median of two sorted arrays
Binary-search the partition of the smaller array so that left halves hold the smaller half of all elements: O(log min(m, n)).

## Problem → combine step
| Problem | Combine step |
|---|---|
| Inversions | Count during merge |
| Closest pair | Check the strip |
| Skyline | Merge two height profiles |
| Majority | Count the two candidates |
| Max subarray | Crossing sum |

## Common mistakes
- **int overflow** when counting inversions for large n (up to n²/2); use `long`.
- **Forgetting the strip** in closest pair: the closest pair may cross the split.

## Remember it
> **"The magic is in the merge."**

## Mind map
```text
D&C problems
├── inversions: merge sort + count (n log n)
├── closest pair: split by x, check strip by y
├── majority: compare half candidates
├── sorted array → balanced BST (middle = root)
├── skyline: merge height profiles
└── median of two sorted arrays: binary-search the partition
```

## Practice
How many inversions does {3, 1, 2} have?

**Solution**
```text
(3,1), (3,2) → 2
```

## Connects to
- Before: [Divide and Conquer](assets/divide_and_conquer.md)
- Next: [Dynamic Programming](assets/dynamic_programming.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 16 to 19, Design Techniques; Greedy; Divide and Conquer; Dynamic Programming.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
