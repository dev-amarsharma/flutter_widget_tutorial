# Implementing a Stack

> **In one line:** a stack can sit on a fixed array, a doubling array or a linked list; all give O(1) push and pop, differing in capacity limits and memory use.

**Module 1 · Stacks** · ⏱ 12 min · After: Stack ADT

## Why it matters
Implementing a stack yourself shows how the same ADT can have different trade-offs, a theme that repeats for every data structure.

## 1. Simple fixed-size array
```java
class FixedStack {
    private final int[] data;
    private int top = -1;                 // index of the top element

    FixedStack(int capacity) { data = new int[capacity]; }

    void push(int x) {
        if (top == data.length - 1) throw new IllegalStateException("Stack overflow");
        data[++top] = x;
    }
    int pop() {
        if (top == -1) throw new IllegalStateException("Stack underflow");
        return data[top--];
    }
    int peek() {
        if (top == -1) throw new IllegalStateException("Stack is empty");
        return data[top];
    }
    boolean isEmpty() { return top == -1; }
    int size() { return top + 1; }
}
```
Limitation: the maximum size is fixed up front.

## 2. Dynamic array (repeated doubling)
Growing by one each time would cost O(n²) for n pushes. **Doubling** makes push amortized O(1). Shrink by half when only a quarter is used, to avoid thrashing.
```java
class DynamicStack<T> {
    private Object[] data = new Object[2];
    private int size;

    void push(T x) {
        if (size == data.length) resize(data.length * 2);
        data[size++] = x;
    }
    @SuppressWarnings("unchecked")
    T pop() {
        if (size == 0) throw new java.util.NoSuchElementException();
        T x = (T) data[--size];
        data[size] = null;                                   // avoid loitering
        if (size > 0 && size == data.length / 4) resize(data.length / 2);
        return x;
    }
    private void resize(int cap) { data = java.util.Arrays.copyOf(data, cap); }
    boolean isEmpty() { return size == 0; }
}
```

## 3. Linked list
Push and pop at the **head**.
```java
class LinkedStack<T> {
    private static class Node<T> { T val; Node<T> next; Node(T v, Node<T> n) { val = v; next = n; } }
    private Node<T> head;
    private int size;

    void push(T x) { head = new Node<>(x, head); size++; }
    T pop() {
        if (head == null) throw new java.util.NoSuchElementException();
        T x = head.val;
        head = head.next;
        size--;
        return x;
    }
    T peek() { return head == null ? null : head.val; }
    boolean isEmpty() { return head == null; }
}
```

## Comparison
| | Fixed array | Doubling array | Linked list |
|---|---|---|---|
| push | O(1) | O(1) amortized, O(n) on resize | O(1) always |
| pop | O(1) | O(1) amortized | O(1) |
| Capacity | Fixed | Unlimited | Unlimited |
| Memory | Exactly capacity | Up to 4× used (with ¼ shrink rule) | One extra reference + object per element |
| Cache | Good | Good | Poor |

**Rule of thumb:** a doubling array (what `ArrayDeque` does) is usually fastest in practice. A linked stack gives a strict O(1) per operation with no resize pauses.

## Bonus: two stacks in one array
Grow one stack from the left and the other from the right; they overflow only when they meet.
```java
class TwoStacks {
    private final int[] a;
    private int top1 = -1, top2;
    TwoStacks(int n) { a = new int[n]; top2 = n; }
    void push1(int x) { if (top1 + 1 == top2) throw new IllegalStateException(); a[++top1] = x; }
    void push2(int x) { if (top2 - 1 == top1) throw new IllegalStateException(); a[--top2] = x; }
    int pop1() { if (top1 < 0) throw new IllegalStateException(); return a[top1--]; }
    int pop2() { if (top2 == a.length) throw new IllegalStateException(); return a[top2++]; }
}
```

## Common mistakes
- **Shrinking at half instead of a quarter:** push/pop at the boundary resizes every time (O(n) each).
- **`top` starting at 0 vs −1:** pick one convention and keep `size()` and `isEmpty()` consistent.

## Remember it
> **"Double when full, halve when a quarter full."**

## Mind map
```text
Stack implementations
├── fixed array: top index, overflow possible
├── doubling array: amortized O(1), shrink at 1/4
├── linked list: push/pop at head, strict O(1)
└── trick: two stacks in one array (grow toward each other)
```

## Practice
Design a stack that also returns the minimum in O(1).

**Solution**
```java
class MinStack {
    private final java.util.Deque<Integer> st = new java.util.ArrayDeque<>();
    private final java.util.Deque<Integer> mins = new java.util.ArrayDeque<>();
    void push(int x) {
        st.push(x);
        if (mins.isEmpty() || x <= mins.peek()) mins.push(x);
    }
    int pop() {
        int x = st.pop();
        if (x == mins.peek()) mins.pop();
        return x;
    }
    int getMin() { return mins.peek(); }
}
```

## Connects to
- Before: [Stack ADT](assets/stack_basics.md)
- Next: [Stack Problems](assets/stack_problems.md)
- Bridge to [Singly Linked List](assets/singly_linked_list.md): A linked list makes an unbounded stack

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
