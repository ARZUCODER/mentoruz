import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/data/models/user_model.dart';

class PairingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Bola uchun: Unikal kod yaratish va bazaga saqlash
  Future<String> generatePairingCode(String childUid) async {
    String code = _generateRandomCode();

    // Kodni users collectionga yozamiz
    await _firestore.collection('users').doc(childUid).update({
      'pairingCode': code,
    });

    // Tezkor qidiruv uchun alohida 'pairing_codes' collectioni
    await _firestore.collection('pairing_codes').doc(code).set({
      'childUid': childUid,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return code;
  }

  // Ota-ona uchun: Kod orqali bolani topish va bog'lash
  Future<bool> linkChildToParent(String parentUid, String code) async {
    try {
      // 1. Kodni tekshirish
      final codeDoc = await _firestore.collection('pairing_codes').doc(code).get();

      if (!codeDoc.exists) return false;

      String childUid = codeDoc.get('childUid');

      // 2. Ota-onaning ro'yxatiga bolani qo'shish
      await _firestore.collection('users').doc(parentUid).update({
        'childrenIds': FieldValue.arrayUnion([childUid])
      });

      // 3. Bolaning profiliga ota-onani biriktirish
      await _firestore.collection('users').doc(childUid).update({
        'parentId': parentUid,
        'pairingCode': null, // Kodni o'chirib tashlaymiz (xavfsizlik uchun)
      });

      // 4. Kodni bazadan o'chirish
      await _firestore.collection('pairing_codes').doc(code).delete();

      return true;
    } catch (e) {
      return false;
    }
  }

  String _generateRandomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return String.fromCharCodes(Iterable.generate(
        6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
  }
}