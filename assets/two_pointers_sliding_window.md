# Two Pointers & Sliding Window

> **In one line:** two pointers move indices toward each other or in the same direction to avoid nested loops, and a sliding window keeps a running summary of a contiguous range, turning many O(n²) array and string problems into O(n).

**Module 2 · Tricks** · ⏱ 14 min · After: Bit Manipulation

## Why it matters
These patterns solve a huge share of array and string interview problems in linear time with constant or small extra space.

## Pattern 1: opposite ends (sorted input)
```java
static int[] pairWithSum(int[] sorted, int target) {
    int l = 0, r = sorted.length - 1;
    while (l < r) {
        int s = sorted[l] + sorted[r];
        if (s == target) return new int[] {l, r};
        if (s < target) l++; else r--;           // need bigger → move left up
    }
    return new int[] {-1, -1};
}
// {1, 2, 4, 7, 11, 15}, 15 → [2, 4]
```

### Container with most water
```java
static int maxArea(int[] h) {
    int l = 0, r = h.length - 1, best = 0;
    while (l < r) {
        best = Math.max(best, Math.min(h[l], h[r]) * (r - l));
        if (h[l] < h[r]) l++; else r--;          // move the shorter wall
    }
    return best;
}
// {1,8,6,2,5,4,8,3,7} → 49
```

### Three sum (sort + two pointers): O(n²)
```java
static java.util.List<java.util.List<Integer>> threeSum(int[] nums) {
    int[] a = nums.clone();
    java.util.Arrays.sort(a);
    java.util.List<java.util.List<Integer>> res = new java.util.ArrayList<>();
    for (int i = 0; i < a.length - 2; i++) {
        if (i > 0 && a[i] == a[i - 1]) continue;              // skip duplicate anchors
        int l = i + 1, r = a.length - 1;
        while (l < r) {
            int s = a[i] + a[l] + a[r];
            if (s == 0) {
                res.add(java.util.List.of(a[i], a[l], a[r]));
                while (l < r && a[l] == a[l + 1]) l++;
                while (l < r && a[r] == a[r - 1]) r--;
                l++; r--;
            } else if (s < 0) l++; else r--;
        }
    }
    return res;
}
// {-1, 0, 1, 2, -1, -4} → [[-1, -1, 2], [-1, 0, 1]]
```

## Pattern 2: same direction (fast/slow)
```java
static int removeDuplicates(int[] sorted) {      // in place, returns new length
    if (sorted.length == 0) return 0;
    int slow = 0;
    for (int fast = 1; fast < sorted.length; fast++)
        if (sorted[fast] != sorted[slow]) sorted[++slow] = sorted[fast];
    return slow + 1;
}
// {1, 1, 2, 2, 3} → 3, array starts {1, 2, 3}
```
Floyd's cycle detection in linked lists is the same idea with speeds 1 and 2.

## Pattern 3: fixed-size sliding window
```java
static double maxAverage(int[] a, int k) {
    long sum = 0;
    for (int i = 0; i < k; i++) sum += a[i];
    long best = sum;
    for (int i = k; i < a.length; i++) {
        sum += a[i] - a[i - k];                  // add the new, drop the old
        best = Math.max(best, sum);
    }
    return (double) best / k;
}
// {1, 12, -5, -6, 50, 3}, k 4 → 12.75
```

## Pattern 4: variable-size window (expand right, shrink left)
### Smallest subarray with sum ≥ target (positive numbers)
```java
static int minSubArrayLen(int target, int[] a) {
    int best = Integer.MAX_VALUE, sum = 0;
    for (int l = 0, r = 0; r < a.length; r++) {
        sum += a[r];
        while (sum >= target) {                  // valid → try shrinking
            best = Math.min(best, r - l + 1);
            sum -= a[l++];
        }
    }
    return best == Integer.MAX_VALUE ? 0 : best;
}
// target 7, {2, 3, 1, 2, 4, 3} → 2 ({4, 3})
```

### Minimum window substring
```java
static String minWindow(String s, String t) {
    int[] need = new int[128];
    for (char c : t.toCharArray()) need[c]++;
    int missing = t.length(), bestL = 0, bestLen = Integer.MAX_VALUE;
    for (int l = 0, r = 0; r < s.length(); r++) {
        if (need[s.charAt(r)]-- > 0) missing--;  // a needed char entered
        while (missing == 0) {
            if (r - l + 1 < bestLen) { bestLen = r - l + 1; bestL = l; }
            if (++need[s.charAt(l++)] > 0) missing++;   // a needed char left
        }
    }
    return bestLen == Integer.MAX_VALUE ? "" : s.substring(bestL, bestL + bestLen);
}
// minWindow("ADOBECODEBANC", "ABC") → "BANC"
```

### Count subarrays with at most k distinct values
```java
static long atMostKDistinct(int[] a, int k) {
    java.util.Map<Integer, Integer> freq = new java.util.HashMap<>();
    long count = 0;
    for (int l = 0, r = 0; r < a.length; r++) {
        freq.merge(a[r], 1, Integer::sum);
        while (freq.size() > k) {
            if (freq.merge(a[l], -1, Integer::sum) == 0) freq.remove(a[l]);
            l++;
        }
        count += r - l + 1;                      // all windows ending at r
    }
    return count;
}
// exactly k = atMost(k) − atMost(k − 1)
```

## Choosing the pattern
| Clue | Pattern |
|---|---|
| Sorted array, pair/triple with a sum | Opposite ends |
| In-place filter / dedupe, cycle | Fast and slow |
| "Every window of size k" | Fixed window |
| "Longest/shortest subarray such that…" | Variable window |
| Negative numbers in sum windows | Prefix sums + hash map instead |

## Common mistakes
- **Variable windows with negative numbers**: shrinking no longer works monotonically.
- **Recomputing the window from scratch** each step (O(nk)).
- **Forgetting to skip duplicates** in 3-sum, producing repeated triples.

## Remember it
> **"Squeeze from both ends, or slide and keep the summary."**

## Mind map
```text
Two pointers & sliding window
├── opposite ends: pair sum, max water, 3-sum (sorted)
├── fast/slow: remove duplicates, cycle detection
├── fixed window: running sum, max average
├── variable window: expand r, shrink l while valid
│   ├── min subarray length, min window substring
│   └── at most k distinct → exactly k by subtraction
└── negatives → prefix sums + hashing
```

## Practice
Length of the longest substring with at most 2 distinct characters in "eceba"?

**Solution**
```text
3 ("ece"): variable window, shrink when more than 2 distinct characters.
```

## Connects to
- Before: [Bit Manipulation](assets/bit_manipulation.md)
- Bridge to [Searching Problems](assets/searching_problems.md): Two-sum on a sorted array

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 20 and 21, Complexity Classes; Miscellaneous Concepts.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
