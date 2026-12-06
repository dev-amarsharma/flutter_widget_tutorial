# Cloud Firestore

> **In one line:** Firestore is a NoSQL cloud database of *collections* of *documents*; you read once with `get()` or live with `snapshots()`, and it works offline and syncs automatically.

**Module 2 · Services** · ⏱ 13 min · After: Firebase Setup, Streams

## Why it matters
Chat, shared lists, leaderboards and synced progress need data in the cloud that updates in real time on every device. Firestore gives you that with a few lines and no server code.

## Data model
```text
users (collection)
└── {uid} (document) { name: 'Asha', xp: 420 }
    └── progress (sub-collection)
        └── {lessonId} { done: true, score: 5, at: Timestamp }
```
Documents hold fields (string, number, bool, map, array, timestamp, geopoint, reference), up to 1 MB.

## Write
```dart
final db = FirebaseFirestore.instance;

await db.collection('users').doc(uid).set({'name': 'Asha', 'xp': 0});       // create/overwrite
await db.collection('users').doc(uid).update({'xp': FieldValue.increment(10)}); // partial
await db.collection('users').doc(uid).collection('progress').doc('streams').set({
  'done': true,
  'at': FieldValue.serverTimestamp(),
}, SetOptions(merge: true));
final ref = await db.collection('notes').add({'text': 'Hi'});                // auto id
await db.collection('notes').doc(ref.id).delete();
```

## Read once vs live
```dart
final doc = await db.collection('users').doc(uid).get();
final name = doc.data()?['name'] as String?;

final topPlayers = db
    .collection('users')
    .orderBy('xp', descending: true)
    .limit(10)
    .snapshots();                                   // Stream<QuerySnapshot>

StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
  stream: topPlayers,
  builder: (context, s) {
    if (!s.hasData) return const CircularProgressIndicator();
    final docs = s.data!.docs;
    return ListView(children: [
      for (final d in docs) ListTile(title: Text(d['name'] as String), trailing: Text('${d['xp']}')),
    ]);
  },
);
```
Queries: `where('level', isEqualTo: 'beginner')`, `whereIn`, `arrayContains`, `orderBy`, `limit`, `startAfterDocument` (pagination). Composite queries may need an index – the error message contains a link to create it.

## Typed models with withConverter
```dart
final lessons = db.collection('lessons').withConverter<Lesson>(
  fromFirestore: (snap, _) => Lesson.fromJson(snap.data()!),
  toFirestore: (lesson, _) => lesson.toJson(),
);
final all = (await lessons.get()).docs.map((d) => d.data()).toList();
```

## Security rules (essential)
```text
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

## Costs and performance
You pay per document read/write. Listen to small, limited queries; avoid reading whole collections; denormalise data you show together.

## Common mistakes
- **Open rules (`allow read, write: if true`)** in production.
- **Re-creating the `snapshots()` stream in `build`** – store it.
- **Deep nested arrays** for data you query – use sub-collections.

## Remember it
> **"Collections hold documents; get once, snapshots live; rules guard all."**

## Mind map
```text
Firestore
├── Model: collection → document → fields / sub-collection
├── Write: set (merge) · update · add · delete · FieldValue
├── Read: get() once · snapshots() live
├── Query: where · orderBy · limit · cursors · indexes
├── Types: withConverter<T>
├── Offline cache · realtime sync
└── Security rules · pay per read/write
```

## Practice
Stream the current user's completed lesson ids from `users/{uid}/progress` where `done == true`.

**Solution**
```dart
Stream<List<String>> doneLessons(String uid) => FirebaseFirestore.instance
    .collection('users').doc(uid).collection('progress')
    .where('done', isEqualTo: true)
    .snapshots()
    .map((s) => s.docs.map((d) => d.id).toList());
```

## Connects to
- Next track: [Debugging and DevTools](assets/debugging_devtools.md)
- Before: [Streams](assets/streams.md), [JSON and Model Classes](assets/json_parsing.md).

## Reference
- FlutterFire Firestore: https://firebase.google.com/docs/firestore/quickstart
- Security rules: https://firebase.google.com/docs/firestore/security/get-started
