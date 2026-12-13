# Arrays & Dynamic Arrays

> **In one line:** an array stores elements in one contiguous block so any index is reachable in O(1); a dynamic array (ArrayList) adds resizing by doubling.

**Module 1 · Arrays** · ⏱ 10 min · Start here

## Why it matters
Arrays are the foundation of almost every other structure: stacks, queues, heaps, hash tables and dynamic programming tables are all arrays underneath.

## Fixed-size arrays in Java
```java
int[] scores = new int[5];          // [0, 0, 0, 0, 0]
int[] primes = {2, 3, 5, 7, 11};
scores[2] = 90;                      // O(1) write
int third = primes[2];               // O(1) read → 5
int n = primes.length;               // length is a field, not a method
```
**Why O(1)?** Elements are contiguous and the same size, so the address is `base + index × elementSize`. One multiplication, one addition.

## Inserting and deleting shift elements
```java
// Insert value at index pos, shifting the rest right. Assumes size < a.length.
static int insertAt(int[] a, int size, int pos, int value) {
    for (int i = size; i > pos; i--) a[i] = a[i - 1];   // O(n − pos)
    a[pos] = value;
    return size + 1;
}

// Delete at index pos, shifting the rest left.
static int deleteAt(int[] a, int size, int pos) {
    for (int i = pos; i < size - 1; i++) a[i] = a[i + 1];
    return size - 1;
}
```

## Dynamic arrays (ArrayList)
A dynamic array keeps a backing array with extra **capacity**. When it is full, it allocates a bigger one (Java's `ArrayList` grows by ~1.5×) and copies everything.
```java
class IntList {
    private int[] data = new int[4];
    private int size;

    void add(int x) {
        if (size == data.length) data = java.util.Arrays.copyOf(data, data.length * 2);
        data[size++] = x;                       // amortized O(1)
    }
    int get(int i) {
        if (i < 0 || i >= size) throw new IndexOutOfBoundsException(i);
        return data[i];                         // O(1)
    }
    int size() { return size; }
}
```

## Complexity
| Operation | Static array | Dynamic array |
|---|---|---|
| Access by index | O(1) | O(1) |
| Search (unsorted) | O(n) | O(n) |
| Insert / delete at end | n/a | O(1) amortized |
| Insert / delete at front or middle | O(n) | O(n) |
| Wasted space | none | up to O(n) spare capacity |

## Arrays vs linked lists (preview)
| | Array | Linked list |
|---|---|---|
| Index access | O(1) | O(n) |
| Insert at front | O(n) | O(1) |
| Memory | Contiguous, cache-friendly | Scattered nodes, extra pointer per node |
| Size | Fixed (static) or resized | Grows one node at a time |

## 2D arrays
```java
int[][] grid = new int[3][4];      // 3 rows, 4 columns
grid[1][2] = 7;
for (int[] row : grid) System.out.println(java.util.Arrays.toString(row));
```
In Java a 2D array is an array of row arrays; rows may even have different lengths (jagged arrays).

## Useful `java.util.Arrays` methods
| Method | What it does | Cost |
|---|---|---|
| `Arrays.sort(a)` | Sort (dual-pivot quicksort for primitives) | O(n log n) |
| `Arrays.binarySearch(a, k)` | Search a sorted array | O(log n) |
| `Arrays.fill(a, v)` | Set all elements | O(n) |
| `Arrays.copyOf(a, len)` | Copy / resize | O(n) |
| `Arrays.equals(a, b)` | Compare contents | O(n) |

## Common mistakes
- **`a == b` to compare arrays.** That compares references; use `Arrays.equals`.
- **Off-by-one:** valid indices are `0 .. length − 1`.
- **`ArrayList.remove(0)` in a loop:** each call shifts everything → O(n²). Use `ArrayDeque` for front removals.
- **`Arrays.asList(intArray)`** gives a `List<int[]>`, not a `List<Integer>`.

## Remember it
> **"Arrays: Instant index, Shifting is slow."**

## Mind map
```text
Arrays
├── contiguous memory → O(1) index (base + i·size)
├── insert/delete middle → shift → O(n)
├── dynamic array (ArrayList)
│   ├── capacity vs size
│   └── grow by factor → amortized O(1) append
└── java.util.Arrays: sort, binarySearch, fill, copyOf, equals
```

## Practice
1. Rotate an array right by k positions in O(n) time and O(1) extra space.
2. Why is appending to an `ArrayList` amortized O(1) but inserting at index 0 O(n)?

**Solution**
```java
static void rotateRight(int[] a, int k) {
    int n = a.length; k %= n;
    reverse(a, 0, n - 1);      // reverse all
    reverse(a, 0, k - 1);      // reverse first k
    reverse(a, k, n - 1);      // reverse the rest
}
static void reverse(int[] a, int i, int j) {
    while (i < j) { int t = a[i]; a[i++] = a[j]; a[j--] = t; }
}
// 2. Appending only occasionally resizes; inserting at 0 always shifts all n elements.
```

## Connects to
- Next: [Singly Linked List](assets/singly_linked_list.md)
- Bridge to [Amortized Analysis](assets/amortized_analysis.md): Doubling makes append O(1) amortized

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 3, Linked Lists.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
