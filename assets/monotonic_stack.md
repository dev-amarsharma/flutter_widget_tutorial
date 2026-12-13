# Monotonic Stack

> **In one line:** a monotonic stack keeps its elements in increasing or decreasing order, so each element is pushed and popped once and 'next greater' or 'span' questions become O(n).

**Module 1 · Stacks** · ⏱ 12 min · After: Stack Problems

## Why it matters
"For each element find the next greater / previous smaller" looks like an O(n²) double loop. A monotonic stack does it in one O(n) pass, and the same trick solves stock spans and the largest rectangle in a histogram.

## Next greater element
For each element, find the first element to its right that is larger (−1 if none).
```java
static int[] nextGreater(int[] a) {
    int n = a.length;
    int[] res = new int[n];
    java.util.Arrays.fill(res, -1);
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();   // indices, values decreasing
    for (int i = 0; i < n; i++) {
        while (!st.isEmpty() && a[i] > a[st.peek()]) {
            res[st.pop()] = a[i];         // a[i] is the answer for everything smaller on the stack
        }
        st.push(i);
    }
    return res;
}
// {4, 5, 2, 25} → {5, 25, 25, -1}
```
**Why O(n)?** Every index is pushed once and popped at most once: at most 2n stack operations.

## Stock span
The span on day i is the number of consecutive days up to and including i where the price was ≤ today's price.
```java
static int[] stockSpan(int[] price) {
    int[] span = new int[price.length];
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();   // indices of higher prices
    for (int i = 0; i < price.length; i++) {
        while (!st.isEmpty() && price[st.peek()] <= price[i]) st.pop();
        span[i] = st.isEmpty() ? i + 1 : i - st.peek();
        st.push(i);
    }
    return span;
}
// {100, 80, 60, 70, 60, 75, 85} → {1, 1, 1, 2, 1, 4, 6}
```

## Largest rectangle in a histogram
For each bar, the widest rectangle using that bar's height extends until a shorter bar on each side.
```java
static int largestRectangle(int[] h) {
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();   // increasing heights
    int best = 0, n = h.length;
    for (int i = 0; i <= n; i++) {
        int cur = (i == n) ? 0 : h[i];            // sentinel 0 flushes the stack
        while (!st.isEmpty() && cur < h[st.peek()]) {
            int height = h[st.pop()];
            int left = st.isEmpty() ? -1 : st.peek();
            best = Math.max(best, height * (i - left - 1));
        }
        st.push(i);
    }
    return best;
}
// {2, 1, 5, 6, 2, 3} → 10 (bars 5 and 6, width 2)
```
Brute force is O(n²); the stack makes it **O(n)**.

## Daily temperatures (days until warmer)
```java
static int[] daysUntilWarmer(int[] t) {
    int[] res = new int[t.length];
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();
    for (int i = 0; i < t.length; i++) {
        while (!st.isEmpty() && t[i] > t[st.peek()]) {
            int j = st.pop();
            res[j] = i - j;
        }
        st.push(i);
    }
    return res;
}
```

## Choosing the order
| Question | Stack keeps | Pop while |
|---|---|---|
| Next **greater** | Decreasing values | current > top |
| Next **smaller** | Increasing values | current < top |
| Previous greater / span | Decreasing | top ≤ current |
| Histogram rectangle | Increasing heights | current < top |

## Common mistakes
- **Storing values instead of indices.** Indices let you compute distances and widths.
- **Forgetting the final flush** for the histogram (the `i == n` sentinel).
- **Strict vs non-strict comparison** changes how equal values are handled; test with duplicates.

## Remember it
> **"Push every index once, pop it when its answer arrives."**

## Mind map
```text
Monotonic stack
├── store indices; keep values sorted on the stack
├── pop when the current element "answers" the top
├── each index pushed/popped once → O(n)
└── problems: next greater/smaller, stock span, histogram, daily temperatures
```

## Practice
Find the previous smaller element for each item of `{3, 7, 1, 5, 4}` (−1 if none).

**Solution**
```java
static int[] prevSmaller(int[] a) {
    int[] res = new int[a.length];
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();   // increasing values
    for (int i = 0; i < a.length; i++) {
        while (!st.isEmpty() && st.peek() >= a[i]) st.pop();
        res[i] = st.isEmpty() ? -1 : st.peek();
        st.push(a[i]);
    }
    return res;   // {-1, 3, -1, 1, 1}
}
```

## Connects to
- Before: [Stack Problems](assets/stack_problems.md)
- Next: [Queue ADT](assets/queue_basics.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
