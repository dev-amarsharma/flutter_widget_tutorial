# Stack ADT

> **In one line:** a stack is a Last-In-First-Out (LIFO) container: you push onto the top and pop from the top, both in O(1).

**Module 1 · Stacks** · ⏱ 8 min · Start here

## Why it matters
Stacks are hiding everywhere: the method call stack, undo in editors, the browser back button, expression parsing and depth-first search.

## The idea
Think of a pile of plates. You can only add a plate on top (**push**) or take the top plate (**pop**). The last plate placed is the first removed: **LIFO**.
```text
push 1, push 2, push 3        pop → 3
   │ 3 │ ← top                 │ 2 │ ← top
   │ 2 │                       │ 1 │
   │ 1 │                       └───┘
   └───┘
```

## Stack ADT
| Operation | Meaning | Cost |
|---|---|---|
| `push(x)` | Add x on top | O(1) |
| `pop()` | Remove and return the top | O(1) |
| `peek()` / `top()` | Return the top without removing | O(1) |
| `size()` | Number of elements | O(1) |
| `isEmpty()` | Is the stack empty? | O(1) |
| `isFull()` | Only for fixed-capacity stacks | O(1) |

**Exceptions:** `pop` or `peek` on an empty stack is an *underflow*; `push` on a full fixed stack is an *overflow*.

## Using a stack in Java
```java
java.util.Deque<Integer> stack = new java.util.ArrayDeque<>();
stack.push(1);
stack.push(2);
stack.push(3);
System.out.println(stack.peek());  // 3
System.out.println(stack.pop());   // 3
System.out.println(stack.pop());   // 2
System.out.println(stack.isEmpty()); // false
```
Prefer `ArrayDeque` over the legacy `java.util.Stack` class: `Stack` extends `Vector`, is synchronised (slower) and exposes index methods that break the LIFO idea.

| Method on `Deque` | Empty stack behaviour |
|---|---|
| `push`, `pop`, `peek` | `pop` throws `NoSuchElementException`; `peek` returns `null` |
| `pollFirst` | returns `null` |

## Applications
**Direct**
- Balancing symbols: `{[()]}`
- Infix → postfix conversion, postfix evaluation
- Function calls and recursion (the call stack)
- Stock span problems
- Browser back button, editor undo
- Matching HTML/XML tags

**Indirect**
- Helper for tree traversals and DFS
- Component of other structures (a queue built from two stacks)

## Example: undo
```java
class Editor {
    private final StringBuilder text = new StringBuilder();
    private final java.util.Deque<Integer> history = new java.util.ArrayDeque<>();

    void type(String s) {
        history.push(text.length());   // remember length before typing
        text.append(s);
    }
    void undo() {
        if (!history.isEmpty()) text.setLength(history.pop());
    }
    @Override public String toString() { return text.toString(); }
}
```

## Common mistakes
- **Using `java.util.Stack`** in new code.
- **Calling `pop()` without checking `isEmpty()`.**
- **Iterating an `ArrayDeque` used as a stack** returns elements top-first, which surprises people expecting insertion order.

## Remember it
> **"Last In, First Out, like plates."**

## Mind map
```text
Stack (LIFO)
├── ops: push · pop · peek · size · isEmpty (all O(1))
├── errors: underflow (empty), overflow (full)
├── Java: Deque<T> s = new ArrayDeque<>()  (not Stack)
└── uses: call stack, undo, back button, parsing, DFS
```

## Practice
Reverse a string using a stack.

**Solution**
```java
static String reverse(String s) {
    java.util.Deque<Character> st = new java.util.ArrayDeque<>();
    for (char c : s.toCharArray()) st.push(c);
    StringBuilder sb = new StringBuilder();
    while (!st.isEmpty()) sb.append(st.pop());
    return sb.toString();
}
```

## Connects to
- Next: [Implementing a Stack](assets/stack_implementation.md)
- Bridge to [Recursion Basics](assets/recursion_basics.md): Recursion uses the call stack
- Bridge to [Depth-First Search](assets/dfs.md): Iterative DFS uses a stack

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
