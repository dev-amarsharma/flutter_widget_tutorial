# Firebase Authentication

> **In one line:** `firebase_auth` signs users in (email, Google, Apple, phone, anonymous) and exposes the current user as a stream, so a `StreamBuilder` can switch between sign-in and home screens.

**Module 2 · Services** · ⏱ 13 min · After: Firebase Setup, StreamBuilder

## Why it matters
Accounts let users sync progress across devices and keep data private. Firebase handles passwords, tokens, email verification and providers securely – you never store passwords yourself.

## Setup
```text
flutter pub add firebase_auth
```
Enable the sign-in methods in **Firebase console → Authentication → Sign-in method**.

## Auth service
```dart
class AuthService {
  final _auth = FirebaseAuth.instance;

  Stream<User?> get userChanges => _auth.authStateChanges(); // null = signed out
  User? get currentUser => _auth.currentUser;

  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();
}
```

## Login gate
```dart
StreamBuilder<User?>(
  stream: auth.userChanges,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return snapshot.hasData ? const HomeScreen() : const SignInScreen();
  },
);
```
The user stays signed in across restarts; the stream fires on sign-in and sign-out. (With go_router, use `redirect` + `refreshListenable` instead.)

## Friendly errors
```dart
try {
  await auth.signIn(email, password);
} on FirebaseAuthException catch (e) {
  final message = switch (e.code) {
    'invalid-credential' || 'wrong-password' || 'user-not-found' => 'Email or password is incorrect.',
    'invalid-email' => 'That email address looks wrong.',
    'email-already-in-use' => 'An account already exists for that email.',
    'weak-password' => 'Use at least 6 characters.',
    'too-many-requests' => 'Too many attempts. Try again later.',
    'network-request-failed' => 'You are offline.',
    _ => 'Sign-in failed. Please try again.',
  };
  showError(message);
}
```

## Google & Apple sign-in
Use `google_sign_in` / `sign_in_with_apple` to get a credential, then `FirebaseAuth.instance.signInWithCredential(credential)`. On the web, `signInWithPopup(GoogleAuthProvider())` works directly. Apple requires *Sign in with Apple* if you offer other social logins on iOS.

## User data
`User` has `uid`, `email`, `displayName`, `photoURL`, `emailVerified`. Store app-specific profile data in Firestore under `users/{uid}`.

## Common mistakes
- **Checking `currentUser` once at start** instead of listening – misses sign-out from elsewhere.
- **Showing raw exception text.**
- **Using the email as the database key** – emails change; use `uid`.

## Remember it
> **"Listen to the user stream; uid is the key; translate error codes."**

## Mind map
```text
Firebase Auth
├── Providers: email/password · Google · Apple · phone · anonymous
├── API: createUser… · signIn… · signOut · sendPasswordResetEmail
├── State: authStateChanges() → StreamBuilder gate / router redirect
├── Errors: FirebaseAuthException.code → friendly text
└── User: uid · email · emailVerified → profile in Firestore users/{uid}
```

## Practice
Add anonymous sign-in for a "Try without account" button.

**Solution**
```dart
Future<void> tryAnonymously() => FirebaseAuth.instance.signInAnonymously();
// Later, link a real account with user.linkWithCredential(credential).
```

## Connects to
- Next: [Cloud Firestore](assets/cloud_firestore.md)
- Before: [StreamBuilder](assets/streambuilder.md), [go_router](assets/go_router_basics.md).

## Reference
- FlutterFire Auth: https://firebase.google.com/docs/auth/flutter/start
