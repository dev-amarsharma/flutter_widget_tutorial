# Linked List Problems

> **In one line:** most linked-list puzzles are solved with two pointers (fast/slow or a gap of n), careful re-linking, or a dummy head.

**Module 3 · Problems** · ⏱ 16 min · After: Skip, Unrolled & XOR Lists

## Why it matters
Reversing a list, detecting a cycle and finding the middle are among the most asked interview questions. A few patterns solve nearly all of them.

```java
class ListNode { int val; ListNode next; ListNode(int v) { val = v; } }
```

## 1. Reverse a list (iterative, O(n) time, O(1) space)
```java
static ListNode reverse(ListNode head) {
    ListNode prev = null, cur = head;
    while (cur != null) {
        ListNode next = cur.next;   // save
        cur.next = prev;            // flip
        prev = cur;                 // advance prev
        cur = next;                 // advance cur
    }
    return prev;
}
```

## 2. n-th node from the end (one pass, gap of n)
```java
static ListNode nthFromEnd(ListNode head, int n) {
    ListNode fast = head, slow = head;
    for (int i = 0; i < n; i++) {
        if (fast == null) return null;   // fewer than n nodes
        fast = fast.next;
    }
    while (fast != null) { fast = fast.next; slow = slow.next; }
    return slow;
}
```

## 3. Middle node (fast moves 2, slow moves 1)
```java
static ListNode middle(ListNode head) {
    ListNode slow = head, fast = head;
    while (fast != null && fast.next != null) {
        slow = slow.next;
        fast = fast.next.next;
    }
    return slow;            // for even length: the second middle
}
```

## 4. Detect a cycle and find its start (Floyd)
```java
static ListNode cycleStart(ListNode head) {
    ListNode slow = head, fast = head;
    while (fast != null && fast.next != null) {
        slow = slow.next;
        fast = fast.next.next;
        if (slow == fast) {                 // they meet inside the cycle
            slow = head;                    // restart one from the head
            while (slow != fast) { slow = slow.next; fast = fast.next; }
            return slow;                    // meeting point = cycle start
        }
    }
    return null;                            // null-terminated: no cycle
}
```
**Why it works:** if the tail before the loop has length μ and they meet k steps into the loop, then μ ≡ −k (mod loop length), so walking μ steps from both the head and the meeting point lands on the loop start.

## 5. Merge two sorted lists (dummy head)
```java
static ListNode merge(ListNode a, ListNode b) {
    ListNode dummy = new ListNode(0), tail = dummy;
    while (a != null && b != null) {
        if (a.val <= b.val) { tail.next = a; a = a.next; }
        else                { tail.next = b; b = b.next; }
        tail = tail.next;
    }
    tail.next = (a != null) ? a : b;
    return dummy.next;
}
```

## 6. Intersection point of two lists
```java
static ListNode intersection(ListNode a, ListNode b) {
    ListNode p = a, q = b;
    while (p != q) {                 // each walks a+b total steps
        p = (p == null) ? b : p.next;
        q = (q == null) ? a : q.next;
    }
    return p;                        // meeting node, or null
}
```

## 7. Palindrome check (O(1) space)
Find the middle, reverse the second half, compare, (optionally) reverse back.
```java
static boolean isPalindrome(ListNode head) {
    ListNode second = reverse(middle(head));
    for (ListNode p = head, q = second; q != null; p = p.next, q = q.next)
        if (p.val != q.val) return false;
    return true;
}
```

## 8. Reverse in groups of k
```java
static ListNode reverseK(ListNode head, int k) {
    ListNode check = head;
    for (int i = 0; i < k; i++) { if (check == null) return head; check = check.next; }
    ListNode prev = reverseK(check, k), cur = head;   // rest first
    for (int i = 0; i < k; i++) {
        ListNode next = cur.next; cur.next = prev; prev = cur; cur = next;
    }
    return prev;
}
```

## Pattern table
| Pattern | Problems |
|---|---|
| Fast & slow | Middle, cycle detection, cycle start, palindrome |
| Gap of n | n-th from end, remove n-th from end |
| Dummy head | Merge, remove elements, partition |
| Reverse in place | Reverse, k-groups, palindrome |
| Switch heads | Intersection of two lists |

## Common mistakes
- **`fast.next.next` without checking `fast.next != null`.**
- **Using a HashSet for cycle detection** works (O(n) space) but Floyd is O(1).

## Remember it
> **"Fast-slow for shape, gap-n for position, dummy for building."**

## Mind map
```text
Linked list problems
├── reverse: prev/cur/next
├── fast & slow: middle, cycle, cycle start
├── gap of n: n-th from end
├── dummy head: merge sorted lists
├── switch heads: intersection
└── combine: palindrome = middle + reverse + compare
```

## Practice
Remove duplicates from a **sorted** linked list.

**Solution**
```java
static ListNode dedupe(ListNode head) {
    for (ListNode c = head; c != null && c.next != null; ) {
        if (c.val == c.next.val) c.next = c.next.next;
        else c = c.next;
    }
    return head;
}
```

## Connects to
- Before: [Skip, Unrolled & XOR Lists](assets/advanced_linked_lists.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 3, Linked Lists.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
