# Deques & Queue Problems

> **In one line:** a deque allows O(1) insert and remove at both ends; with it you solve sliding-window maximum, palindrome checks and queue puzzles like reversing the first k items.

**Module 2 · Queues** · ⏱ 14 min · After: Implementing a Queue

## Why it matters
A **deque** (double-ended queue, "deck") is both a stack and a queue. `ArrayDeque` is the Swiss-army container of Java, and the monotonic deque powers the famous sliding-window maximum.

## Deque operations in Java
| Front | Back |
|---|---|
| `offerFirst(x)` / `addFirst(x)` / `push(x)` | `offerLast(x)` / `addLast(x)` / `offer(x)` |
| `pollFirst()` / `poll()` / `pop()` | `pollLast()` |
| `peekFirst()` / `peek()` | `peekLast()` |

## 1. Sliding window maximum (monotonic deque)
For every window of size k, output the maximum. Keep indices whose values are **decreasing**; the front is always the window maximum.
```java
static int[] maxSlidingWindow(int[] a, int k) {
    int n = a.length;
    int[] res = new int[n - k + 1];
    java.util.Deque<Integer> dq = new java.util.ArrayDeque<>();
    for (int i = 0; i < n; i++) {
        if (!dq.isEmpty() && dq.peekFirst() <= i - k) dq.pollFirst();       // out of window
        while (!dq.isEmpty() && a[dq.peekLast()] <= a[i]) dq.pollLast();    // smaller are useless
        dq.offerLast(i);
        if (i >= k - 1) res[i - k + 1] = a[dq.peekFirst()];
    }
    return res;
}
// a = {1,3,-1,-3,5,3,6,7}, k = 3 → {3,3,5,5,6,7}
```
O(n) time: each index enters and leaves the deque once. (A heap would give O(n log k).)

## 2. Palindrome check with a deque
```java
static boolean isPalindrome(String s) {
    java.util.Deque<Character> dq = new java.util.ArrayDeque<>();
    for (char c : s.toCharArray()) if (Character.isLetterOrDigit(c)) dq.offerLast(Character.toLowerCase(c));
    while (dq.size() > 1) if (!dq.pollFirst().equals(dq.pollLast())) return false;
    return true;
}
```

## 3. Reverse a queue (using a stack)
```java
static void reverse(java.util.Queue<Integer> q) {
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();
    while (!q.isEmpty()) st.push(q.poll());
    while (!st.isEmpty()) q.offer(st.pop());
}
```

## 4. Reverse the first k elements of a queue
```java
static void reverseFirstK(java.util.Queue<Integer> q, int k) {
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();
    for (int i = 0; i < k; i++) st.push(q.poll());
    while (!st.isEmpty()) q.offer(st.pop());
    for (int i = 0; i < q.size() - k; i++) q.offer(q.poll());   // rotate the rest behind
}
// [10,20,30,40,50], k = 3 → [30,20,10,40,50]
```

## 5. Interleave the two halves of a queue
```java
static void interleave(java.util.Queue<Integer> q) {
    int half = q.size() / 2;
    java.util.Queue<Integer> first = new java.util.ArrayDeque<>();
    for (int i = 0; i < half; i++) first.offer(q.poll());
    while (!first.isEmpty()) {
        q.offer(first.poll());
        q.offer(q.poll());
    }
}
// [11,12,13,14,15,16] → [11,14,12,15,13,16]
```

## 6. First non-repeating character in a stream
```java
static String firstNonRepeating(String stream) {
    int[] count = new int[26];
    java.util.Queue<Character> q = new java.util.ArrayDeque<>();
    StringBuilder out = new StringBuilder();
    for (char c : stream.toCharArray()) {
        count[c - 'a']++;
        q.offer(c);
        while (!q.isEmpty() && count[q.peek() - 'a'] > 1) q.poll();
        out.append(q.isEmpty() ? '#' : q.peek());
    }
    return out.toString();
}
// "aabc" → "a#bb"
```

## Common mistakes
- **Storing values instead of indices** in the sliding window deque; you can't tell when they expire.
- **Using `q.size()` inside a loop that changes the size** (compute it once first if needed).

## Remember it
> **"Deque = stack + queue. Front holds the answer, back drops the losers."**

## Mind map
```text
Deque & queue problems
├── ArrayDeque: O(1) at both ends
├── sliding window max: decreasing deque of indices → O(n)
├── palindrome: compare pollFirst vs pollLast
├── reverse queue / first k: use a stack
├── interleave halves: helper queue
└── first non-repeating in stream: queue + counts
```

## Practice
Sliding window **minimum** of `{4, 2, 12, 3, 8}` with k = 2?

**Solution**
```text
{2, 2, 3, 3} — keep an increasing deque (pop back while a[back] >= a[i]).
```

## Connects to
- Before: [Implementing a Queue](assets/queue_implementation.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
