import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/nivo_avatar.dart';

class StudentProfileRepository {
  StudentProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _profileDocument(String uid) =>
      _firestore.collection('users').doc(uid);

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchProfile(String uid) =>
      _profileDocument(uid).snapshots();

  Future<void> createProfile(User user, String fullName) async {
    final name = fullName.trim();
    await user.updateDisplayName(name);
    await _profileDocument(user.uid).set({
      'uid': user.uid,
      'fullName': name,
      'email': user.email ?? '',
      'photoType': 'avatar',
      'avatarId': NivoAvatar.defaultAvatar.id,
      'photoUrl': null,
      'storagePath': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> ensureProfile(User user) async {
    final document = _profileDocument(user.uid);
    final snapshot = await document.get();
    final data = snapshot.data();
    if (!snapshot.exists) {
      await document.set(_defaultProfileData(user));
      return;
    }

    final existingData = data ?? <String, dynamic>{};
    final displayName = user.displayName?.trim();
    final hasValidAvatar = NivoAvatar.all.any(
      (avatar) => avatar.id == existingData['avatarId'],
    );
    final missingFields = <String, dynamic>{
      if (existingData['uid'] != user.uid) 'uid': user.uid,
      if (existingData['fullName'] is! String ||
          displayName != null &&
              displayName.isNotEmpty &&
              existingData['fullName'] != displayName)
        'fullName': displayName ?? '',
      if (existingData['email'] != (user.email ?? ''))
        'email': user.email ?? '',
      if (existingData['photoType'] != 'avatar') 'photoType': 'avatar',
      if (!hasValidAvatar)
        'avatarId': NivoAvatar.defaultAvatar.id,
      if (!existingData.containsKey('photoUrl') ||
          existingData['photoUrl'] != null)
        'photoUrl': null,
      if (!existingData.containsKey('storagePath') ||
          existingData['storagePath'] != null)
        'storagePath': null,
    };
    if (missingFields.isEmpty) return;
    missingFields['updatedAt'] = FieldValue.serverTimestamp();
    await document.set(missingFields, SetOptions(merge: true));
  }

  Map<String, dynamic> _defaultProfileData(User user) => {
    'uid': user.uid,
    'fullName': user.displayName?.trim() ?? '',
    'email': user.email ?? '',
    'photoType': 'avatar',
    'avatarId': NivoAvatar.defaultAvatar.id,
    'photoUrl': null,
    'storagePath': null,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Future<void> updateFullName(User user, String fullName) async {
    final name = fullName.trim();
    await user.updateDisplayName(name);
    await _profileDocument(user.uid).set({
      'uid': user.uid,
      'fullName': name,
      'email': user.email ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> selectAvatar(User user, NivoAvatar avatar) async {
    await _profileDocument(user.uid).set({
      'uid': user.uid,
      'fullName': user.displayName?.trim() ?? '',
      'email': user.email ?? '',
      'photoType': 'avatar',
      'avatarId': avatar.id,
      'photoUrl': null,
      'storagePath': null,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
