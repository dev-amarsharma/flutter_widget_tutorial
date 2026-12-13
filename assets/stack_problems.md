# Stack Problems

> **In one line:** stacks solve matching and ordering problems: balanced brackets, infix to postfix, postfix evaluation, queue via stacks and reversing a stack recursively.

**Module 1 · Stacks** · ⏱ 15 min · After: Implementing a Stack

## Why it matters
These problems show the stack's real power: remembering what is still "open" until the matching "close" arrives.

## 1. Balanced symbols
```java
static boolean isBalanced(String s) {
    java.util.Deque<Character> st = new java.util.ArrayDeque<>();
    for (char c : s.toCharArray()) {
        switch (c) {
            case '(', '[', '{' -> st.push(c);
            case ')' -> { if (st.isEmpty() || st.pop() != '(') return false; }
            case ']' -> { if (st.isEmpty() || st.pop() != '[') return false; }
            case '}' -> { if (st.isEmpty() || st.pop() != '{') return false; }
            default -> { }                 // ignore other characters
        }
    }
    return st.isEmpty();                   // nothing left open
}
// isBalanced("{[()()]}") → true, isBalanced("([)]") → false
```
O(n) time, O(n) space.

## 2. Infix to postfix (Shunting-yard)
Infix `A + B * C` becomes postfix `A B C * +`. Operators wait on a stack until an operator of lower or equal precedence (for left-associative ops) arrives.
```java
static int prec(char op) {
    return switch (op) { case '+', '-' -> 1; case '*', '/' -> 2; case '^' -> 3; default -> -1; };
}

static String toPostfix(String infix) {
    StringBuilder out = new StringBuilder();
    java.util.Deque<Character> ops = new java.util.ArrayDeque<>();
    for (char c : infix.toCharArray()) {
        if (Character.isLetterOrDigit(c)) out.append(c);
        else if (c == '(') ops.push(c);
        else if (c == ')') {
            while (ops.peek() != '(') out.append(ops.pop());
            ops.pop();                                    // discard '('
        } else if (prec(c) > 0) {
            while (!ops.isEmpty() && (prec(ops.peek()) > prec(c)
                    || (prec(ops.peek()) == prec(c) && c != '^')))  // ^ is right-associative
                out.append(ops.pop());
            ops.push(c);
        }
    }
    while (!ops.isEmpty()) out.append(ops.pop());
    return out.toString();
}
// toPostfix("a+b*(c^d-e)") → "abcd^e-*+"
```

## 3. Evaluate postfix
```java
static int evalPostfix(String[] tokens) {
    java.util.Deque<Integer> st = new java.util.ArrayDeque<>();
    for (String t : tokens) {
        switch (t) {
            case "+" -> st.push(st.pop() + st.pop());
            case "*" -> st.push(st.pop() * st.pop());
            case "-" -> { int b = st.pop(), a = st.pop(); st.push(a - b); }   // order matters!
            case "/" -> { int b = st.pop(), a = st.pop(); st.push(a / b); }
            default  -> st.push(Integer.parseInt(t));
        }
    }
    return st.pop();
}
// {"2","3","1","*","+","9","-"} → 2 + 3*1 - 9 = -4
```

## 4. Queue using two stacks (amortized O(1))
```java
class QueueOfStacks<T> {
    private final java.util.Deque<T> in = new java.util.ArrayDeque<>(), out = new java.util.ArrayDeque<>();
    void enqueue(T x) { in.push(x); }
    T dequeue() {
        if (out.isEmpty()) while (!in.isEmpty()) out.push(in.pop());   // reverse once
        return out.pop();
    }
}
```
Each element moves from `in` to `out` at most once.

## 5. Reverse a stack using only push/pop (recursion)
```java
static void reverse(java.util.Deque<Integer> st) {
    if (st.isEmpty()) return;
    int top = st.pop();
    reverse(st);
    insertAtBottom(st, top);
}
static void insertAtBottom(java.util.Deque<Integer> st, int x) {
    if (st.isEmpty()) { st.push(x); return; }
    int top = st.pop();
    insertAtBottom(st, x);
    st.push(top);
}
```
O(n²) time, O(n) recursion stack.

## 6. Remove adjacent duplicates
```java
static String removeAdjacent(String s) {
    StringBuilder st = new StringBuilder();             // StringBuilder as a char stack
    for (char c : s.toCharArray()) {
        int n = st.length();
        if (n > 0 && st.charAt(n - 1) == c) st.deleteCharAt(n - 1);
        else st.append(c);
    }
    return st.toString();
}
// "abbaca" → "ca"
```

## Common mistakes
- **Operand order for `-` and `/`** in postfix: the first pop is the *right* operand.
- **Forgetting the final `isEmpty()` check** in bracket matching: `"(("` must be false.
- **Treating `^` as left-associative**: `2^3^2 = 2^9`, not `8^2`.

## Remember it
> **"Open → push, close → pop and match."**

## Mind map
```text
Stack problems
├── balanced symbols: push opens, pop on close, end empty
├── infix → postfix: precedence + associativity
├── postfix eval: numbers push, operator pops two (b then a)
├── queue from 2 stacks: amortized O(1)
├── reverse stack: recursion + insertAtBottom
└── adjacent duplicates: stack of chars
```

## Practice
Convert `(A+B)*C-D/E` to postfix.

**Solution**
```text
AB+C*DE/-
```

## Connects to
- Before: [Implementing a Stack](assets/stack_implementation.md)
- Next: [Monotonic Stack](assets/monotonic_stack.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 4 and 5, Stacks and Queues.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
