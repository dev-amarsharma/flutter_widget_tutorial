# Linear Search

> **In one line:** linear search checks elements one by one until it finds the key; O(n) for any list, and a sorted list lets you stop early once you pass the key.

**Module 1 · Searching** · ⏱ 6 min · Start here

## Why it matters
Linear search is the baseline every other search is compared with, and it is the right choice for small or unsorted data, linked lists and single queries.

## What is searching?
Searching finds an item with given properties in a collection. Why it matters: computers store huge amounts of data, and fast retrieval is the point of storing it.

## Types of searching
- Unordered linear search
- Sorted / ordered linear search
- Binary search
- Interpolation search
- Search trees (BST, AVL, B-trees)
- Hashing
- String searching (tries, suffix trees, KMP)

## Unordered linear search
```java
static int linearSearch(int[] a, int key) {
    for (int i = 0; i < a.length; i++) {
        if (a[i] == key) return i;
    }
    return -1;
}
```
| Case | Comparisons |
|---|---|
| Best (first element) | 1 |
| Average (present, random position) | (n + 1)/2 |
| Worst / absent | n |

Time **O(n)**, space O(1).

## Sorted (ordered) linear search
If the array is sorted, stop as soon as an element exceeds the key:
```java
static int sortedLinearSearch(int[] a, int key) {
    for (int i = 0; i < a.length && a[i] <= key; i++) {
        if (a[i] == key) return i;
    }
    return -1;                     // passed where key would be
}
```
Still O(n) in the worst case, but unsuccessful searches end earlier on average. (For sorted arrays, binary search is far better.)

## Sentinel linear search
Place the key at the end to remove the bounds check from the loop:
```java
static int sentinelSearch(int[] a, int key) {
    int n = a.length;
    if (n == 0) return -1;
    int last = a[n - 1];
    a[n - 1] = key;                // sentinel
    int i = 0;
    while (a[i] != key) i++;
    a[n - 1] = last;               // restore
    return (i < n - 1 || last == key) ? i : -1;
}
```
Saves one comparison per iteration; a micro-optimisation.

## Searching objects in Java
```java
java.util.List<String> names = java.util.List.of("Asha", "Ravi", "Meera");
int idx = names.indexOf("Ravi");                       // linear, uses equals()
boolean has = names.contains("Zoe");                   // linear
java.util.Optional<String> first = names.stream().filter(s -> s.startsWith("M")).findFirst();
```
Objects are compared with `equals`, so override `equals` and `hashCode` together in your classes.

## Move-to-front / transpose heuristics
For repeated searches on a list, move a found element to the front (or one step forward). Frequently searched items become fast to find: a self-organising list.

## Common mistakes
- **Using `==` for Strings or objects** instead of `equals`.
- **Running linear search in a loop over n queries** → O(n²); sort once and binary-search, or use a `HashSet`.

## Remember it
> **"Check every door until it opens."**

## Mind map
```text
Linear search
├── unordered: O(n), works on anything
├── ordered: stop once a[i] > key
├── sentinel: drop the bounds check
├── self-organising: move-to-front, transpose
└── many queries? sort + binary search or hash
```

## Practice
Find the last occurrence of a key with linear search.

**Solution**
```java
static int lastIndexOf(int[] a, int key) {
    for (int i = a.length - 1; i >= 0; i--) if (a[i] == key) return i;
    return -1;
}
```

## Connects to
- Next: [Binary Search](assets/binary_search.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 11 and 12, Searching; Selection Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
