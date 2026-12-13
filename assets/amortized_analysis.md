# Amortized Analysis

> **In one line:** amortized analysis averages the cost of a worst-case sequence of operations, so rare expensive steps are paid for by many cheap ones.

**Module 3 · Recurrences** · ⏱ 10 min · After: Master Theorem

## Why it matters
`ArrayList.add` sometimes copies the whole array, which is O(n). Yet the docs say it runs in "amortized constant time". Amortized analysis explains why that claim is honest.

## Amortized vs average
| | Average case | Amortized |
|---|---|---|
| Assumes | Random inputs | Nothing about inputs |
| Guarantees | Expected cost | Worst-case cost of a whole **sequence** |

Amortized analysis is still a **worst-case** guarantee, just spread across a sequence.

## Example: dynamic array doubling
```java
class DynamicArray {
    private int[] data = new int[1];
    private int size = 0;

    void add(int x) {
        if (size == data.length) {                       // full
            data = java.util.Arrays.copyOf(data, 2 * size); // copy: O(size)
        }
        data[size++] = x;                                // O(1)
    }
}
```
Insert n items starting from capacity 1. Copies happen at sizes 1, 2, 4, 8, ..., n/2:
```text
copies = 1 + 2 + 4 + ... + n/2 < n
total  = n (writes) + n (copies) < 2n  = O(n)
amortized per add = O(n)/n = O(1)
```

**What if we grew by +1 each time?** Copies = 1 + 2 + 3 + ... + n = O(n²), so O(n) per add. Doubling (or any constant factor, Java uses ×1.5) is the key.

## Three methods
1. **Aggregate**: total cost of n operations ÷ n (as above).
2. **Accounting (banker's)**: charge each cheap operation a little extra "credit" and save it to pay for the expensive ones. Charge each `add` 3 units: 1 for writing, 2 saved for its future copy and for copying an older element.
3. **Potential**: define a potential function Φ on the data structure; amortized cost = actual cost + ΔΦ.

## Example: a stack with multipop
```java
void multiPop(java.util.Deque<Integer> stack, int k) {
    while (k-- > 0 && !stack.isEmpty()) stack.pop();
}
```
One `multiPop` can cost O(n). But each element is pushed once and popped at most once, so any sequence of n push / pop / multiPop operations costs O(n) total: **O(1) amortized**.

## Example: sort once, query many
Finding the k-th smallest by sorting costs O(n log n). If you then answer n queries, each costs O(1) after the sort. Average per query: O(n log n / n) = O(log n).

## Where you meet it in Java
| Operation | Worst single op | Amortized |
|---|---|---|
| `ArrayList.add(x)` | O(n) (resize) | O(1) |
| `ArrayDeque.addLast(x)` | O(n) (resize) | O(1) |
| `HashMap.put(k, v)` | O(n) (rehash) | O(1) expected |
| Union-Find with path compression | O(log n) | ~O(α(n)) |

## Common mistakes
- **Thinking amortized means "usually fast".** It is a hard guarantee over any sequence, not luck.
- **Using amortized bounds for real-time code.** A single resize can still pause; if you must never pause, pre-size: `new ArrayList<>(expectedSize)`.

## Remember it
> **"Pay a little now, never be broke later."** Cheap operations save credit for the rare expensive one.

## Mind map
```text
Amortized analysis
├── worst case over a SEQUENCE (not random inputs)
├── methods: aggregate · accounting · potential
├── examples
│   ├── dynamic array doubling → O(1) add
│   ├── multipop stack → O(1)
│   └── hash table rehash → O(1) put
└── grow by a factor, never by +1
```

## Practice
1. A dynamic array triples instead of doubling. Is `add` still O(1) amortized?
2. A binary counter is incremented n times. Each increment flips trailing 1s to 0. What is the amortized cost per increment?

**Solution**
```text
1. Yes. Copies = 1 + 3 + 9 + ... < 1.5n → O(n) total → O(1) amortized.
2. Bit 0 flips n times, bit 1 n/2 times, bit 2 n/4 ... total < 2n → O(1) amortized.
```

## Connects to
- Before: [Master Theorem](assets/master_theorem.md)
- Bridge to [Arrays & Dynamic Arrays](assets/arrays_basics.md): Doubling makes append O(1) amortized

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 1, Introduction (analysis of algorithms).
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
