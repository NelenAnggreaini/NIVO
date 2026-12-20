import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/nivo_avatar.dart';
import '../models/student_profile.dart';
import '../services/student_profile_repository.dart';
import '../widgets/student_avatar_image.dart';
import '../widgets/student_account_info_section.dart';
import '../widgets/student_name_edit_dialog.dart';
import 'nivo_avatar_picker_screen.dart';

const _nivoInk = Color(0xFF182B49);
const _nivoBlue = Color(0xFF4169E1);

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({
    super.key,
    required this.user,
    required this.onLogout,
    this.repository,
  });

  final User user;
  final Future<void> Function() onLogout;
  final StudentProfileRepository? repository;

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  late final StudentProfileRepository _repository;
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _profileStream;
  late Future<void> _profileReady;
  bool _isSaving = false;
  bool _isLoggingOut = false;
  bool _isLogoutConfirmationOpen = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StudentProfileRepository();
    _profileStream = _repository.watchProfile(widget.user.uid);
    _profileReady = _repository.ensureProfile(widget.user);
  }

  Future<void> _retryProfileLoad() async {
    setState(() => _profileReady = _repository.ensureProfile(widget.user));
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editName(String currentName) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => StudentNameEditDialog(initialName: currentName),
    );
    if (newName == null || newName == currentName || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _repository.updateFullName(widget.user, newName);
      _showMessage('Nama profil berhasil diperbarui.');
    } on FirebaseException catch (error) {
      _showMessage(
        'Nama belum berhasil disimpan: ${error.message ?? error.code}',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _chooseAvatar(StudentProfile profile) async {
    final avatar = await Navigator.of(context).push<NivoAvatar>(
      MaterialPageRoute<NivoAvatar>(
        builder: (_) =>
            NivoAvatarPickerScreen(selectedAvatarId: profile.avatarId),
      ),
    );
    if (avatar == null || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _repository.selectAvatar(widget.user, avatar);
      _showMessage('Avatar ${avatar.name} berhasil dipilih.');
    } on FirebaseException catch (error) {
      _showMessage(
        'Avatar belum berhasil disimpan: ${error.message ?? error.code}',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    if (_isSaving || _isLogoutConfirmationOpen) return;

    setState(() => _isLogoutConfirmationOpen = true);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x664A4A74),
      builder: (_) => const StudentLogoutConfirmationDialog(),
    );
    if (!mounted) return;
    setState(() => _isLogoutConfirmationOpen = false);
    if (confirmed != true) return;

    setState(() {
      _isSaving = true;
      _isLoggingOut = true;
    });
    try {
      await widget.onLogout();
    } on FirebaseAuthException catch (error) {
      _showMessage('Logout gagal: ${error.message ?? error.code}');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _isLoggingOut = false;
        });
      }
    }
  }

  Widget _buildProfile(StudentProfile profile) {
    final fullName = profile.fullName.trim().isNotEmpty
        ? profile.fullName.trim()
        : widget.user.displayName?.trim().isNotEmpty == true
        ? widget.user.displayName!.trim()
        : 'Nama belum diatur';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFE6E8FF)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7774B5).withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F1FF),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFDCE2FF),
                        width: 3,
                      ),
                    ),
                    child: StudentAvatarImage(
                      key: const Key('student-profile-avatar'),
                      avatarId: profile.avatarId,
                      size: 96,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8EEFF),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      fullName,
                      key: const Key('student-profile-name'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _nivoInk,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            StudentAccountInfoSection(
              email: widget.user.email ?? 'Tidak diketahui',
              creationTime: widget.user.metadata.creationTime,
            ),
            const SizedBox(height: 16),
            _ProfileActionTile(
              icon: Icons.badge_outlined,
              title: 'Ubah Nama',
              subtitle: 'Nama ini digunakan pada sapaan beranda',
              onTap: _isSaving ? null : () => _editName(fullName),
            ),
            const SizedBox(height: 11),
            _ProfileActionTile(
              icon: Icons.face_retouching_natural_rounded,
              title: 'Pilih Avatar NIVO',
              subtitle: 'Gunakan salah satu karakter bawaan',
              onTap: _isSaving ? null : () => _chooseAvatar(profile),
            ),
            const SizedBox(height: 11),
            _ProfileActionTile(
              icon: Icons.logout_rounded,
              title: 'Logout',
              subtitle: 'Keluar dari akun siswa',
              onTap: _isSaving || _isLogoutConfirmationOpen ? null : _logout,
            ),
            if (_isSaving) ...[
              const SizedBox(height: 18),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(
                _isLoggingOut ? 'Mengeluarkan akun...' : 'Menyimpan profil...',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64738B), fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3FF),
      appBar: AppBar(
        title: const Text(
          'Profil Siswa',
          style: TextStyle(
            color: _nivoInk,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: _nivoInk,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF7F8FF), Color(0xFFEEF0FF)],
                ),
              ),
            ),
          ),
          const Positioned(
            top: 24,
            right: -24,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x66DCE5FF),
                size: 82,
              ),
            ),
          ),
          const Positioned(
            top: 250,
            left: -34,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x55DCE5FF),
                size: 76,
              ),
            ),
          ),
          const Positioned(
            bottom: 30,
            right: -28,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x66DCE5FF),
                size: 86,
              ),
            ),
          ),
          FutureBuilder<void>(
            future: _profileReady,
            builder: (context, readySnapshot) {
              if (readySnapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Profil tidak dapat dimuat: ${readySnapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _retryProfileLoad,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (readySnapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: _profileStream,
                builder: (context, profileSnapshot) {
                  if (profileSnapshot.hasError) {
                    return Center(
                      child: Text(
                        'Profil tidak dapat diperbarui: '
                        '${profileSnapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  if (!profileSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final profile = StudentProfile.fromMap(
                    widget.user.uid,
                    profileSnapshot.data?.data(),
                  );
                  return _buildProfile(profile);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class StudentLogoutConfirmationDialog extends StatelessWidget {
  const StudentLogoutConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('student-logout-confirmation'),
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFE7E8FC)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF454A85).withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0FF),
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFF657BDD),
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Yakin ingin keluar?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _nivoInk,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Apakah kamu yakin ingin keluar dari akun NIVO? '
                'Tenang, seluruh progres dan perjalanan belajarmu tetap '
                'tersimpan. Kamu bisa kembali kapan saja!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64738B),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      key: const Key('student-logout-cancel'),
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF0F1FF),
                        foregroundColor: _nivoInk,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('student-logout-confirm'),
                      onPressed: () => Navigator.of(context).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF687FDC),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Ya, Keluar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8E9FA)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7774B5).withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: _nivoBlue, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _nivoInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64738B),
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: _nivoInk,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
