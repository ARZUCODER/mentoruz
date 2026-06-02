import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/auth/data/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- 1. GOOGLE ORQALI KIRISH ---
  Future<User?> signInWithGoogle() async {
    try {
      // Google oynasini ochish
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // Oyna yopilsa

      // Tokenlarni olish
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Credential yaratish
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Firebasega kirish
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      throw Exception("Google orqali kirishda xatolik: $e");
    }
  }

  // --- 2. EMAIL VA PAROL ORQALI RO'YXATDAN O'TISH ---
  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password
      );
      return credential.user;
    } catch (e) {
      throw Exception("Ro'yxatdan o'tishda xatolik: $e");
    }
  }

  // --- 3. FOYDALANUVCHI ROLINI SAQLASH ---
  // User birinchi marta kirganda Firestore'ga yozadi
  Future<void> saveUserRole(User user, String role) async {
    final userDoc = _firestore.collection('users').doc(user.uid);

    final snapshot = await userDoc.get();
    if (!snapshot.exists) {
      final newUser = UserModel(
        uid: user.uid,
        email: user.email!,
        displayName: user.displayName,
        photoUrl: user.photoURL,
        role: role,
      );
      await userDoc.set(newUser.toMap());
    }
  }

  // --- 4. MA'LUMOTLARNI YANGILASH ---
  Future<void> updateUserDetails(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // --- 5. BAZADAN USERNI OLISH ---
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // --- 6. CHIQISH (LOGOUT) ---
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      throw Exception("Chiqishda xatolik: $e");
    }
  }

  // --- 7. AKKAUNTNI O'CHIRISH (DELETE) ---
  // Ilova ichidan turib o'chirish uchun (Email/Parol so'ramaydi)
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;

    if (user != null) {
      try {
        // 1. Firestore'dan ma'lumotlarni o'chirish
        await _firestore.collection('users').doc(user.uid).delete();

        // 2. Google ulangan bo'lsa uzish
        if (await _googleSignIn.isSignedIn()) {
          await _googleSignIn.disconnect();
        }

        // 3. Userni o'zi o'chirish
        await user.delete();

      } on FirebaseAuthException catch (e) {
        // Agar user uzoq vaqt oldin kirgan bo'lsa, Firebase xavfsizlik uchun o'chirmaydi
        // Bunday holda 'requires-recent-login' xatosi qaytadi
        if (e.code == 'requires-recent-login') {
          throw Exception("Xavfsizlik sababli, iltimos, ilovadan chiqib, qaytadan kiring va urinib ko'ring.");
        }
        throw Exception("Xatolik yuz berdi: ${e.message}");
      } catch (e) {
        throw Exception("Hisobni o'chirishda xatolik: $e");
      }
    }
  }
}