# Data Structures & ADTs

> **In one line:** a data structure is a way to organise data so the operations you need are fast; an ADT is the promise of what those operations do, without saying how.

**Module 1 · What is DSA** · ⏱ 8 min · Start here

## Why it matters
Every program stores data and asks questions of it: *add this*, *find that*, *give me the smallest*. The same question can take one step or a million steps depending on how the data is laid out. Choosing the right data structure is usually the biggest performance decision you will make.

## Variables and data types
A **variable** is a name for a place that holds a value. A **data type** says what values are allowed and how many bits they use.

```java
int age = 25;            // 32-bit integer
double price = 9.99;     // 64-bit floating point
char grade = 'A';        // 16-bit Unicode character
boolean done = false;    // true or false
String name = "Asha";    // reference to an object
```

| Kind | Examples in Java | Defined by |
|---|---|---|
| Primitive (system-defined) | `int`, `long`, `double`, `char`, `boolean` | The language |
| User-defined | `class Point { int x, y; }` | You |

## What is a data structure?
A data structure is a particular way of **storing and organising** data so it can be used efficiently.

| Family | Elements are... | Examples |
|---|---|---|
| **Linear** | accessed in a sequence | Array, linked list, stack, queue |
| **Non-linear** | connected in a hierarchy or network | Tree, heap, graph, trie |

## Abstract Data Types (ADTs)
An **ADT** is a data type described only by its **operations** and their behaviour. In Java, an ADT maps naturally to an `interface`; a data structure is a `class` that implements it.

```java
// The ADT: what a stack promises
interface Stack<T> {
    void push(T item);   // add on top
    T pop();             // remove from top
    T peek();            // look at top
    boolean isEmpty();
}

// One data structure that keeps the promise
class ArrayStack<T> implements Stack<T> {
    private Object[] data = new Object[16];
    private int size = 0;

    public void push(T item) {
        if (size == data.length) data = java.util.Arrays.copyOf(data, size * 2);
        data[size++] = item;
    }
    @SuppressWarnings("unchecked")
    public T pop() {
        if (size == 0) throw new RuntimeException("Stack is empty");
        T top = (T) data[--size];
        data[size] = null;           // help the garbage collector
        return top;
    }
    @SuppressWarnings("unchecked")
    public T peek() { return size == 0 ? null : (T) data[size - 1]; }
    public boolean isEmpty() { return size == 0; }
}
```

The caller only needs the `Stack` interface. You could swap `ArrayStack` for a linked-list stack and nothing else would change.

## ADTs in the Java Collections Framework
| ADT (interface) | Common implementations |
|---|---|
| `List` | `ArrayList`, `LinkedList` |
| `Queue` / `Deque` | `ArrayDeque`, `LinkedList`, `PriorityQueue` |
| `Set` | `HashSet`, `TreeSet`, `LinkedHashSet` |
| `Map` | `HashMap`, `TreeMap`, `LinkedHashMap` |

## Common mistakes
- **Confusing the ADT with its implementation.** "List" is the promise; `ArrayList` and `LinkedList` keep it with very different costs.
- **Picking a structure before knowing the operations.** Write down the operations you need first, then choose.

## Remember it
> **"ADT = WHAT, data structure = HOW."** The interface is the menu; the class is the kitchen.

## Mind map
```text
Data organisation
├── Data types
│   ├── primitive: int, double, char, boolean
│   └── user-defined: classes
├── Data structures
│   ├── linear: array, linked list, stack, queue
│   └── non-linear: tree, heap, graph
└── ADT = operations + behaviour
    └── Java: interface (ADT) ← class (structure)
```

## Practice
1. Classify: queue, binary tree, array, graph, stack.
2. Write a `Queue<T>` ADT as a Java interface with four operations.

**Solution**
```java
// 1. Linear: queue, array, stack. Non-linear: binary tree, graph.
interface Queue<T> {
    void enqueue(T item);
    T dequeue();
    T front();
    boolean isEmpty();
}
```

## Connects to
- Next: [What Is an Algorithm?](assets/algorithms_intro.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
