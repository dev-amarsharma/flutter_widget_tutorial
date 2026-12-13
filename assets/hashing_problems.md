# Hashing Problems

> **In one line:** hash maps and sets turn many O(n²) problems into O(n): first repeated or unique character, two-sum, subarray sums, longest consecutive sequence, anagram groups and LRU caches.

**Module 3 · Applied** · ⏱ 14 min · After: Bloom Filters

## Why it matters
"Can I remember what I've seen?" is the question hashing answers in O(1). Spotting that turns brute-force double loops into single passes.

## 1. First repeated character
```java
static Character firstRepeated(String s) {
    java.util.Set<Character> seen = new java.util.HashSet<>();
    for (char c : s.toCharArray()) if (!seen.add(c)) return c;
    return null;
}
// "abzddab" → 'd'
```

## 2. First non-repeated character
```java
static Character firstUnique(String s) {
    java.util.Map<Character, Integer> count = new java.util.LinkedHashMap<>();   // keeps order
    for (char c : s.toCharArray()) count.merge(c, 1, Integer::sum);
    for (var e : count.entrySet()) if (e.getValue() == 1) return e.getKey();
    return null;
}
// "abzddab" → 'z'
```

## 3. Remove duplicates while keeping order
```java
static String dedupe(String s) {
    StringBuilder sb = new StringBuilder();
    java.util.Set<Character> seen = new java.util.HashSet<>();
    for (char c : s.toCharArray()) if (seen.add(c)) sb.append(c);
    return sb.toString();
}
```

## 4. Subarray with sum k (prefix sums + map)
```java
static int countSubarraysWithSum(int[] a, int k) {
    java.util.Map<Integer, Integer> prefixCount = new java.util.HashMap<>();
    prefixCount.put(0, 1);                         // empty prefix
    int sum = 0, count = 0;
    for (int x : a) {
        sum += x;
        count += prefixCount.getOrDefault(sum - k, 0);   // earlier prefix that makes a k-sum
        prefixCount.merge(sum, 1, Integer::sum);
    }
    return count;
}
// {1, 1, 1}, k = 2 → 2
```
Works with negative numbers, unlike the sliding window.

## 5. Longest consecutive sequence (O(n))
```java
static int longestConsecutive(int[] a) {
    java.util.Set<Integer> set = new java.util.HashSet<>();
    for (int x : a) set.add(x);
    int best = 0;
    for (int x : set) {
        if (set.contains(x - 1)) continue;         // only start at sequence beginnings
        int len = 1;
        while (set.contains(x + len)) len++;
        best = Math.max(best, len);
    }
    return best;
}
// {100, 4, 200, 1, 3, 2} → 4 (1, 2, 3, 4)
```

## 6. Group anagrams
```java
static java.util.Collection<java.util.List<String>> groupAnagrams(String[] words) {
    java.util.Map<String, java.util.List<String>> groups = new java.util.HashMap<>();
    for (String w : words) {
        char[] cs = w.toCharArray();
        java.util.Arrays.sort(cs);                 // canonical key
        groups.computeIfAbsent(new String(cs), k -> new java.util.ArrayList<>()).add(w);
    }
    return groups.values();
}
// {"eat","tea","tan","ate","nat","bat"} → [eat, tea, ate], [tan, nat], [bat]
```

## 7. Intersection of two arrays / common elements
Put one array in a `HashSet`, scan the other: O(m + n).

## 8. Is array B a subset of A?
Count A's elements in a map, then decrement for each element of B; any count below zero → not a subset.

## 9. LRU cache with O(1) get/put
Hash map for lookup + doubly linked list for recency. In Java: `LinkedHashMap` with `accessOrder = true` and `removeEldestEntry` (see Doubly Linked List lesson).

## 10. Isomorphic strings
Map each char of s to t and t to s; a conflict means not isomorphic ("egg"/"add" ✓, "foo"/"bar" ✗).

## Complexity pattern
| Brute force | With hashing |
|---|---|
| O(n²) pair checks | O(n) time, O(n) space |
| O(n log n) sort-based | O(n) average |

## Common mistakes
- **Using `HashMap` when order matters** (first unique) → use `LinkedHashMap` or a second pass over the string.
- **Forgetting `prefixCount.put(0, 1)`** misses subarrays that start at index 0.
- **Using a `char[]` as a map key**: arrays use identity hashing. Convert to `String` or use `Arrays.toString`.

## Remember it
> **"Seen it before? Ask the hash."**

## Mind map
```text
Hashing problems
├── HashSet: first repeat, dedupe, intersection, longest consecutive
├── HashMap counts: first unique (LinkedHashMap), subset, anagrams
├── prefix sum + map: subarray sum = k (handles negatives)
├── canonical keys: sorted letters, char counts
├── LRU: HashMap + doubly linked list
└── watch: array keys use identity, order needs LinkedHashMap
```

## Practice
Check whether any two elements in an array are exactly `d` apart.

**Solution**
```java
static boolean pairWithDiff(int[] a, int d) {
    java.util.Set<Integer> seen = new java.util.HashSet<>();
    for (int x : a) {
        if (seen.contains(x - d) || seen.contains(x + d)) return true;
        seen.add(x);
    }
    return false;
}
```

## Connects to
- Before: [Bloom Filters](assets/bloom_filters.md)

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapters 13 and 14, Symbol Tables; Hashing.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
