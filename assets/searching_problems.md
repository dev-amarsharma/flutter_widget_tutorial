# Searching Problems

> **In one line:** classic search problems — duplicates, missing number, majority element, two-sum, rotated arrays, first/last occurrence, peaks and matrix search — trade sorting, hashing, XOR and binary search against each other.

**Module 1 · Searching** · ⏱ 16 min · After: Interpolation Search

## Why it matters
The book devotes a large chapter to these, because each problem shows several solutions with different time/space trade-offs. Learning to move from O(n²) → O(n log n) → O(n) is the skill.

## 1. Check for duplicates
| Approach | Time | Space |
|---|---|---|
| Compare all pairs | O(n²) | O(1) |
| Sort, compare neighbours | O(n log n) | O(1) |
| HashSet | O(n) | O(n) |
| Values in 1..n: negate `a[|x| − 1]` as a "seen" mark | O(n) | O(1) (modifies input) |
```java
static boolean dupInRange(int[] a) {                 // every value is in 1..a.length
    for (int i = 0; i < a.length; i++) {
        int idx = Math.abs(a[i]) - 1;                // slot for this value
        if (a[idx] < 0) return true;                 // already marked → duplicate
        a[idx] = -a[idx];                            // mark as seen
    }
    return false;
}
```
The marking trick needs values in a known range and destroys the input (restore with `Math.abs` afterwards). The HashSet version is the safe default.

## 2. Missing number in 1..n (one missing)
```java
static int missing(int[] a, int n) {                 // a has n-1 distinct values from 1..n
    int x = 0;
    for (int i = 1; i <= n; i++) x ^= i;
    for (int v : a) x ^= v;
    return x;                                        // XOR cancels pairs; no overflow, unlike sum
}
```

## 3. Element appearing an odd number of times
XOR all elements: pairs cancel, the odd one remains. O(n), O(1).

## 4. Majority element (> n/2): Boyer-Moore voting
```java
static int majority(int[] a) {
    int candidate = 0, count = 0;
    for (int x : a) {
        if (count == 0) candidate = x;
        count += (x == candidate) ? 1 : -1;
    }
    return candidate;                                // verify with a second pass if not guaranteed
}
```

## 5. Two-sum
```java
static int[] twoSum(int[] a, int target) {           // O(n) with a map
    java.util.Map<Integer, Integer> seen = new java.util.HashMap<>();
    for (int i = 0; i < a.length; i++) {
        Integer j = seen.get(target - a[i]);
        if (j != null) return new int[] {j, i};
        seen.put(a[i], i);
    }
    return null;
}
```
Sorted input → two pointers in O(n), O(1). **Three-sum:** sort, then two pointers for each i → O(n²).

## 6. Search in a rotated sorted array
```java
static int searchRotated(int[] a, int key) {
    int lo = 0, hi = a.length - 1;
    while (lo <= hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] == key) return mid;
        if (a[lo] <= a[mid]) {                       // left half sorted
            if (a[lo] <= key && key < a[mid]) hi = mid - 1; else lo = mid + 1;
        } else {                                     // right half sorted
            if (a[mid] < key && key <= a[hi]) lo = mid + 1; else hi = mid - 1;
        }
    }
    return -1;
}
// {15,16,19,20,25,1,3,4,5,7,10,14}, key 5 → 8
```

## 7. First and last occurrence
```java
static int first(int[] a, int key) {
    int lo = 0, hi = a.length - 1, ans = -1;
    while (lo <= hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] >= key) { if (a[mid] == key) ans = mid; hi = mid - 1; }  // keep going left
        else lo = mid + 1;
    }
    return ans;
}
```
Last occurrence: mirror it (keep going right). Count = last − first + 1, O(log n).

## 8. Peak element (bitonic / mountain array)
```java
static int peak(int[] a) {                           // a[mid] < a[mid+1] → peak is to the right
    int lo = 0, hi = a.length - 1;
    while (lo < hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] < a[mid + 1]) lo = mid + 1; else hi = mid;
    }
    return lo;
}
```

## 9. Search a row- and column-sorted matrix
Start at the top-right: go left if too big, down if too small. **O(m + n)**.
```java
static boolean searchMatrix(int[][] m, int key) {
    int r = 0, c = m[0].length - 1;
    while (r < m.length && c >= 0) {
        if (m[r][c] == key) return true;
        if (m[r][c] > key) c--; else r++;
    }
    return false;
}
```

## 10. Separate 0s and 1s / even and odd
Two pointers from both ends, swap when both are on the wrong side: O(n), O(1).

## Common mistakes
- **Summing 1..n to find a missing number** can overflow `int`; XOR can't.
- **Using `a[lo] < a[mid]`** instead of `<=` in rotated search breaks when lo == mid.

## Remember it
> **"Brute force → sort → hash → math/XOR. Sorted? Think binary search."**

## Mind map
```text
Searching problems
├── duplicates: pairs / sort / hash / index marking
├── missing or odd-occurring: XOR
├── majority: Boyer-Moore voting
├── two-sum: hash map; sorted → two pointers; 3-sum → sort + 2 ptrs
├── binary search variants: rotated, first/last, peak
└── sorted matrix: start top-right, O(m + n)
```

## Practice
Find the minimum in a rotated sorted array (no duplicates).

**Solution**
```java
static int findMin(int[] a) {
    int lo = 0, hi = a.length - 1;
    while (lo < hi) {
        int mid = (lo + hi) >>> 1;
        if (a[mid] > a[hi]) lo = mid + 1;   // min is to the right
        else hi = mid;
    }
    return a[lo];
}
```

## Connects to
- Before: [Interpolation Search](assets/interpolation_search.md)
- Next: [Selection & Quickselect](assets/selection_algorithms.md)
- Bridge to [Two Pointers & Sliding Window](assets/two_pointers_sliding_window.md): Two-sum on a sorted array

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 11 and 12, Searching; Selection Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
