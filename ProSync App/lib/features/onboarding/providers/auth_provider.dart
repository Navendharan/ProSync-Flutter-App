import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Model for user data from Firestore
class UserModel {
  final String uid;
  final String name;
  final String email;
  final int xp;
  final int streak;
  final DateTime lastCompletedDay;
  final int completedTasks;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.xp,
    required this.streak,
    required this.lastCompletedDay,
    required this.completedTasks,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: data['uid'] ?? '',
      name: data['name'] ?? 'No Name',
      email: data['email'] ?? '',
      xp: data['xp'] ?? 0,
      streak: data['streak'] ?? 0,
      lastCompletedDay: (data['lastCompletedDay'] as Timestamp? ??
              Timestamp.fromDate(DateTime(1970)))
          .toDate(),
      completedTasks: data['completedTasks'] ?? 0,
    );
  }
}

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  User? _user;
  UserModel? _userModel;
  StreamSubscription<DocumentSnapshot>? _userSubscription;

  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // NEW: Expose the auth state stream directly
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Helper function to calculate the total XP needed to reach a certain level
  int _xpForLevel(int level) {
    if (level <= 1) return 0;
    return (50 * (level - 1) * level);
  }

  // Getters for profile stats
  int get level {
    if (_userModel == null || _userModel!.xp == 0) return 1;
    int currentLevel = 1;
    while (true) {
      if (_userModel!.xp < _xpForLevel(currentLevel + 1)) {
        return currentLevel;
      }
      currentLevel++;
    }
  }

  int get xp => _userModel?.xp ?? 0;
  int get streak => _userModel?.streak ?? 0;
  int get completedTasks => _userModel?.completedTasks ?? 0;

  int get xpForNextLevel => _xpForLevel(level + 1);
  int get xpForCurrentLevel => _xpForLevel(level);

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    print("Auth State Changed: ${user?.uid}");
    _user = user; // Ensure local user is always in sync
    if (user == null) {
      _userModel = null;
      _userSubscription?.cancel();
      notifyListeners();
    } else {
      _userSubscription?.cancel();
      _userSubscription = _firestore
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen((snapshot) {
        if (snapshot.exists) {
          _userModel = UserModel.fromFirestore(snapshot);
        } else {
          _userModel = null;
        }
        notifyListeners();
      }, onError: (e) {
        print("Error fetching user model: $e");
        notifyListeners();
      });
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    print("Attempting sign in for: $email");
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final normalizedEmail = email.trim().toLowerCase();

      // Capture result
      final userCredential = await _auth
          .signInWithEmailAndPassword(
              email: normalizedEmail, password: password)
          .timeout(const Duration(seconds: 15));

      // FIX: Manually set user immediately to prevent race conditions
      _user = userCredential.user;

      print("Sign in successful");
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      print("FirebaseAuthException: ${e.code}");
      _errorMessage = _getFriendlyErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } on TimeoutException catch (_) {
      print("Sign in timed out");
      _errorMessage = "Connection timed out. Please check your internet.";
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      print("Unknown error: $e");
      _errorMessage = "An unexpected error occurred.";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp(String email, String password, String name) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final normalizedEmail = email.trim().toLowerCase();

      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
              email: normalizedEmail, password: password);

      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(name);

        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'name': name,
          'email': normalizedEmail,
          'xp': 0,
          'streak': 0,
          'lastCompletedDay': Timestamp.fromDate(DateTime(1970)),
          'completedTasks': 0,
        });

        await userCredential.user!.reload();
        _user = _auth.currentUser; // FIX: Set user immediately
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getFriendlyErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> addXp(int amount) async {
    if (_user == null || _userModel == null) return;

    final today = DateTime.now();
    final lastCompletion = _userModel!.lastCompletedDay;
    final isSameDay = DateUtils.isSameDay(lastCompletion, today);

    if (isSameDay) {
      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .update({'xp': FieldValue.increment(amount)});
      return;
    }

    final yesterday = today.subtract(const Duration(days: 1));
    final isConsecutive = DateUtils.isSameDay(lastCompletion, yesterday);
    int newStreak = isConsecutive ? _userModel!.streak + 1 : 1;

    if (!isConsecutive && !isSameDay) {
      newStreak = 1;
    }

    await _firestore.collection('users').doc(_user!.uid).update({
      'xp': FieldValue.increment(amount),
      'streak': newStreak,
      'lastCompletedDay': Timestamp.now(),
    });
  }

  Future<void> signOut() async {
    await _userSubscription?.cancel();
    _userModel = null;
    await _auth.signOut();
  }

  String _getFriendlyErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak.';
      default:
        return 'An error occurred ($code). Please try again.';
    }
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
