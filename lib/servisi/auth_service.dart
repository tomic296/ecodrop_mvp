import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get user => _auth.authStateChanges();

  Future<User?> signUp(String email, String password, String ime, String prezime) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), 
        password: password
      );
      
      if (result.user != null) {
        await _db.collection('korisnici').doc(result.user!.uid).set({
          'ime': ime.trim(),
          'prezime': prezime.trim(),
          'email': email.trim(),
          'reciklirano_ambalaza': 0,
          'broj_limenki':0,
          'broj_pet':0,
          'poeni': 0,
          'datum_registracije': FieldValue.serverTimestamp(),
        });
      }
      return result.user;
    } catch (e) {
      return null;
    }
  }

  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(), 
        password: password
      );
      return result.user;
    } catch (e) {
      return null;
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> reciklirajOba({required int brojPet, required int brojLimenki}) async {
  User? user = _auth.currentUser;
  if (user != null) {
    double noviPoeni = (brojPet * 1.5) + (brojLimenki * 2.0);

    DocumentReference userDoc = _db.collection('korisnici').doc(user.uid);

    return _db.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(userDoc);
      if (!snapshot.exists) return;

      var data = snapshot.data() as Map<String, dynamic>;

      double trenutniPoeni = (data['poeni'] ?? 0).toDouble();
      int trenutnoAmbalaza = data['reciklirano_ambalaza'] ?? 0;
      int trenutnoLimenki = data['broj_limenki'] ?? 0;
      int trenutnoPet = data['broj_pet'] ?? 0;

      transaction.update(userDoc, {
        'poeni': trenutniPoeni + noviPoeni,
        'reciklirano_ambalaza': trenutnoAmbalaza+1,
        'broj_limenki': trenutnoLimenki + brojLimenki,
        'broj_pet': trenutnoPet + brojPet,
      });
    });
  }
}
}