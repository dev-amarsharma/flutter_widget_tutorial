# Javagorithms: DSA in Java

Flutter app for learning **data structures and algorithms**, with every example in **Java**: structured lessons, a course mind map, quizzes and progress tracking.

## Overview

- 94 lessons in 13 tracks and 7 stages, from Big-O analysis to graphs, dynamic programming and string algorithms
- Every lesson has "why it matters", Java code, complexity tables, common mistakes, a one-line takeaway, a mind map and a practice question with a solution
- 758 quiz questions with explanations (one quiz per lesson)
- Course mind map (`assets/curriculum_map.json`): stages, track modules and cross-track "bridges"
- Lessons unlock in order (prerequisites); the first four tracks are free, the rest are Pro
- Progress, streaks and quiz scores stored on device; AdMob ads and Play Billing for Pro

Lesson content is original writing, organised after the chapters of *Data Structures and Algorithms Made Easy in Java* (Narasimha Karumanchi). The Java examples are written for the app and compile on Java 17+.

## Tracks

| Stage | Tracks |
|---|---|
| 1. Think like an analyst | Algorithm Analysis |
| 2. Think recursively | Recursion & Backtracking |
| 3. Line things up | Arrays & Linked Lists, Stacks & Queues |
| 4. Branch out | Trees, Heaps & Disjoint Sets |
| 5. Order & find | Sorting, Searching & Selection, Symbol Tables & Hashing |
| 6. Connect & match | Graph Algorithms, String Algorithms |
| 7. Design like a pro | Algorithm Design, Complexity & Interview Tricks |

## Project layout

- App config (name, theme, Pro plans, free tracks): `assets/app_config.json`
- Topic manifest (tracks, order, prerequisites): `assets/topics_manifest.json`
- Lessons and quizzes: `assets/<topic_id>.md`, `assets/<topic_id>_quiz.json`
- Branding and store graphics: `assets/branding/`, `docs/play_store_icon_512.png`
- Store listing text: `docs/store-listing.md`
- Icon generator (launcher icons for every density, Play icon, feature graphic): `python3 docs/app_icon_generator.py`
- Android package: `digimonk.dsa.tutorial`

## Before releasing

- Register `digimonk.dsa.tutorial` in Firebase and replace `android/app/google-services.json` (the Google Services Gradle plugin needs a client for this package).
- Create AdMob ad units for this app and update `lib/config/ad_config.dart` and the `APPLICATION_ID` in `AndroidManifest.xml`.
- Create the in-app products listed in `docs/play_console/` (see its README) in Play Console.
