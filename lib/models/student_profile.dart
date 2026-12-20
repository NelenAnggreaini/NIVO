import 'nivo_avatar.dart';

class StudentProfile {
  const StudentProfile({
    required this.uid,
    required this.fullName,
    required this.avatarId,
  });

  final String uid;
  final String fullName;
  final String avatarId;

  factory StudentProfile.fromMap(String uid, Map<String, dynamic>? data) {
    final storedAvatarId = data?['avatarId'];
    return StudentProfile(
      uid: uid,
      fullName: data?['fullName'] is String ? data!['fullName'] as String : '',
      avatarId: NivoAvatar.byId(
        storedAvatarId is String ? storedAvatarId : null,
      ).id,
    );
  }
}
