import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/student_profile_repository.dart';

const _savedLoginEmailsKey = 'nivo_saved_login_emails';
const _maxSavedLoginEmails = 5;

class StudentAuthScreen extends StatefulWidget {
  const StudentAuthScreen({super.key, required this.auth});

  final FirebaseAuth? auth;

  @override
  State<StudentAuthScreen> createState() => _StudentAuthScreenState();
}

class _StudentAuthScreenState extends State<StudentAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  List<String> _savedEmails = [];
  bool _isRegistering = false;
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _showEmailSuggestions = false;
  bool _emailHistoryUnavailable = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
    unawaited(_loadSavedEmails());
  }

  @override
  void dispose() {
    _emailController.removeListener(_onEmailChanged);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  List<String> get _matchingSavedEmails {
    final query = _emailController.text.trim().toLowerCase();
    if (_isRegistering || !_showEmailSuggestions || query.isEmpty) {
      return const [];
    }
    return _savedEmails
        .where((email) => email.toLowerCase().contains(query))
        .take(_maxSavedLoginEmails)
        .toList();
  }

  void _onEmailChanged() {
    if (!mounted) return;
    setState(() => _showEmailSuggestions = true);
  }

  Future<void> _loadSavedEmails() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedEmails = preferences.getStringList(_savedLoginEmailsKey) ?? [];
      if (!mounted) return;
      setState(() => _savedEmails = _uniqueEmails(savedEmails));
    } on PlatformException {
      if (mounted) setState(() => _emailHistoryUnavailable = true);
    } on MissingPluginException {
      if (mounted) setState(() => _emailHistoryUnavailable = true);
    }
  }

  Future<bool> _rememberEmail(String email) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedEmails = _uniqueEmails([
        email.trim(),
        ...?preferences.getStringList(_savedLoginEmailsKey),
      ]);
      final saved = await preferences.setStringList(
        _savedLoginEmailsKey,
        savedEmails,
      );
      if (mounted) {
        setState(() {
          _savedEmails = savedEmails;
          _emailHistoryUnavailable = !saved;
        });
      }
      return saved;
    } on PlatformException {
      if (mounted) setState(() => _emailHistoryUnavailable = true);
      return false;
    } on MissingPluginException {
      if (mounted) setState(() => _emailHistoryUnavailable = true);
      return false;
    }
  }

  List<String> _uniqueEmails(Iterable<String> emails) {
    final uniqueEmails = <String>[];
    final seen = <String>{};
    for (final email in emails) {
      final trimmedEmail = email.trim();
      if (trimmedEmail.isEmpty || !seen.add(trimmedEmail.toLowerCase())) {
        continue;
      }
      uniqueEmails.add(trimmedEmail);
      if (uniqueEmails.length == _maxSavedLoginEmails) break;
    }
    return uniqueEmails;
  }

  void _selectSavedEmail(String email) {
    _emailController.value = TextEditingValue(
      text: email,
      selection: TextSelection.collapsed(offset: email.length),
    );
    setState(() => _showEmailSuggestions = false);
    FocusScope.of(context).requestFocus(_passwordFocusNode);
  }

  void _useAnotherAccount() {
    _emailController.clear();
    setState(() => _showEmailSuggestions = false);
    FocusScope.of(context).requestFocus(_emailFocusNode);
  }

  Future<void> _submit() async {
    if (widget.auth == null) {
      setState(() => _errorMessage = 'Autentikasi Firebase belum tersedia.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isRegistering) {
        final credential = await widget.auth!.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        final user = credential.user;
        if (user == null) {
          setState(() => _errorMessage = 'Akun siswa tidak berhasil dibuat.');
          return;
        }
        await StudentProfileRepository().createProfile(
          user,
          _nameController.text.trim(),
        );
      } else {
        await widget.auth!.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }

      final emailWasRemembered = await _rememberEmail(
        _emailController.text.trim(),
      );
      if (mounted) {
        if (!emailWasRemembered) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Login berhasil, tetapi email tidak dapat disimpan untuk rekomendasi.',
              ),
            ),
          );
        }
        TextInput.finishAutofillContext(shouldSave: true);
        Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = _messageForAuthError(error.code));
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = error.plugin == 'cloud_firestore'
              ? 'Akun dibuat, tetapi profil belum tersimpan. Coba login kembali.'
              : 'Profil siswa belum berhasil disimpan. Coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _messageForAuthError(String code) => switch (code) {
    'invalid-email' => 'Format email belum valid.',
    'user-disabled' => 'Akun ini dinonaktifkan.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Email atau kata sandi tidak sesuai.',
    'email-already-in-use' => 'Email sudah terdaftar. Silakan login.',
    'weak-password' => 'Kata sandi harus terdiri dari minimal 6 karakter.',
    'operation-not-allowed' =>
      'Login email dan kata sandi belum diaktifkan di Firebase.',
    'network-request-failed' =>
      'Koneksi internet bermasalah. Periksa koneksi lalu coba lagi.',
    'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
    _ => 'Autentikasi gagal. Periksa data lalu coba lagi.',
  };

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text.trim();
    if (widget.auth == null) {
      setState(() => _errorMessage = 'Autentikasi Firebase belum tersedia.');
      return;
    }
    if (email.isEmpty) {
      setState(() => _errorMessage = 'Masukkan email untuk pemulihan akun.');
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _errorMessage = 'Masukkan format email yang valid.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await widget.auth!.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Jika email terdaftar, tautan pemulihan akan segera dikirim.',
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        final message = switch (error.code) {
          'network-request-failed' =>
            'Koneksi internet bermasalah. Periksa koneksi lalu coba lagi.',
          'too-many-requests' => 'Terlalu banyak permintaan. Coba lagi nanti.',
          _ => 'Email pemulihan belum berhasil dikirim. Coba lagi.',
        };
        setState(() => _errorMessage = message);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _isValidEmail(String email) =>
      email.contains('@') && email.contains('.');

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    const borderColor = Color(0xFFDCE2F2);
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF5978E8)),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFCFCFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF718AF0), width: 1.6),
      ),
    );
  }

  Widget _buildEmailSuggestions(List<String> emails) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E8FA)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667BD9).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var index = 0; index < emails.length; index++)
            InkWell(
              key: Key('student-auth-saved-email-$index'),
              onTap: () => _selectSavedEmail(emails[index]),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: Color(0xFF7185DD),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        emails[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF182B49),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.north_west_rounded,
                      color: Color(0xFF929AB3),
                      size: 17,
                    ),
                  ],
                ),
              ),
            ),
          const Divider(height: 1, color: Color(0xFFE9ECF7)),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              key: const Key('student-auth-use-another-account'),
              onPressed: _useAnotherAccount,
              child: const Text(
                'Gunakan akun lain',
                style: TextStyle(
                  color: Color(0xFF4169E1),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E9FF),
            borderRadius: BorderRadius.circular(26),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, color: Color(0xFF4169E1), size: 35),
              SizedBox(width: 8),
              Text(
                'NIVO',
                style: TextStyle(
                  color: Color(0xFF182B49),
                  fontSize: 25,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                _isRegistering
                    ? 'Mulai belajar bersama NIVO!'
                    : 'Selamat datang kembali!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF182B49),
                  fontSize: 25,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Positioned(
              left: 0,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFF7F98FF),
                size: 18,
              ),
            ),
            const Positioned(
              right: 0,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFF7F98FF),
                size: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _isRegistering
              ? 'Buat akun untuk melanjutkan belajar dan menyimpan progresmu di NIVO.'
              : 'Masuk ke akunmu untuk melanjutkan belajar dan melihat progresmu di NIVO.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF687593),
            fontSize: 15,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isRegistering ? 'Registrasi Siswa' : 'Login Siswa';
    final savedEmailSuggestions = _matchingSavedEmails;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF182B49),
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF182B49),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF2F3FF),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF5F6FF), Color(0xFFEEF0FF)],
                ),
              ),
            ),
          ),
          const Positioned(
            top: 16,
            right: -25,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x66D9E3FF),
                size: 88,
              ),
            ),
          ),
          const Positioned(
            top: 290,
            left: -35,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x66D9E3FF),
                size: 86,
              ),
            ),
          ),
          const Positioned(
            bottom: 8,
            right: -28,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x66D9E3FF),
                size: 86,
              ),
            ),
          ),
          const Positioned(
            top: 340,
            right: 22,
            child: IgnorePointer(
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFD66E),
                size: 22,
              ),
            ),
          ),
          const Positioned(
            bottom: 100,
            left: 24,
            child: IgnorePointer(
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFFFFD66E),
                size: 17,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBrandHeader(),
                      const SizedBox(height: 17),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Image.asset(
                                'assets/characters/bunny/melompat senang.png',
                                key: const Key('student-auth-bunny'),
                                width: 100,
                                height: 164,
                                fit: BoxFit.contain,
                                semanticLabel: 'Bunny NIVO mengintip',
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 100),
                            child: Container(
                              key: const Key('student-auth-form-card'),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: const Color(0xFFE4E7F7),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF667BD9)
                                        .withValues(alpha: 0.12),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: AutofillGroup(
                                onDisposeAction: AutofillContextAction.cancel,
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        _isRegistering
                                            ? 'Buat akun siswa NIVO'
                                            : 'Masuk untuk mulai belajar',
                                        style: const TextStyle(
                                          color: Color(0xFF182B49),
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        _isRegistering
                                            ? 'Daftar untuk mengakses materi dan menyimpan progres belajar.'
                                            : 'Gunakan email dan kata sandi untuk mengakses materi serta menyimpan progres belajar.',
                                        style: const TextStyle(
                                          color: Color(0xFF687593),
                                          fontSize: 14,
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: 19),
                                      if (_isRegistering) ...[
                                        TextFormField(
                                          key: const Key(
                                            'student-auth-full-name',
                                          ),
                                          controller: _nameController,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          textInputAction: TextInputAction.next,
                                          autofillHints: const [
                                            AutofillHints.name,
                                          ],
                                          maxLength: 80,
                                          decoration: _inputDecoration(
                                            label: 'Nama lengkap',
                                            hint: 'Masukkan nama lengkap',
                                            icon: Icons.badge_outlined,
                                          ),
                                          validator: (value) {
                                            if (!_isRegistering) {
                                              return null;
                                            }
                                            final name = value?.trim() ?? '';
                                            if (name.length < 2) {
                                              return 'Nama minimal 2 karakter.';
                                            }
                                            return null;
                                          },
                                        ),
                                        const SizedBox(height: 13),
                                      ],
                                      TextFormField(
                                        key: const Key('student-auth-email'),
                                        controller: _emailController,
                                        focusNode: _emailFocusNode,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: _isRegistering
                                            ? const [AutofillHints.email]
                                            : const [AutofillHints.username],
                                        decoration: _inputDecoration(
                                          label: 'Email',
                                          hint: 'Masukkan email kamu',
                                          icon: Icons.email_outlined,
                                        ),
                                        validator: (value) {
                                          final email = value?.trim() ?? '';
                                          if (email.isEmpty) {
                                            return 'Email wajib diisi.';
                                          }
                                          if (!_isValidEmail(email)) {
                                            return 'Masukkan format email yang valid.';
                                          }
                                          return null;
                                        },
                                        onFieldSubmitted: (_) => FocusScope.of(
                                          context,
                                        ).requestFocus(_passwordFocusNode),
                                      ),
                                      if (savedEmailSuggestions.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        _buildEmailSuggestions(
                                          savedEmailSuggestions,
                                        ),
                                      ],
                                      if (_emailHistoryUnavailable) ...[
                                        const SizedBox(height: 7),
                                        const Text(
                                          'Rekomendasi email tidak tersedia saat ini; kamu tetap bisa login manual atau lewat Password Manager browser.',
                                          style: TextStyle(
                                            color: Color(0xFF7A8298),
                                            fontSize: 12,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 15),
                                      TextFormField(
                                        key: const Key('student-auth-password'),
                                        controller: _passwordController,
                                        focusNode: _passwordFocusNode,
                                        obscureText: !_isPasswordVisible,
                                        textInputAction: TextInputAction.done,
                                        autofillHints: [
                                          _isRegistering
                                              ? AutofillHints.newPassword
                                              : AutofillHints.password,
                                        ],
                                        decoration: _inputDecoration(
                                          label: 'Kata sandi',
                                          hint: 'Masukkan kata sandi',
                                          icon: Icons.lock_outline_rounded,
                                          suffixIcon: IconButton(
                                            key: const Key(
                                              'student-auth-toggle-password',
                                            ),
                                            tooltip: _isPasswordVisible
                                                ? 'Sembunyikan kata sandi'
                                                : 'Tampilkan kata sandi',
                                            onPressed: () => setState(
                                              () => _isPasswordVisible =
                                                  !_isPasswordVisible,
                                            ),
                                            icon: Icon(
                                              _isPasswordVisible
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                              color: const Color(0xFF7185DD),
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          final password = value ?? '';
                                          if (password.isEmpty) {
                                            return 'Kata sandi wajib diisi.';
                                          }
                                          if (_isRegistering &&
                                              password.length < 6) {
                                            return 'Kata sandi minimal 6 karakter.';
                                          }
                                          return null;
                                        },
                                        onFieldSubmitted: (_) => _submit(),
                                      ),
                                      if (!_isRegistering) ...[
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            key: const Key(
                                              'student-auth-forgot-password',
                                            ),
                                            onPressed: _isLoading
                                                ? null
                                                : _sendPasswordReset,
                                            style: TextButton.styleFrom(
                                              foregroundColor: const Color(
                                                0xFF4169E1,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 8,
                                                  ),
                                            ),
                                            child: const Text(
                                              'Lupa kata sandi?',
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (_errorMessage != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          _errorMessage!,
                                          key: const Key('student-auth-error'),
                                          style: const TextStyle(
                                            color: Color(0xFFAA3A3A),
                                            fontSize: 13,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 11),
                                      SizedBox(
                                        height: 54,
                                        child: FilledButton(
                                          key: const Key('student-auth-submit'),
                                          onPressed: _isLoading
                                              ? null
                                              : _submit,
                                          style: FilledButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF4169E1,
                                            ),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(17),
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          child: _isLoading
                                              ? const SizedBox(
                                                  width: 22,
                                                  height: 22,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                      ),
                                                )
                                              : Text(
                                                  _isRegistering
                                                      ? 'Daftar'
                                                      : 'Login',
                                                ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Divider(
                                        height: 1,
                                        color: Color(0xFFE8EAF5),
                                      ),
                                      const SizedBox(height: 7),
                                      TextButton(
                                        key: const Key(
                                          'student-auth-toggle-mode',
                                        ),
                                        onPressed: _isLoading
                                            ? null
                                            : () => setState(() {
                                                _isRegistering =
                                                    !_isRegistering;
                                                _errorMessage = null;
                                                _showEmailSuggestions = false;
                                              }),
                                        child: _isRegistering
                                            ? const Text(
                                                'Sudah punya akun? Login',
                                                style: TextStyle(
                                                  color: Color(0xFF4169E1),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              )
                                            : const Text.rich(
                                                TextSpan(
                                                  style: TextStyle(
                                                    color: Color(0xFF687593),
                                                    fontSize: 15,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text:
                                                          'Belum punya akun? ',
                                                    ),
                                                    TextSpan(
                                                      text: 'Registrasi',
                                                      style: TextStyle(
                                                        color: Color(
                                                          0xFF4169E1,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
