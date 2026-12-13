# Sorting Basics

> **In one line:** sorting arranges items in order; algorithms are classified by comparisons, swaps, memory (in-place), stability, adaptivity and whether they compare keys at all.

**Module 1 · Basics** · ⏱ 8 min · Start here

## Why it matters
Sorted data makes searching (binary search), deduplication, merging and many greedy algorithms easy. Sorting is often the first step of a clever solution.

## What and why
**Sorting** puts elements in increasing (or decreasing) order. It matters because:
- Search becomes O(log n) instead of O(n).
- Duplicates, medians, ranges and closest pairs become trivial.
- Many algorithms (Kruskal, sweep lines, two pointers) assume sorted input.

## Classification
| Criterion | Meaning | Examples |
|---|---|---|
| Number of comparisons | Best / average / worst | Comparison sorts need Ω(n log n) |
| Number of swaps | Writes matter on flash memory | Selection sort does ≤ n − 1 swaps |
| Memory | **In-place** uses O(1) or O(log n) extra | Quick, heap, insertion are in-place; merge is not |
| Recursion | Recursive or iterative | Quick/merge recursive |
| **Stability** | Equal keys keep their original relative order | Merge, insertion, bubble are stable; quick, heap, selection are not |
| Adaptivity | Faster on nearly sorted input | Insertion sort: O(n) when sorted |
| Internal vs external | Fits in RAM or not | External merge sort for huge files |

## Stability example
```java
record Student(String name, int grade) {}

java.util.List<Student> s = new java.util.ArrayList<>(java.util.List.of(
    new Student("Asha", 90), new Student("Ravi", 85), new Student("Meera", 90)));
s.sort(java.util.Comparator.comparingInt(Student::grade));   // List.sort is stable (TimSort)
// Ravi 85, Asha 90, Meera 90   ← Asha stays before Meera
```
Stability lets you sort by several keys in passes: sort by name, then (stably) by grade.

## The comparison lower bound
Any comparison sort makes at least **log₂(n!) ≈ n log₂ n − 1.44n** comparisons in the worst case: a decision tree with n! leaves has height ≥ log₂(n!). So merge sort and heap sort are optimal among comparison sorts. **Counting, radix and bucket sort** beat this because they don't compare keys.

## Sorting in Java
```java
int[] a = {5, 2, 9, 1};
java.util.Arrays.sort(a);                       // primitives: dual-pivot quicksort (not stable, fine for primitives)

Integer[] b = {5, 2, 9, 1};
java.util.Arrays.sort(b, java.util.Collections.reverseOrder());   // objects: TimSort (stable)

java.util.List<String> words = new java.util.ArrayList<>(java.util.List.of("pear", "fig", "apple"));
words.sort(java.util.Comparator.comparingInt(String::length).thenComparing(java.util.Comparator.naturalOrder()));
// [fig, pear, apple]

int[] big = new int[1_000_000];
java.util.Arrays.parallelSort(big);             // multi-threaded for large arrays
```

## Comparable vs Comparator
```java
record Point(int x, int y) implements Comparable<Point> {
    public int compareTo(Point o) { return Integer.compare(x, o.x); }   // natural order
}
java.util.Comparator<Point> byY = java.util.Comparator.comparingInt(Point::y);  // alternative order
```
Contract: negative if less, 0 if equal, positive if greater. Must be consistent and transitive.

## Common mistakes
- **`return a - b;` in a comparator**: overflows for large values. Use `Integer.compare`.
- **Assuming `Arrays.sort(int[])` is stable**: it doesn't matter for primitives, but for objects use the `Object[]`/`List` sorts.
- **Sorting when you only need the top k**: a heap or quickselect is cheaper.

## Remember it
> **"Stable keeps ties in line; in-place keeps memory fine; n log n is the comparison line."**

## Mind map
```text
Sorting basics
├── why: search, dedupe, merge, greedy
├── classify: comparisons, swaps, in-place, stable, adaptive, internal/external
├── lower bound: Ω(n log n) for comparison sorts
├── non-comparison: counting, radix, bucket (linear)
└── Java: Arrays.sort (quick for primitives, TimSort for objects), List.sort, Comparator
```

## Practice
Sort strings by length descending, then alphabetically.

**Solution**
```java
words.sort(java.util.Comparator.comparingInt(String::length).reversed()
        .thenComparing(java.util.Comparator.naturalOrder()));
```

## Connects to
- Next: [Bubble Sort](assets/bubble_sort.md)
- Bridge to [Binary Search](assets/binary_search.md): Binary search needs sorted input

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 10, Sorting.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
