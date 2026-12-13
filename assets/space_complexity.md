# Space Complexity

> **In one line:** space complexity measures the extra memory an algorithm needs as n grows, including the recursion call stack.

**Module 2 · Measuring cost** · ⏱ 8 min · After: Analysing Loops & Code

## Why it matters
A fast algorithm that needs 10 GB of RAM is useless on a phone. Interviewers almost always ask "and the space complexity?" right after time.

## What we count
- **Auxiliary space**: extra memory beyond the input (arrays, maps, the call stack).
- **Total space**: input + auxiliary. When people say "space complexity" they usually mean **auxiliary** space.

## Examples in Java
```java
// O(1) extra space: a few variables
static int sum(int[] a) {
    int s = 0;
    for (int x : a) s += x;
    return s;
}

// O(n) extra space: a new array of size n
static int[] reversedCopy(int[] a) {
    int[] r = new int[a.length];
    for (int i = 0; i < a.length; i++) r[i] = a[a.length - 1 - i];
    return r;
}

// O(1) extra space: reverse in place
static void reverseInPlace(int[] a) {
    for (int i = 0, j = a.length - 1; i < j; i++, j--) {
        int t = a[i]; a[i] = a[j]; a[j] = t;
    }
}

// O(n²) extra space: an n × n matrix
static boolean[][] pairs(int n) { return new boolean[n][n]; }
```

## The hidden cost: recursion
Every recursive call pushes a **stack frame**. The deepest chain of calls determines the space.
```java
static int sumRec(int[] a, int i) {        // depth n → O(n) stack space
    if (i == a.length) return 0;
    return a[i] + sumRec(a, i + 1);
}

static int binarySearch(int[] a, int lo, int hi, int key) {  // depth log n → O(log n)
    if (lo > hi) return -1;
    int mid = lo + (hi - lo) / 2;
    if (a[mid] == key) return mid;
    return a[mid] < key ? binarySearch(a, mid + 1, hi, key)
                        : binarySearch(a, lo, mid - 1, key);
}
```
Deep recursion on large inputs can throw `StackOverflowError` (the default Java thread stack is typically ~512 KB to 1 MB).

## Time–space trade-off
You can often buy speed with memory:
| Problem | Less memory | More memory, faster |
|---|---|---|
| Find duplicates | Compare all pairs: O(n²) time, O(1) space | HashSet: O(n) time, O(n) space |
| Fibonacci | Plain recursion: O(2ⁿ) time | Memo table: O(n) time, O(n) space |
| Range sums | Re-add every query: O(n) per query | Prefix-sum array: O(1) per query |

```java
static boolean hasDuplicate(int[] a) {
    java.util.Set<Integer> seen = new java.util.HashSet<>();  // O(n) space
    for (int x : a) {
        if (!seen.add(x)) return true;                      // add returns false if present
    }
    return false;                                           // O(n) time
}
```

## Common mistakes
- **Forgetting the call stack.** A recursive DFS on a 10⁶-node path uses O(10⁶) stack frames.
- **Counting the input as extra space.** Sorting in place is O(1) auxiliary, even though the input is O(n).
- **Ignoring object overhead in Java.** An `Integer` in a collection costs ~16 bytes plus the reference, far more than an `int`.

## Remember it
> **"Every new and every call costs memory."** Count arrays you allocate and the depth of recursion.

## Mind map
```text
Space complexity
├── auxiliary (extra) vs total
├── sources
│   ├── new arrays / collections
│   └── recursion depth (stack frames)
├── common: O(1) in-place, O(n) copy, O(log n) halving recursion
└── trade-off: more memory → less time (hashing, memo, prefix sums)
```

## Practice
1. Space of merge sort that allocates a temp array per merge? Of recursive factorial?
2. Rewrite `sumRec` to use O(1) space.

**Solution**
```java
// 1. Merge sort: O(n) auxiliary (temp arrays) + O(log n) stack = O(n).
//    Recursive factorial: O(n) stack frames.
// 2.
static int sumIter(int[] a) {
    int s = 0;
    for (int x : a) s += x;
    return s;
}
```

## Connects to
- Before: [Analysing Loops & Code](assets/analyzing_loops.md)
- Next: [Master Theorem](assets/master_theorem.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
