# String Problems

> **In one line:** classic string problems — reversal, anagrams, palindromes, longest common prefix, longest substring without repeats, run-length encoding and string rotation — use two pointers, counting arrays, sliding windows and StringBuilder.

**Module 2 · String structures** · ⏱ 15 min · After: Suffix Trees & Arrays

## Why it matters
Strings are the most common interview input. A small toolbox solves most questions in linear time.

## Toolbox
| Tool | Use |
|---|---|
| `StringBuilder` | Build strings in O(n) (avoid `+=` in loops) |
| `int[26]` / `int[128]` counts | Anagrams, frequencies |
| Two pointers | Reverse, palindromes |
| Sliding window + map/set | Longest substring with a constraint |
| Expand around centre | Longest palindromic substring |

## 1. Reverse words in a sentence
```java
static String reverseWords(String s) {
    String[] words = s.trim().split("\\s+");
    StringBuilder sb = new StringBuilder();
    for (int i = words.length - 1; i >= 0; i--) {
        sb.append(words[i]);
        if (i > 0) sb.append(' ');
    }
    return sb.toString();
}
// "  the sky  is blue " → "blue is sky the"
```

## 2. Anagram check (counting)
```java
static boolean isAnagram(String a, String b) {
    if (a.length() != b.length()) return false;
    int[] count = new int[26];
    for (int i = 0; i < a.length(); i++) {
        count[a.charAt(i) - 'a']++;
        count[b.charAt(i) - 'a']--;
    }
    for (int c : count) if (c != 0) return false;
    return true;
}
```

## 3. Valid palindrome (ignore non-alphanumerics)
```java
static boolean isPalindrome(String s) {
    for (int i = 0, j = s.length() - 1; i < j; i++, j--) {
        while (i < j && !Character.isLetterOrDigit(s.charAt(i))) i++;
        while (i < j && !Character.isLetterOrDigit(s.charAt(j))) j--;
        if (Character.toLowerCase(s.charAt(i)) != Character.toLowerCase(s.charAt(j))) return false;
    }
    return true;
}
// "A man, a plan, a canal: Panama" → true
```

## 4. Longest palindromic substring (expand around centre, O(n²))
```java
static String longestPalindrome(String s) {
    int bestL = 0, bestR = 0;
    for (int c = 0; c < s.length(); c++) {
        for (int[] lr : new int[][] { {c, c}, {c, c + 1} }) {     // odd and even centres
            int l = lr[0], r = lr[1];
            while (l >= 0 && r < s.length() && s.charAt(l) == s.charAt(r)) { l--; r++; }
            if (r - l - 1 > bestR - bestL) { bestL = l + 1; bestR = r; }
        }
    }
    return s.substring(bestL, bestR);
}
// "babad" → "bab"
```
(Manacher's algorithm does it in O(n).)

## 5. Longest substring without repeating characters (sliding window)
```java
static int longestUnique(String s) {
    int[] last = new int[128];
    java.util.Arrays.fill(last, -1);
    int best = 0;
    for (int left = 0, right = 0; right < s.length(); right++) {
        char c = s.charAt(right);
        if (last[c] >= left) left = last[c] + 1;    // jump past the previous occurrence
        last[c] = right;
        best = Math.max(best, right - left + 1);
    }
    return best;
}
// "abcabcbb" → 3 ("abc")
```

## 6. Longest common prefix
```java
static String lcp(String[] words) {
    if (words.length == 0) return "";
    String prefix = words[0];
    for (String w : words)
        while (!w.startsWith(prefix)) prefix = prefix.substring(0, prefix.length() - 1);
    return prefix;
}
// {"flower", "flow", "flight"} → "fl"
```

## 7. Is one string a rotation of another?
```java
static boolean isRotation(String a, String b) {
    return a.length() == b.length() && (a + a).contains(b);
}
// "waterbottle", "erbottlewat" → true
```

## 8. Run-length encoding
```java
static String rle(String s) {
    StringBuilder sb = new StringBuilder();
    for (int i = 0; i < s.length(); ) {
        int j = i;
        while (j < s.length() && s.charAt(j) == s.charAt(i)) j++;
        sb.append(s.charAt(i)).append(j - i);
        i = j;
    }
    return sb.toString();
}
// "aaabccdddd" → "a3b1c2d4"
```

## 9. All permutations / interleavings
Backtracking (see Backtracking lessons): n! permutations.

## 10. Edit distance, LCS
Dynamic programming over two strings (see DP on Sequences).

## Common mistakes
- **`s1 == s2`** compares references; use `equals`.
- **String concatenation in loops** → O(n²).
- **`c - 'a'` on uppercase or non-letters** → negative index. Normalise first.

## Remember it
> **"Count, point, slide, build."**

## Mind map
```text
String problems
├── StringBuilder for building
├── counts (int[26]): anagrams, frequencies
├── two pointers: reverse, palindrome check
├── expand around centre: longest palindrome (Manacher O(n))
├── sliding window: longest unique substring
├── tricks: rotation via a+a, LCP by shrinking, RLE
└── DP: edit distance, LCS
```

## Practice
Reverse the characters of each word but keep word order: "Let's code" → "s'teL edoc".

**Solution**
```java
static String reverseEachWord(String s) {
    String[] w = s.split(" ");
    for (int i = 0; i < w.length; i++) w[i] = new StringBuilder(w[i]).reverse().toString();
    return String.join(" ", w);
}
```

## Connects to
- Before: [Suffix Trees & Arrays](assets/suffix_trees.md)
- Bridge to [Tries](assets/tries.md): Prefix queries on many words

## Reference
- *Data Structures and Algorithms Made Easy in Java* by Narasimha Karumanchi, Chapter 15, String Algorithms.
- Java SE API docs: https://docs.oracle.com/en/java/javase/21/docs/api/
