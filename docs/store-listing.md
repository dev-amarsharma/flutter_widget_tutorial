# Javagorithms — store listing

English copy for Google Play. The app is Android-only for now (no iOS project), so there is no
App Store section yet.

## Brand

| Field | Value |
| --- | --- |
| App name (under the icon) | Javagorithms |
| Store title | Javagorithms: DSA in Java |
| Short brand name | Javagorithms |
| Subtitle on splash and feature graphic | DSA in Java |
| Tagline | Learn · Practice · Level up |
| Android application ID | `digimonk.dsa.tutorial` |
| Primary category | Education |
| Tags (Play Console › Store settings) | Education, Programming, Computer science |

Availability checked on 2026-12-13 with Playwright (Google Play search and package page, App Store
search, US): no app titled "Javagorithms" or "Javagorithm" on either store, and
`digimonk.dsa.tutorial` returns 404 on Google Play (unused). Neither is reserved until the app is
created in Play Console. No trademark search has been done.

The store title adds "DSA in Java" so the listing is found by people searching for DSA and Java;
the name under the icon stays "Javagorithms" (`appName` and `materialAppTitle` in
`assets/app_config.json`, `android:label` in `AndroidManifest.xml`, splash title).

Earlier name: "DSA in Java". Dropped because Google Play already has "DSA in Java: Data
Structures" (Learn Simpli), which ranks first for most DSA searches.

## Google Play

### App name (30)

Javagorithms: DSA in Java

### Short description (80)

Data structures & algorithms in Java: lessons, mind maps, 750+ quiz questions.

### Full description (4000)

Master data structures and algorithms in Java, one clear lesson at a time.

Javagorithms is a structured course that takes you from Big-O basics to graphs, dynamic programming and string algorithms, with clean Java code for every idea.

94 lessons are organised into 13 guided tracks across 7 stages. A visual course mind map shows how every topic connects, so you always know what to learn next and why.

LEARN IT PROPERLY
Every lesson explains why the topic matters, walks through it step by step, and ends with a complexity table, common mistakes and a one-line takeaway you will remember.

REAL JAVA CODE
Study readable Java examples with syntax highlighting: linked lists, stacks, heaps, AVL trees, Dijkstra, KMP, knapsack and many more.

SEE THE BIG PICTURE
Explore the course mind map: stages, tracks, modules and "bridges" that link related ideas, for example recursion → dynamic programming. Each lesson has its own mind map and a practice question with a worked solution.

TEST YOURSELF
750+ quiz questions, each with an explanation. Track read status, quiz scores, streaks and daily challenges.

LEARN ANYWHERE
All lessons are bundled in the app and work offline.

TRACKS
• Algorithm Analysis: Big-O, Ω, Θ, loop analysis, Master theorem, amortized analysis
• Recursion & Backtracking: recursion trees, N-Queens, subsets and permutations
• Arrays & Linked Lists: singly, doubly and circular lists, classic list problems
• Stacks & Queues: expression evaluation, monotonic stacks, deques, sliding windows
• Trees: traversals, BSTs, AVL, red-black and B-trees, expression trees
• Heaps & Disjoint Sets: priority queues, heap problems, union-find
• Graph Algorithms: BFS, DFS, topological sort, Dijkstra, Bellman-Ford, MSTs
• Sorting: bubble to quick sort, heap sort, counting and radix sort
• Searching & Selection: binary search patterns, quickselect, median of medians
• Symbol Tables & Hashing: chaining, open addressing, Bloom filters
• String Algorithms: Rabin-Karp, KMP, Boyer-Moore, tries, suffix arrays
• Algorithm Design: greedy, divide and conquer, dynamic programming
• Complexity & Interview Tricks: P vs NP, bit manipulation, two pointers

WHO IT IS FOR
• Computer science students preparing for exams
• Developers preparing for coding interviews
• Java programmers who want solid algorithmic foundations
• Anyone who wants to think about problems like an engineer

Start free with the first four tracks. Upgrade to Pro to unlock every track, the code playground and an ad-free experience.

## Screenshot captions (used in the screenshots, in order)

1. Master DSA in Java — 94 lessons · 13 tracks · one clear path.
2. COURSE MAP — See how it all connects — 13 tracks, 7 stages, one mind map.
3. ROUTE — Follow a guided route — From Big-O to dynamic programming, stage by stage.
4. MODULES — Bite-size by design — Every track split into short, focused lessons.
5. LESSONS — Learn it properly — Why it matters, step by step, common mistakes.
6. JAVA CODE — Real Java for every idea — Linked lists to Dijkstra, highlighted.
7. QUIZZES — 750+ questions — Every answer explained.
8. PROGRESS — Keep your streak — Scores, streaks and daily challenges.

## Graphics

| Asset | Size | File |
| --- | --- | --- |
| App icon | 512 × 512 PNG | `docs/play_store_icon_512.png` |
| Feature graphic | 1024 × 500 PNG | `docs/play_console/feature_graphic_1024x500.png` (app screens in phone frames; the simpler text-only version is `assets/branding/play_store_banner.png`) |
| Phone screenshots | 8 × 1080 × 1920 JPG | `docs/store_screenshots/phone/` (upload in file order) |
| 7-inch tablet screenshots | 8 × 1260 × 2240 JPG | `docs/store_screenshots/tablet7/` |
| 10-inch tablet screenshots | 8 × 1440 × 2560 JPG | `docs/store_screenshots/tablet10/` |

The icon and the text-only banner come from `docs/app_icon_generator.py`. The screenshots are real app screens rendered from the Flutter widgets with sample progress, framed with the captions above.

## Keywords (internal, for copy and ASO)

data structures, algorithms, DSA, Java, coding interview, Big O, dynamic programming, graph
algorithms, sorting, recursion, learn programming, computer science

## In-app products

See `docs/play_console/README.md`.
