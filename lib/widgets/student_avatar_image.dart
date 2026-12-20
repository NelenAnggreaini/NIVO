import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/nivo_avatar.dart';
import '../models/student_profile.dart';
import '../services/student_profile_repository.dart';

class StudentProfileAvatar extends StatefulWidget {
  const StudentProfileAvatar({super.key, required this.uid, this.size = 42});

  final String uid;
  final double size;

  @override
  State<StudentProfileAvatar> createState() => _StudentProfileAvatarState();
}

class _StudentProfileAvatarState extends State<StudentProfileAvatar> {
  final _repository = StudentProfileRepository();
  late Stream<DocumentSnapshot<Map<String, dynamic>>> _profileStream;

  @override
  void initState() {
    super.initState();
    _watchProfile();
  }

  @override
  void didUpdateWidget(covariant StudentProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) _watchProfile();
  }

  void _watchProfile() {
    _profileStream = _repository.watchProfile(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileStream,
      builder: (context, snapshot) {
        final profile = StudentProfile.fromMap(
          widget.uid,
          snapshot.data?.data(),
        );
        return StudentAvatarImage(
          avatarId: profile.avatarId,
          size: widget.size,
        );
      },
    );
  }
}

class StudentAvatarImage extends StatelessWidget {
  const StudentAvatarImage({super.key, required this.avatarId, this.size = 96});

  final String avatarId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(width: size, height: size, child: _avatarAsset()),
    );
  }

  Widget _avatarAsset() {
    final avatar = NivoAvatar.byId(avatarId);
    if (avatar.assetPath.endsWith('.svg')) {
      return SvgPicture.asset(
        avatar.assetPath,
        fit: BoxFit.cover,
        semanticsLabel: avatar.name,
      );
    }
    return Image.asset(
      avatar.assetPath,
      fit: BoxFit.cover,
      semanticLabel: avatar.name,
    );
  }
}
