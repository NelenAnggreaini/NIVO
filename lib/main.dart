import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'models/evaluation_question.dart';
import 'models/learning_material.dart';
import 'data/learning_materials.dart';
import 'data/evaluation_questions.dart';
import 'screens/student_auth_screen.dart';
import 'screens/student_profile_screen.dart';
import 'widgets/student_avatar_image.dart';

export 'models/evaluation_question.dart';
export 'models/learning_material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = FirebaseAuth.instance;
  final user = auth.currentUser;
  final progressState = user == null
      ? MaterialProgressState.guest()
      : await MaterialProgressState.load(userId: user.uid);
  runApp(NivoApp(auth: auth, progressState: progressState));
}

class NivoApp extends StatefulWidget {
  const NivoApp({super.key, this.auth, this.progressState});

  static const Color ink = Color(0xFF182B49);
  static const Color blue = Color(0xFF4169E1);
  static const Color mint = Color(0xFF63D6BD);
  final FirebaseAuth? auth;
  final MaterialProgressState? progressState;

  @override
  State<NivoApp> createState() => _NivoAppState();
}

class _NivoAppState extends State<NivoApp> {
  late final MaterialProgressState _progressState;
  late final bool _ownsProgressState;
  String? _activeUserId;
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _ownsProgressState = widget.progressState == null;
    _progressState = widget.progressState ?? MaterialProgressState.guest();
    _activeUserId = widget.auth?.currentUser?.uid;
    _authSubscription = widget.auth?.authStateChanges().listen(
      _handleAuthChange,
    );
  }

  void _handleAuthChange(User? user) {
    if (_activeUserId == user?.uid) return;
    _activeUserId = user?.uid;
    unawaited(_progressState.switchUser(user?.uid));
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    if (_ownsProgressState) _progressState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NIVO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: NivoApp.blue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFF),
        fontFamily: 'Roboto',
      ),
      home: SplashScreen(progressState: _progressState, auth: widget.auth),
    );
  }
}

void _pushStudentAuthentication(BuildContext context, FirebaseAuth? auth) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => StudentAuthScreen(auth: auth)),
  );
}

bool _canEvaluateMaterial({
  required LearningMaterial material,
  required int? materialIndex,
  required MaterialProgressState? progressState,
}) {
  final index = materialIndex ?? learningMaterials.indexOf(material);
  return progressState != null &&
      index >= 0 &&
      progressState.allSubtopicsRead(index, material.subtopics.length);
}

void _showProgressSaveError(
  BuildContext context,
  Object error,
  StackTrace stackTrace,
) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'NIVO learning progress',
      context: ErrorDescription('while saving student progress'),
    ),
  );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Progress gagal disimpan. Coba lagi.')),
  );
}

class _EvaluationReadRequirementScreen extends StatelessWidget {
  const _EvaluationReadRequirementScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _materialAppBar(title),
      body: _MaterialPageBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE7EAF7)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF687CCB).withValues(alpha: 0.1),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _learningCharacter(title, size: 96),
                  const SizedBox(height: 12),
                  const Text(
                    'Selesaikan semua submateri sebelum memulai evaluasi.',
                    key: Key('evaluation-reading-required'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF64738B), fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.progressState, this.auth});

  final MaterialProgressState progressState;
  final FirebaseAuth? auth;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;
  bool _navigationStarted = false;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(seconds: 3), _openHome);
  }

  void _openHome() {
    if (!mounted || _navigationStarted) return;
    _navigationStarted = true;
    _navigationTimer?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainNavigationScreen(
          progressState: widget.progressState,
          auth: widget.auth,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Stack(
        key: const Key('splash-screen-stack'),
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('splash-full-screen-background'),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFF4F0FF),
                      Color(0xFFF8F5FF),
                      Color(0xFFF8F5FF),
                    ],
                    stops: [0, 0.9, 1],
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final decorationScale = (constraints.maxWidth / 390)
                        .clamp(0.85, 1.15)
                        .toDouble();
                    final height = constraints.maxHeight;
                    return Stack(
                      children: [
                        Positioned(
                          top: -50 * decorationScale,
                          left: -48 * decorationScale,
                          child: Icon(
                            Icons.cloud_rounded,
                            color: const Color(0xFFD8D3FA),
                            size: 170 * decorationScale,
                          ),
                        ),
                        Positioned(
                          top: 35 * decorationScale,
                          right: 20 * decorationScale,
                          child: Icon(
                            Icons.star_rounded,
                            color: const Color(0xFFFFD978),
                            size: 34 * decorationScale,
                          ),
                        ),
                        Positioned(
                          top: height * 0.225,
                          left: 18 * decorationScale,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: const Color(0xFFB4A7F2),
                            size: 25 * decorationScale,
                          ),
                        ),
                        Positioned(
                          right: -54 * decorationScale,
                          bottom: height * 0.2,
                          child: Icon(
                            Icons.cloud_rounded,
                            color: const Color(0xFFE4DEFF),
                            size: 170 * decorationScale,
                          ),
                        ),
                        Positioned(
                          left: -54 * decorationScale,
                          bottom: height * 0.02,
                          child: Icon(
                            Icons.cloud_rounded,
                            color: const Color(0xFFDCD6FB),
                            size: 190 * decorationScale,
                          ),
                        ),
                        Positioned(
                          right: 42 * decorationScale,
                          bottom: height * 0.044,
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            color: const Color(0xFFB8AEF2),
                            size: 20 * decorationScale,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact =
                      constraints.maxHeight < 680 || constraints.maxWidth < 360;
                  final verticalPadding = compact ? 12.0 : 22.0;
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 18 : 28,
                      vertical: verticalPadding,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 560),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) => Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 14 * (1 - value)),
                              child: child,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: compact ? 2 : 8),
                              SizedBox(height: compact ? 66 : 78),
                              const SizedBox(height: 2),
                              Text(
                                'NIVO',
                                style: TextStyle(
                                  color: const Color(0xFF4F5487),
                                  fontSize: compact ? 42 : 52,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: compact ? 5 : 7,
                                  height: 1.05,
                                ),
                              ),
                              SizedBox(height: compact ? 12 : 18),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 14 : 22,
                                  vertical: compact ? 13 : 17,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  borderRadius: BorderRadius.circular(34),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF8A81C1)
                                          .withValues(alpha: 0.08),
                                      blurRadius: 18,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'Belajar Logika,\nKuasai Pemrograman',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFF4F5487),
                                    fontSize: compact ? 18 : 22,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SizedBox(height: compact ? 8 : 14),
                              _SplashMascot(compact: compact),
                              SizedBox(height: compact ? 5 : 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Menyiapkan ruang belajar...',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: const Color(0xFF55577F),
                                        fontSize: compact ? 15 : 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    color: const Color(0xFFFFD36C),
                                    size: compact ? 20 : 24,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 310,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: const Color(0xFFE5E1FA),
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: const LinearProgressIndicator(
                                      minHeight: 13,
                                      backgroundColor: Color(0xFFDCD9F5),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF91E5D1),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: compact ? 56 : 60),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashMascot extends StatelessWidget {
  const _SplashMascot({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 230.0 : 286.0;
    final height = compact ? 208.0 : 260.0;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: compact ? 17 : 20,
            child: Container(
              width: width * 0.62,
              height: height * 0.5,
              decoration: BoxDecoration(
                color: const Color(0xFFBFE4FF),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(width * 0.3),
                  bottom: const Radius.circular(24),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              'assets/characters/bunny/membaca.png',
              key: const Key('splash-rabbit-mascot'),
              fit: BoxFit.contain,
              semanticLabel: 'Bunny NIVO sedang membaca buku',
            ),
          ),
          Positioned(
            left: width * 0.105,
            bottom: compact ? 35 : 40,
            child: _splashPaw(),
          ),
          Positioned(
            right: width * 0.105,
            bottom: compact ? 35 : 40,
            child: _splashPaw(),
          ),
          Positioned(
            left: compact ? 4 : 12,
            top: height * 0.43,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: const Color(0xFFAA95EF),
              size: compact ? 25 : 31,
            ),
          ),
          Positioned(
            right: compact ? 4 : 10,
            top: height * 0.48,
            child: Icon(
              Icons.star_rounded,
              color: const Color(0xFFFFD978),
              size: compact ? 32 : 39,
            ),
          ),
        ],
      ),
    );
  }

  Widget _splashPaw() {
    return Container(
      width: compact ? 25 : 30,
      height: compact ? 25 : 30,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8FA),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE6E9FF), width: 2),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({
    super.key,
    required this.progressState,
    this.auth,
  });

  final MaterialProgressState progressState;
  final FirebaseAuth? auth;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final Stream<User?>? _userChanges;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _userChanges = widget.auth?.userChanges();
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  Future<void> _signOut() async {
    final auth = widget.auth;
    if (auth == null) return;
    await widget.progressState.flushPendingSaves();
    await auth.signOut();
    if (mounted) setState(() => _selectedIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _userChanges,
      initialData: widget.auth?.currentUser,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data ?? widget.auth?.currentUser;
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              HomeScreen(
                progressState: widget.progressState,
                auth: widget.auth,
                onOpenMaterials: () => _selectTab(1),
                onOpenProfile: () => _selectTab(2),
              ),
              MaterialsListScreen(
                progressState: widget.progressState,
                auth: widget.auth,
                isAuthenticated: user != null,
              ),
              user == null
                  ? _GuestProfileTab(
                      onLogin: () =>
                          _pushStudentAuthentication(context, widget.auth),
                    )
                  : StudentProfileScreen(user: user, onLogout: _signOut),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFEFF),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6672B8).withValues(alpha: 0.1),
                  blurRadius: 18,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: NavigationBar(
                key: const Key('main-bottom-navigation'),
                height: 76,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                indicatorColor: const Color(0xFFE5E6FF),
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final selected = states.contains(WidgetState.selected);
                  return TextStyle(
                    color: selected
                        ? const Color(0xFF4F63C3)
                        : const Color(0xFF77788D),
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  );
                }),
                selectedIndex: _selectedIndex,
                onDestinationSelected: _selectTab,
                destinations: const [
                  NavigationDestination(
                    key: Key('main-tab-home'),
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Beranda',
                  ),
                  NavigationDestination(
                    key: Key('main-tab-materials'),
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book_rounded),
                    label: 'Materi',
                  ),
                  NavigationDestination(
                    key: Key('main-tab-profile'),
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profil',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GuestProfileTab extends StatelessWidget {
  const _GuestProfileTab({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3FF),
      appBar: AppBar(
        title: const Text(
          'Profil Siswa',
          style: TextStyle(color: NivoApp.ink, fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFFF7F8FF),
        foregroundColor: NivoApp.ink,
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F8FF), Color(0xFFEEF0FF)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 164),
                    child: Container(
                      key: const Key('guest-profile-card'),
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(22, 72, 22, 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: const Color(0xFFE9E9FA)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6672B8)
                                .withValues(alpha: 0.13),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Yuk, mulai perjalanan belajarmu!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: NivoApp.ink,
                              fontSize: 24,
                              height: 1.16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Masuk atau daftar untuk menyimpan progres '
                            'dan melihat profilmu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF64738B),
                              fontSize: 16,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _GuestProfileBenefit(
                            icon: Icons.bar_chart_rounded,
                            label: 'Simpan progres belajar',
                          ),
                          const SizedBox(height: 12),
                          _GuestProfileBenefit(
                            icon: Icons.face_retouching_natural_rounded,
                            label: 'Pilih avatar favoritmu',
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: FilledButton.icon(
                              key: const Key('guest-profile-login'),
                              onPressed: onLogin,
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: const Text('Login / Registrasi'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF687FDC),
                                foregroundColor: Colors.white,
                                elevation: 2,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                ),
                                shape: const StadiumBorder(),
                                textStyle: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    child: SizedBox(
                      key: const Key('guest-profile-bunny'),
                      width: 194,
                      height: 230,
                      child: Image.asset(
                        'assets/characters/bunny/menyapa.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 74,
                    left: 8,
                    child: _GuestProfileDecoration(
                      icon: Icons.menu_book_rounded,
                      color: Color(0xFF7188E7),
                    ),
                  ),
                  const Positioned(
                    top: 66,
                    right: 8,
                    child: _GuestProfileDecoration(
                      icon: Icons.school_rounded,
                      color: Color(0xFF8C82D9),
                    ),
                  ),
                  const Positioned(
                    top: 48,
                    right: 62,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFFFCF68),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestProfileBenefit extends StatelessWidget {
  const _GuestProfileBenefit({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFE7E9FF),
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: const Color(0xFF5D77DF), size: 29),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: NivoApp.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestProfileDecoration extends StatelessWidget {
  const _GuestProfileDecoration({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: 27),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.progressState,
    this.auth,
    this.isAuthenticated = false,
    this.onOpenMaterials,
    this.onOpenProfile,
  });

  final MaterialProgressState progressState;
  final FirebaseAuth? auth;
  final bool isAuthenticated;
  final VoidCallback? onOpenMaterials;
  final VoidCallback? onOpenProfile;

  bool get _hasStudentSession => auth?.currentUser != null || isAuthenticated;

  void _openMaterials(BuildContext context) {
    final onOpenMaterials = this.onOpenMaterials;
    if (onOpenMaterials != null) {
      onOpenMaterials();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/materials'),
        builder: (_) => MaterialsListScreen(
          progressState: progressState,
          auth: auth,
          isAuthenticated: _hasStudentSession,
        ),
      ),
    );
  }

  void _openLastReadSubtopic(BuildContext context) {
    final materialIndex = progressState.lastOpenedMaterialIndex;
    final subtopicIndex = progressState.lastOpenedSubtopicIndex;
    if (materialIndex == null || subtopicIndex == null) {
      _openMaterials(context);
      return;
    }
    if (!_hasStudentSession) {
      _pushStudentAuthentication(context, auth);
      return;
    }

    final material = learningMaterials[materialIndex];
    final readSubtopics = progressState.readSubtopicsFor(
      materialIndex,
      material.subtopics.length,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubtopicReadingScreen(
          material: material,
          subtopicIndex: subtopicIndex,
          isRead: readSubtopics[subtopicIndex],
          readingProgress:
              readSubtopics.where((isRead) => isRead).length /
              readSubtopics.length,
          onReadChanged: (isRead) async {
            await progressState.markSubtopicRead(
              materialIndex,
              subtopicIndex,
              material.subtopics.length,
              isRead: isRead,
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleAccountAction(BuildContext context, String action) async {
    if (action == 'login') {
      _pushStudentAuthentication(context, auth);
      return;
    }
    if (action == 'profile') {
      final onOpenProfile = this.onOpenProfile;
      if (onOpenProfile != null) {
        onOpenProfile();
        return;
      }
      final firebaseAuth = auth;
      final user = firebaseAuth?.currentUser;
      if (user == null || firebaseAuth == null) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              StudentProfileScreen(user: user, onLogout: firebaseAuth.signOut),
        ),
      );
      return;
    }
    final firebaseAuth = auth;
    if (action != 'logout' || firebaseAuth == null) return;

    try {
      await firebaseAuth.signOut();
    } on FirebaseAuthException catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logout gagal. Coba lagi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth?.userChanges(),
      initialData: auth?.currentUser,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data ?? auth?.currentUser;
        return AnimatedBuilder(
          animation: progressState,
          builder: (context, _) {
            final displayName = user?.displayName?.trim();
            final greetingName = displayName != null && displayName.isNotEmpty
                ? displayName
                : 'Siswa';
            final greeting = user != null
                ? 'Halo, $greetingName!\u00A0👋'
                : _hasStudentSession
                ? 'Halo, Siswa!\u00A0👋'
                : 'Halo, Pengunjung!\u00A0👋';
            final accountAction = _hasStudentSession ? 'logout' : 'login';
            final accountLabel = _hasStudentSession
                ? 'Logout'
                : 'Login / Registrasi';

            return Scaffold(
              backgroundColor: const Color(0xFFF7F4FF),
              body: Stack(
                children: [
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: Stack(
                        children: [
                          Positioned(
                            top: -34,
                            right: -24,
                            child: Icon(
                              Icons.cloud_rounded,
                              color: Color(0xFFDCE8FF),
                              size: 116,
                            ),
                          ),
                          Positioned(
                            top: 188,
                            left: 10,
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0x55F3A5C0),
                              size: 16,
                            ),
                          ),
                          Positioned(
                            bottom: 188,
                            right: 17,
                            child: Icon(
                              Icons.star_rounded,
                              color: Color(0x44E6B84A),
                              size: 20,
                            ),
                          ),
                          Positioned(
                            bottom: 22,
                            left: -38,
                            child: Icon(
                              Icons.cloud_rounded,
                              color: Color(0xFFDCE0FF),
                              size: 120,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final screenSize = MediaQuery.sizeOf(context);
                        final compact = constraints.maxWidth < 480;
                        final widthScale = (screenSize.width / 390)
                            .clamp(0.88, 1.12)
                            .toDouble();
                        final tallScreenBonus =
                            (screenSize.height - 800).clamp(0.0, 200.0) /
                            800 *
                            0.9;
                        final verticalScale =
                            (screenSize.height / 800 * 1.25 + tallScreenBonus)
                                .clamp(0.9, 1.7)
                                .toDouble();
                        final scale = (widthScale * 0.55 + verticalScale * 0.45)
                            .clamp(0.94, 1.14)
                            .toDouble();
                        final horizontalPadding = (screenSize.width * 0.05)
                            .clamp(16.0, 24.0)
                            .toDouble();
                        final mascotScale =
                            (scale * verticalScale.clamp(0.9, 1.25))
                                .clamp(0.84, 1.4)
                                .toDouble();
                        return SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            12 * verticalScale,
                            horizontalPadding,
                            20 * verticalScale,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const _NivoWordmark(),
                                      PopupMenuButton<String>(
                                        tooltip: 'Akun siswa',
                                        onSelected: (action) =>
                                            _handleAccountAction(
                                              context,
                                              action,
                                            ),
                                        itemBuilder: (_) => [
                                          if (_hasStudentSession)
                                            const PopupMenuItem(
                                              value: 'profile',
                                              child: Text('Profil Siswa'),
                                            ),
                                          PopupMenuItem(
                                            value: accountAction,
                                            child: Text(accountLabel),
                                          ),
                                        ],
                                        child: Container(
                                          width: 48 * scale,
                                          height: 48 * scale,
                                          padding: EdgeInsets.all(4 * scale),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: const Color(0xFFDDE4FF),
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF6672B8)
                                                    .withValues(alpha: 0.1),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: user == null
                                              ? StudentAvatarImage(
                                                  avatarId: 'rabbit',
                                                  size: 36 * scale,
                                                )
                                              : StudentProfileAvatar(
                                                  uid: user.uid,
                                                  size: 36 * scale,
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 18 * verticalScale),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              greeting,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: NivoApp.ink,
                                                fontSize: compact
                                                    ? (17 * scale).clamp(
                                                        19.0,
                                                        20.0,
                                                      )
                                                    : 29 * scale,
                                                fontWeight: FontWeight.w800,
                                                height: 1.12,
                                              ),
                                            ),
                                            SizedBox(height: 8 * verticalScale),
                                            Container(
                                              width:
                                                  (compact ? 132 : 174) * scale,
                                              height: 5 * scale,
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFFF6BCD0),
                                                    Color(0x00F6BCD0),
                                                  ],
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                              ),
                                            ),
                                            SizedBox(
                                              height: 12 * verticalScale,
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.auto_awesome_rounded,
                                                  color: Color(0xFFF0A6BE),
                                                  size: 17 * scale,
                                                ),
                                                SizedBox(width: 6 * scale),
                                                Expanded(
                                                  child: Text(
                                                    'Yuk lanjutkan belajar hari ini.',
                                                    style: TextStyle(
                                                      color: const Color(
                                                        0xFF6D708B,
                                                      ),
                                                      fontSize:
                                                          (compact ? 13 : 15) *
                                                          scale,
                                                      height: 1.3,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: (compact ? 4 : 10) * scale,
                                      ),
                                      SizedBox(
                                        width:
                                            (compact ? 108 : 132) * mascotScale,
                                        height:
                                            (compact ? 124 : 142) *
                                            verticalScale,
                                        child: _HomeMascot(
                                          key: const Key('home-mascot'),
                                          scale: mascotScale,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 14 * verticalScale),
                                  _ProgressOverviewCard(
                                    progressState: progressState,
                                    scale: scale,
                                    verticalScale: verticalScale,
                                  ),
                                  SizedBox(height: 24 * verticalScale),
                                  _SectionLabel(
                                    title: 'Sedang Dipelajari',
                                    scale: scale,
                                  ),
                                  SizedBox(height: 12 * verticalScale),
                                  _ContinueLearningCard(
                                    onContinue: () =>
                                        _openLastReadSubtopic(context),
                                    progressState: progressState,
                                    scale: scale,
                                    verticalScale: verticalScale,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _HomeMascot extends StatefulWidget {
  const _HomeMascot({super.key, required this.scale});

  final double scale;

  @override
  State<_HomeMascot> createState() => _HomeMascotState();
}

class _HomeMascotState extends State<_HomeMascot>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _waveController;
  late final Animation<Offset> _characterSlide;
  late final Animation<double> _bubbleScale;
  late final Animation<double> _sparkleOpacity;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _characterSlide = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(
          begin: const Offset(0, 1.08),
          end: const Offset(0, 0.78),
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: const Offset(0, 0.78),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 49,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 33),
    ]).animate(_entranceController);
    _bubbleScale = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.58, 0.82, curve: Curves.elasticOut),
    );
    _sparkleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
    _entranceController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _waveController.repeat(reverse: true, count: 4);
      }
    });
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waveRotation = Tween<double>(begin: -0.015, end: 0.015).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );

    return ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: _characterSlide,
              child: AnimatedBuilder(
                animation: _waveController,
                child: RotationTransition(
                  turns: waveRotation,
                  child: Image.asset(
                    'assets/characters/bunny/menyapa.png',
                    key: const Key('home-mascot-character'),
                    width: 104 * widget.scale,
                    height: 120 * widget.scale,
                    fit: BoxFit.contain,
                    semanticLabel: 'Bunny NIVO sedang menyapa',
                  ),
                ),
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, -2 * widget.scale * _waveController.value),
                  child: child,
                ),
              ),
            ),
          ),
          Positioned(
            top: 5 * widget.scale,
            left: 0,
            child: ScaleTransition(
              scale: _bubbleScale,
              alignment: Alignment.bottomLeft,
              child: Container(
                key: const Key('home-mascot-speech-bubble'),
                padding: EdgeInsets.symmetric(
                  horizontal: 9 * widget.scale,
                  vertical: 6 * widget.scale,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14 * widget.scale),
                  border: Border.all(color: const Color(0xFFDCE5FF)),
                  boxShadow: [
                    BoxShadow(
                      color: NivoApp.ink.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  'Semangat!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: NivoApp.ink,
                    fontSize: 11 * widget.scale,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 49 * widget.scale,
            right: 7 * widget.scale,
            child: FadeTransition(
              opacity: _sparkleOpacity,
              child: Icon(
                Icons.auto_awesome_rounded,
                key: Key('home-mascot-sparkle'),
                color: Color(0xFFE6B84A),
                size: 17 * widget.scale,
              ),
            ),
          ),
          Positioned(
            top: 65 * widget.scale,
            left: 8 * widget.scale,
            child: FadeTransition(
              opacity: _sparkleOpacity,
              child: Icon(
                Icons.star_rounded,
                color: Color(0xFF8A9BF2),
                size: 12 * widget.scale,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 8 * widget.scale,
            child: IgnorePointer(
              child: Icon(
                Icons.auto_stories_rounded,
                color: Color(0xFFE7A6B8),
                size: 26 * widget.scale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressOverviewCard extends StatelessWidget {
  const _ProgressOverviewCard({
    required this.progressState,
    required this.scale,
    required this.verticalScale,
  });

  final MaterialProgressState progressState;
  final double scale;
  final double verticalScale;

  @override
  Widget build(BuildContext context) {
    final overallProgress = progressState.overallProgress;
    final completedCount = progressState.masteredCount;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 18 * scale,
        vertical: 18 * verticalScale,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF9DABFA), Color(0xFF8198F1)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF788AE3).withValues(alpha: 0.23),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 13 * scale,
                  vertical: 7 * verticalScale,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF7188E7).withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(18 * scale),
                ),
                child: Text(
                  'Progress Belajar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15 * scale,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: 12 * verticalScale),
              SizedBox(
                height: 84 * verticalScale,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${(overallProgress * 100).round()}%',
                        key: const Key('home-progress-percent'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 42 * scale,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 64 * verticalScale,
                      color: Colors.white.withValues(alpha: 0.38),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.rocket_launch_rounded,
                                color: Color(0xFFFFE6A6),
                                size: 23 * scale,
                              ),
                              SizedBox(width: 8 * scale),
                              Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFDD76),
                                size: 29 * scale,
                              ),
                            ],
                          ),
                          SizedBox(height: 3 * verticalScale),
                          Text(
                            '$completedCount dari ${learningMaterials.length} materi selesai',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.96),
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 13 * verticalScale),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: overallProgress,
                  minHeight: 12 * verticalScale,
                  backgroundColor: const Color(0x667B8FE8),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF9AE8D3),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 2 * scale,
            right: 0,
            child: IgnorePointer(
              child: Text('⭐', style: TextStyle(fontSize: 23 * scale)),
            ),
          ),
          Positioned(
            top: 3 * scale,
            right: 28 * scale,
            child: IgnorePointer(
              child: Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white.withValues(alpha: 0.62),
                size: 15 * scale,
              ),
            ),
          ),
          Positioned(
            left: -22 * scale,
            bottom: -33 * scale,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x99E9EEFF),
                size: 74 * scale,
              ),
            ),
          ),
          Positioned(
            right: -23 * scale,
            bottom: -34 * scale,
            child: IgnorePointer(
              child: Icon(
                Icons.cloud_rounded,
                color: Color(0x99E9EEFF),
                size: 74 * scale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, this.scale = 1});

  final String title;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40 * scale,
          height: 40 * scale,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE6C7),
            borderRadius: BorderRadius.circular(14 * scale),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.menu_book_rounded,
            color: Color(0xFF6D69B5),
            size: 24 * scale,
          ),
        ),
        SizedBox(width: 10 * scale),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: NivoApp.ink,
              fontSize: 20 * scale,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: 7 * scale),
        Icon(
          Icons.auto_awesome_rounded,
          color: Color(0xFFFFD66E),
          size: 21 * scale,
        ),
      ],
    );
  }
}

class _ContinueLearningCard extends StatelessWidget {
  const _ContinueLearningCard({
    required this.onContinue,
    required this.progressState,
    required this.scale,
    required this.verticalScale,
  });

  final VoidCallback onContinue;
  final MaterialProgressState progressState;
  final double scale;
  final double verticalScale;

  @override
  Widget build(BuildContext context) {
    final materialIndex = progressState.lastOpenedMaterialIndex;
    final subtopicIndex = progressState.lastOpenedSubtopicIndex;
    final hasLastReadPosition = materialIndex != null && subtopicIndex != null;
    final material = hasLastReadPosition
        ? learningMaterials[materialIndex]
        : null;
    final isSubtopicRead = hasLastReadPosition
        ? progressState.readSubtopicsFor(
            materialIndex,
            material!.subtopics.length,
          )[subtopicIndex]
        : false;
    return Container(
      key: const Key('home-continue-card'),
      padding: EdgeInsets.symmetric(
        horizontal: 16 * scale,
        vertical: 16 * verticalScale,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEBE8FA)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7774B5).withValues(alpha: 0.1),
            blurRadius: 22,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 66 * scale,
                height: 66 * scale,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEBFF),
                  borderRadius: BorderRadius.circular(21 * scale),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.menu_book_rounded,
                  color: Color(0xFF667BD9),
                  size: 38 * scale,
                ),
              ),
              SizedBox(width: 13 * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material?.subject ?? 'Logika Pemrograman',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: NivoApp.ink,
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4 * verticalScale),
                    Text(
                      material?.title ?? 'Belum ada materi yang dibuka',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF77788D),
                        fontSize: 13 * scale,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasLastReadPosition) ...[
            SizedBox(height: 16 * verticalScale),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                13 * scale,
                12 * verticalScale,
                8 * scale,
                12 * verticalScale,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EEFF),
                borderRadius: BorderRadius.circular(21 * scale),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Terakhir dibaca',
                          style: TextStyle(
                            color: Color(0xFF817CB2),
                            fontSize: 13 * scale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4 * verticalScale),
                        Text(
                          material!.subtopics[subtopicIndex],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: NivoApp.ink,
                            fontSize: 14 * scale,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 7 * verticalScale),
                        Row(
                          children: [
                            Icon(
                              isSubtopicRead
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSubtopicRead
                                  ? const Color(0xFF24A477)
                                  : const Color(0xFF8993A2),
                              size: 17 * scale,
                            ),
                            SizedBox(width: 5 * scale),
                            Flexible(
                              child: Text(
                                'Status: ${isSubtopicRead ? 'Selesai dibaca' : 'Belum selesai dibaca'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isSubtopicRead
                                      ? const Color(0xFF20966E)
                                      : const Color(0xFF77788D),
                                  fontSize: 12 * scale,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6 * scale),
                  SizedBox(
                    width: 70 * scale,
                    height: 82 * verticalScale,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Positioned(
                          top: 0,
                          right: 8 * scale,
                          child: Icon(
                            Icons.waving_hand_rounded,
                            color: const Color(0xFFF2A5BD)
                                .withValues(alpha: 0.8),
                            size: 16 * scale,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          child: StudentAvatarImage(
                            avatarId: 'cat',
                            size: 68 * scale,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 14 * verticalScale),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF8299F2),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 15 * verticalScale),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                textStyle: TextStyle(
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_rounded, size: 21 * scale),
                  SizedBox(width: 7 * scale),
                  Flexible(
                    child: Text(
                      hasLastReadPosition
                          ? 'Lanjutkan Membaca'
                          : 'Pilih Materi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 6 * scale),
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFFFFE28A),
                    size: 17 * scale,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MaterialProgressState extends ChangeNotifier {
  MaterialProgressState({String? userId, bool persist = true})
    : this._(userId, persist);

  MaterialProgressState._(this._userId, this._persist)
    : _statuses = List<MaterialStatus>.filled(
        learningMaterials.length,
        MaterialStatus.notStarted,
      ),
      _progress = List<double>.filled(learningMaterials.length, 0),
      _evaluationScores = {},
      _subtopicMastery = {},
      _readSubtopics = {};

  factory MaterialProgressState.guest() => MaterialProgressState._(null, false);

  static const _statusesKey = 'nivo_progress_statuses';
  static const _progressKey = 'nivo_progress_reading';
  static const _evaluationKey = 'nivo_evaluation_scores';
  static const _subtopicKey = 'nivo_subtopic_mastery';
  static const _readSubtopicsKey = 'nivo_read_subtopics';
  static const _lastOpenedMaterialIndexKey = 'nivo_last_opened_material_index';
  static const _lastOpenedSubtopicIndexKey = 'nivo_last_opened_subtopic_index';

  static String _keyForUser(String key, String? userId) =>
      userId == null ? key : '${key}_user_$userId';

  static Future<MaterialProgressState> load({String? userId}) async {
    final state = MaterialProgressState._(userId, true);
    final prefs = await SharedPreferences.getInstance();
    final statusNames =
        prefs.getStringList(_keyForUser(_statusesKey, userId)) ??
        const <String>[];
    final progressJson = prefs.getString(_keyForUser(_progressKey, userId));
    final evaluationJson = prefs.getString(_keyForUser(_evaluationKey, userId));
    final subtopicJson = prefs.getString(_keyForUser(_subtopicKey, userId));
    final readSubtopicsJson = prefs.getString(
      _keyForUser(_readSubtopicsKey, userId),
    );
    final lastOpenedMaterialIndex = prefs.getInt(
      _keyForUser(_lastOpenedMaterialIndexKey, userId),
    );
    final lastOpenedSubtopicIndex = prefs.getInt(
      _keyForUser(_lastOpenedSubtopicIndexKey, userId),
    );

    if (lastOpenedMaterialIndex != null &&
        lastOpenedSubtopicIndex != null &&
        lastOpenedMaterialIndex >= 0 &&
        lastOpenedMaterialIndex < learningMaterials.length &&
        lastOpenedSubtopicIndex >= 0 &&
        lastOpenedSubtopicIndex <
            learningMaterials[lastOpenedMaterialIndex].subtopics.length) {
      state._lastOpenedMaterialIndex = lastOpenedMaterialIndex;
      state._lastOpenedSubtopicIndex = lastOpenedSubtopicIndex;
    }
    for (var index = 0; index < state._statuses.length; index++) {
      if (index < statusNames.length) {
        state._statuses[index] = MaterialStatus.values.firstWhere(
          (value) => value.name == statusNames[index],
          orElse: () => MaterialStatus.notStarted,
        );
      }
    }
    if (progressJson != null) {
      final decoded = jsonDecode(progressJson) as Map<String, dynamic>;
      for (var index = 0; index < state._progress.length; index++) {
        final value = (decoded[index.toString()] as num?)?.toDouble();
        if (value != null && value >= 0 && value <= 1) {
          state._progress[index] = value;
        }
      }
    }
    if (evaluationJson != null) {
      final decoded = jsonDecode(evaluationJson) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final index = int.tryParse(entry.key);
        final score = entry.value;
        if (index != null && score is num) {
          state._evaluationScores[index] = score.round();
        }
      }
    }
    if (subtopicJson != null) {
      final decoded = jsonDecode(subtopicJson) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final index = int.tryParse(entry.key);
        final values = entry.value;
        if (index != null && values is List) {
          state._subtopicMastery[index] = values
              .map((value) => value == true)
              .toList(growable: false);
        }
      }
    }
    if (readSubtopicsJson != null) {
      final decoded = jsonDecode(readSubtopicsJson) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        final index = int.tryParse(entry.key);
        final values = entry.value;
        if (index != null && values is List) {
          state._readSubtopics[index] = values
              .map((value) => value == true)
              .toList(growable: false);
        }
      }
    }
    for (var index = 0; index < state._statuses.length; index++) {
      final savedReadSubtopics = state._readSubtopics[index];
      if (savedReadSubtopics != null && index < learningMaterials.length) {
        final readCount = savedReadSubtopics
            .take(learningMaterials[index].subtopics.length)
            .where((isRead) => isRead)
            .length;
        final progress = readCount / learningMaterials[index].subtopics.length;
        if (state._statuses[index] != MaterialStatus.mastered) {
          state._progress[index] = progress;
          if (state._statuses[index] != MaterialStatus.notMastered) {
            state._statuses[index] = progress > 0
                ? MaterialStatus.inProgress
                : MaterialStatus.notStarted;
          }
        }
      }
      if (state._statuses[index] == MaterialStatus.mastered) {
        state._progress[index] = 1;
      }
    }
    return state;
  }

  final List<MaterialStatus> _statuses;
  final List<double> _progress;
  final Map<int, int> _evaluationScores;
  final Map<int, List<bool>> _subtopicMastery;
  final Map<int, List<bool>> _readSubtopics;
  String? _userId;
  bool _persist;
  int _sessionGeneration = 0;
  int? _lastOpenedMaterialIndex;
  int? _lastOpenedSubtopicIndex;
  Future<void> _pendingSave = Future<void>.value();
  Future<void> _userStateReady = Future<void>.value();
  bool _userStateAvailable = true;

  void _clearProgress() {
    _statuses.fillRange(0, _statuses.length, MaterialStatus.notStarted);
    _progress.fillRange(0, _progress.length, 0);
    _evaluationScores.clear();
    _subtopicMastery.clear();
    _readSubtopics.clear();
    _lastOpenedMaterialIndex = null;
    _lastOpenedSubtopicIndex = null;
  }

  Future<void> switchUser(String? userId) async {
    if (_userId == userId && _persist == (userId != null)) return;

    final pendingSave = _pendingSave;
    final generation = ++_sessionGeneration;
    _userId = userId;
    _persist = userId != null;
    _clearProgress();
    _userStateAvailable = false;
    final ready = Completer<void>();
    _userStateReady = ready.future;
    notifyListeners();
    var canWrite = userId == null;
    try {
      await pendingSave;
      if (generation != _sessionGeneration || userId == null) return;

      final loadedState = await MaterialProgressState.load(userId: userId);
      if (generation != _sessionGeneration) {
        loadedState.dispose();
        return;
      }

      _statuses.setAll(0, loadedState._statuses);
      _progress.setAll(0, loadedState._progress);
      _evaluationScores.addAll(loadedState._evaluationScores);
      _subtopicMastery.addAll(loadedState._subtopicMastery);
      _readSubtopics.addAll(loadedState._readSubtopics);
      _lastOpenedMaterialIndex = loadedState._lastOpenedMaterialIndex;
      _lastOpenedSubtopicIndex = loadedState._lastOpenedSubtopicIndex;
      loadedState.dispose();
      canWrite = true;
    } finally {
      if (generation == _sessionGeneration) {
        _userStateAvailable = canWrite;
        _userStateReady = Future<void>.value();
        notifyListeners();
      }
      ready.complete();
    }
  }

  int? get lastOpenedMaterialIndex => _lastOpenedMaterialIndex;

  int? get lastOpenedSubtopicIndex => _lastOpenedSubtopicIndex;

  Future<bool> _waitForUserState() async {
    final generation = _sessionGeneration;
    await _userStateReady;
    return generation == _sessionGeneration && _userStateAvailable;
  }

  Future<void> flushPendingSaves() => _pendingSave;

  int get masteredCount =>
      _statuses.where((status) => status == MaterialStatus.mastered).length;

  double get overallProgress {
    if (_progress.isEmpty) return 0;
    final total = _progress.asMap().entries.fold<double>(0, (sum, entry) {
      final status = _statuses[entry.key];
      return sum + (status == MaterialStatus.mastered ? 1 : entry.value);
    });
    return (total / _progress.length).clamp(0, 1).toDouble();
  }

  int? evaluationScoreFor(int index) => _evaluationScores[index];

  List<bool>? subtopicMasteryFor(int index) => _subtopicMastery[index] == null
      ? null
      : List<bool>.of(_subtopicMastery[index]!);

  List<bool> readSubtopicsFor(int index, int count) {
    final saved = _readSubtopics[index];
    if (saved != null) {
      return List<bool>.generate(
        count,
        (subtopicIndex) => subtopicIndex < saved.length && saved[subtopicIndex],
      );
    }
    return List<bool>.filled(count, false);
  }

  bool allSubtopicsRead(int index, int count) =>
      readSubtopicsFor(index, count).every((isRead) => isRead);

  Future<void> rememberLastOpenedSubtopic(
    int materialIndex,
    int subtopicIndex,
  ) async {
    if (!await _waitForUserState()) return;
    RangeError.checkValidIndex(
      materialIndex,
      learningMaterials,
      'materialIndex',
    );
    RangeError.checkValidIndex(
      subtopicIndex,
      learningMaterials[materialIndex].subtopics,
      'subtopicIndex',
    );
    _lastOpenedMaterialIndex = materialIndex;
    _lastOpenedSubtopicIndex = subtopicIndex;
    notifyListeners();
    await _save();
  }

  Future<void> markSubtopicRead(
    int index,
    int subtopicIndex,
    int subtopicCount, {
    bool isRead = true,
  }) async {
    if (!await _waitForUserState()) return;
    RangeError.checkValidIndex(index, _statuses, 'index');
    RangeError.checkValidIndex(
      subtopicIndex,
      List<bool>.filled(subtopicCount, false),
    );
    final current = readSubtopicsFor(index, subtopicCount);
    current[subtopicIndex] = isRead;
    _readSubtopics[index] = List<bool>.of(current);
    final readCount = current.where((value) => value).length;
    final progress = subtopicCount == 0 ? 0.0 : readCount / subtopicCount;
    if (_statuses[index] != MaterialStatus.mastered) {
      _statuses[index] = progress > 0
          ? MaterialStatus.inProgress
          : MaterialStatus.notStarted;
    }
    _progress[index] = _statuses[index] == MaterialStatus.mastered
        ? 1
        : progress;
    notifyListeners();
    await _save();
  }

  Future<void> _save() {
    if (!_persist) return Future<void>.value();
    final userId = _userId;
    final statusNames = _statuses.map((status) => status.name).toList();
    final progressJson = jsonEncode({
      for (var index = 0; index < _progress.length; index++)
        index.toString(): _progress[index],
    });
    final evaluationJson = jsonEncode({
      for (final entry in _evaluationScores.entries)
        entry.key.toString(): entry.value,
    });
    final subtopicJson = jsonEncode({
      for (final entry in _subtopicMastery.entries)
        entry.key.toString(): entry.value,
    });
    final readSubtopicsJson = jsonEncode({
      for (final entry in _readSubtopics.entries)
        entry.key.toString(): entry.value,
    });
    final lastOpenedMaterialIndex = _lastOpenedMaterialIndex;
    final lastOpenedSubtopicIndex = _lastOpenedSubtopicIndex;
    final save = _pendingSave.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_keyForUser(_statusesKey, userId), statusNames);
      await prefs.setString(_keyForUser(_progressKey, userId), progressJson);
      await prefs.setString(
        _keyForUser(_evaluationKey, userId),
        evaluationJson,
      );
      await prefs.setString(_keyForUser(_subtopicKey, userId), subtopicJson);
      await prefs.setString(
        _keyForUser(_readSubtopicsKey, userId),
        readSubtopicsJson,
      );
      if (lastOpenedMaterialIndex != null && lastOpenedSubtopicIndex != null) {
        await prefs.setInt(
          _keyForUser(_lastOpenedMaterialIndexKey, userId),
          lastOpenedMaterialIndex,
        );
        await prefs.setInt(
          _keyForUser(_lastOpenedSubtopicIndexKey, userId),
          lastOpenedSubtopicIndex,
        );
      }
    });
    _pendingSave = save.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'NIVO learning progress',
            context: ErrorDescription('while saving student progress'),
          ),
        );
      },
    );
    return save;
  }

  MaterialStatus statusFor(int index) {
    RangeError.checkValidIndex(index, _statuses, 'index');
    return _statuses[index];
  }

  double progressFor(int index) {
    RangeError.checkValidIndex(index, _progress, 'index');
    return _progress[index];
  }

  bool isUnlocked(int index) {
    RangeError.checkValidIndex(index, _statuses, 'index');
    return index == 0 ||
        _statuses
            .take(index)
            .every((status) => status == MaterialStatus.mastered);
  }

  Future<void> recordEvaluation(
    int index,
    int score,
    List<bool> subtopicMastery, {
    bool masteryRequiresAllSubtopics = false,
  }) async {
    if (!await _waitForUserState()) return;
    RangeError.checkValidIndex(index, _statuses, 'index');
    RangeError.range(score, 0, 100, 'score');
    if (subtopicMastery.length != learningMaterials[index].subtopics.length) {
      throw ArgumentError.value(
        subtopicMastery,
        'subtopicMastery',
        'Must contain one result for each subtopic.',
      );
    }
    if (!allSubtopicsRead(index, learningMaterials[index].subtopics.length)) {
      throw StateError('All subtopics must be read before evaluation.');
    }
    _evaluationScores[index] = score;
    _subtopicMastery[index] = List<bool>.of(subtopicMastery);
    if (score >= 75 &&
        (!masteryRequiresAllSubtopics ||
            subtopicMastery.every((value) => value))) {
      _statuses[index] = MaterialStatus.mastered;
      _progress[index] = 1;
    } else {
      _statuses[index] = MaterialStatus.notMastered;
    }
    notifyListeners();
    await _save();
  }
}

const _materialIllustrationAssets = [
  'assets/materials/Logika pemrograman.png',
  'assets/materials/Algoritma.png',
  'assets/materials/Variabel, tipe data, operator.png',
  'assets/materials/Percabangan.png',
  'assets/materials/Perulangan.png',
];

const _materialAccentColors = [
  Color(0xFF91C9F5),
  Color(0xFFB5A7F2),
  Color(0xFF8DD9C7),
  Color(0xFFF3B3C5),
  Color(0xFFF1CF83),
];

AppBar _materialAppBar(String title, {bool automaticallyImplyLeading = true}) {
  return AppBar(
    title: Text(
      title,
      style: const TextStyle(
        color: NivoApp.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    backgroundColor: const Color(0xFFF4F6FF),
    foregroundColor: NivoApp.ink,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    automaticallyImplyLeading: automaticallyImplyLeading,
  );
}

class _MaterialPageBackground extends StatelessWidget {
  const _MaterialPageBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF2F7FF), Color(0xFFF7F3FF)],
            ),
          ),
        ),
        Positioned(
          top: -20,
          right: -24,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.13,
              child: Image.asset(
                'assets/decorations/awan.png',
                width: 112,
                height: 88,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          left: 8,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.16,
              child: Image.asset(
                'assets/decorations/sparkle.png',
                width: 38,
                height: 38,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

String _characterAssetForTopic(String topic) {
  final normalizedTopic = topic.toLowerCase();
  if (normalizedTopic.contains('berpikir komputasional')) {
    return 'assets/characters/kitty/Kitty berpikir.png';
  }
  if (normalizedTopic.contains('input, proses')) {
    return 'assets/characters/bear/bear berpikir.png';
  }
  if (normalizedTopic.contains('penerapan algoritma sederhana')) {
    return 'assets/characters/frog/kodok Mengerjakan soal.png';
  }
  if (normalizedTopic.contains('perulangan')) {
    return 'assets/characters/frog/kodok Mengerjakan soal.png';
  }
  if (normalizedTopic.contains('percabangan') ||
      normalizedTopic.contains('konsep kondisi')) {
    return 'assets/avatars/fox.svg';
  }
  if (normalizedTopic.contains('algoritma')) {
    return 'assets/characters/chick/anak ayam Membawa buku.png';
  }
  if (normalizedTopic.contains('variabel') ||
      normalizedTopic.contains('tipe data') ||
      normalizedTopic.contains('operator')) {
    return 'assets/characters/kitty/Kitty berpikir.png';
  }
  return 'assets/characters/bunny/membaca.png';
}

Widget _learningCharacter(String topic, {double size = 80}) {
  final assetPath = _characterAssetForTopic(topic);
  if (assetPath.endsWith('.svg')) {
    return StudentAvatarImage(avatarId: 'fox', size: size);
  }
  return Image.asset(
    assetPath,
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: 'Karakter NIVO untuk $topic',
  );
}

class MaterialsListScreen extends StatefulWidget {
  const MaterialsListScreen({
    super.key,
    this.progressState,
    this.auth,
    this.isAuthenticated = false,
  });

  final MaterialProgressState? progressState;
  final FirebaseAuth? auth;
  final bool isAuthenticated;

  @override
  State<MaterialsListScreen> createState() => _MaterialsListScreenState();
}

class _MaterialsListScreenState extends State<MaterialsListScreen> {
  late MaterialProgressState _progressState;
  late bool _ownsProgressState;

  @override
  void initState() {
    super.initState();
    _useProgressState(widget.progressState);
  }

  void _useProgressState(MaterialProgressState? progressState) {
    _ownsProgressState = progressState == null;
    _progressState = progressState ?? MaterialProgressState.guest();
  }

  @override
  void didUpdateWidget(covariant MaterialsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progressState != widget.progressState) {
      if (_ownsProgressState) _progressState.dispose();
      _useProgressState(widget.progressState);
    }
  }

  @override
  void dispose() {
    if (_ownsProgressState) _progressState.dispose();
    super.dispose();
  }

  void _openMaterial(
    BuildContext context,
    int index,
    LearningMaterial material,
    bool isAuthenticated,
  ) {
    if (!isAuthenticated) {
      _pushStudentAuthentication(context, widget.auth);
      return;
    }
    if (!_progressState.isUnlocked(index)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selesaikan dan kuasai materi sebelumnya terlebih dahulu.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialDetailScreen(
          material: material,
          materialIndex: index,
          progressState: _progressState,
          status: _progressState.statusFor(index),
          progress: _progressState.progressFor(index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Materi',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        backgroundColor: const Color(0xFFF4F8FF),
        foregroundColor: NivoApp.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF4F7FF),
      body: StreamBuilder<User?>(
        stream: widget.auth?.authStateChanges(),
        initialData: widget.auth?.currentUser,
        builder: (context, authSnapshot) {
          final isAuthenticated = widget.auth == null
              ? widget.isAuthenticated
              : authSnapshot.data != null || widget.auth!.currentUser != null;
          return AnimatedBuilder(
            animation: _progressState,
            builder: (context, _) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFF4F9FF), Color(0xFFF7F4FF)],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 12,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.18,
                          child: Image.asset(
                            'assets/decorations/sparkle.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      left: -20,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.16,
                          child: Image.asset(
                            'assets/decorations/awan.png',
                            width: 104,
                            height: 82,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    ListView(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFEAF5FF), Color(0xFFF2EEFF)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFFE0E9FF)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6672B8)
                                    .withValues(alpha: 0.07),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Yuk pilih materi yang ingin kamu pelajari.',
                                  style: TextStyle(
                                    color: Color(0xFF596B8A),
                                    fontSize: 14,
                                    height: 1.45,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 62,
                                height: 72,
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Image.asset(
                                      'assets/characters/bunny/menyapa.png',
                                      key: const Key('materials-header-mascot'),
                                      width: 62,
                                      height: 72,
                                      fit: BoxFit.contain,
                                      semanticLabel:
                                          'Bunny NIVO menemani materi',
                                    ),
                                    const Positioned(
                                      top: 2,
                                      right: 0,
                                      child: Icon(
                                        Icons.auto_awesome_rounded,
                                        color: Color(0xFFFFCF72),
                                        size: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (
                          var index = 0;
                          index < learningMaterials.length;
                          index++
                        )
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _LearningMaterialCard(
                              material: learningMaterials[index],
                              number: index + 1,
                              status: _progressState.statusFor(index),
                              progress: _progressState.progressFor(index),
                              isUnlocked:
                                  isAuthenticated &&
                                  _progressState.isUnlocked(index),
                              onTap: () => _openMaterial(
                                context,
                                index,
                                learningMaterials[index],
                                isAuthenticated,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LearningMaterialCard extends StatelessWidget {
  const _LearningMaterialCard({
    required this.material,
    required this.number,
    required this.status,
    required this.progress,
    required this.isUnlocked,
    required this.onTap,
  });

  final LearningMaterial material;
  final int number;
  final MaterialStatus status;
  final double progress;
  final bool isUnlocked;
  final VoidCallback onTap;

  String get _statusLabel => switch (status) {
    MaterialStatus.notStarted => 'Belum Dimulai',
    MaterialStatus.inProgress => 'Sedang Dipelajari',
    MaterialStatus.notMastered => 'Belum Dikuasai',
    MaterialStatus.mastered => 'Dikuasai',
  };

  Color get _statusColor => switch (status) {
    MaterialStatus.notStarted => const Color(0xFF77849A),
    MaterialStatus.inProgress => NivoApp.blue,
    MaterialStatus.notMastered => const Color(0xFFC47A22),
    MaterialStatus.mastered => const Color(0xFF22866F),
  };

  IconData get _statusIcon => switch (status) {
    MaterialStatus.notStarted => Icons.radio_button_unchecked_rounded,
    MaterialStatus.inProgress => Icons.play_circle_fill_rounded,
    MaterialStatus.notMastered => Icons.error_outline_rounded,
    MaterialStatus.mastered => Icons.check_circle_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final locked = !isUnlocked;
    final accent = _materialAccentColors[number - 1];
    return Material(
      key: Key('material-card-$number'),
      color: Colors.white,
      elevation: locked ? 1 : 3,
      shadowColor: accent.withValues(alpha: locked ? 0.08 : 0.16),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: locked
                  ? const Color(0xFFE7EAF1)
                  : accent.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(19),
                      child: ColoredBox(
                        color: locked
                            ? const Color(0xFFF0F2F7)
                            : accent.withValues(alpha: 0.15),
                        child: Opacity(
                          opacity: locked ? 0.65 : 1,
                          child: Image.asset(
                            _materialIllustrationAssets[number - 1],
                            key: Key('material-illustration-$number'),
                            width: 76,
                            height: 76,
                            fit: BoxFit.contain,
                            semanticLabel: material.subject,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: locked
                              ? Colors.white
                              : const Color(0xFFF9FCFF),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          number.toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: locked
                                ? const Color(0xFF8993A2)
                                : NivoApp.blue,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.subject,
                      style: TextStyle(
                        color: locked
                            ? const Color(0xFF8A94A6)
                            : const Color(0xFF657693),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      material.title,
                      style: const TextStyle(
                        color: NivoApp.ink,
                        fontSize: 15,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor.withValues(alpha: 0.11),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_statusIcon, color: _statusColor, size: 12),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  _statusLabel,
                                  softWrap: true,
                                  maxLines: 2,
                                  style: TextStyle(
                                    color: _statusColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: locked
                                ? const Color(0xFFF0F2F6)
                                : const Color(0xFFEAF3FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            locked ? 'Terkunci' : 'Terbuka',
                            style: TextStyle(
                              color: locked
                                  ? const Color(0xFF77849A)
                                  : NivoApp.blue,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (status == MaterialStatus.inProgress) ...[
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                              color: NivoApp.ink,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: const Color(0xFFEAF0FF),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _statusColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Icon(
                  locked ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: locked ? const Color(0xFF8993A2) : NivoApp.blue,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MaterialDetailScreen extends StatefulWidget {
  const MaterialDetailScreen({
    super.key,
    required this.material,
    this.materialIndex,
    this.progressState,
    this.initialSubtopicIndex,
    this.remedialSubtopicIndexes = const [],
    this.previouslyMasteredSubtopics = const [],
    this.status = MaterialStatus.notStarted,
    this.progress = 0,
  });

  final LearningMaterial material;
  final int? materialIndex;
  final MaterialProgressState? progressState;
  final int? initialSubtopicIndex;
  final List<int> remedialSubtopicIndexes;
  final List<bool> previouslyMasteredSubtopics;
  final MaterialStatus status;
  final double progress;

  @override
  State<MaterialDetailScreen> createState() => _MaterialDetailScreenState();
}

class _MaterialDetailScreenState extends State<MaterialDetailScreen> {
  late final List<bool> _readSubtopics;
  late final List<GlobalKey> _subtopicKeys;

  @override
  void initState() {
    super.initState();
    _subtopicKeys = List<GlobalKey>.generate(
      widget.material.subtopics.length,
      (_) => GlobalKey(),
    );
    final savedReadSubtopics =
        widget.materialIndex != null && widget.progressState != null
        ? widget.progressState!.readSubtopicsFor(
            widget.materialIndex!,
            widget.material.subtopics.length,
          )
        : null;
    final initialReadCount =
        (widget.progress * widget.material.subtopics.length).round().clamp(
          0,
          widget.material.subtopics.length,
        );
    _readSubtopics =
        savedReadSubtopics ??
        List<bool>.generate(
          widget.material.subtopics.length,
          (index) => index < initialReadCount,
        );
    final targetIndex = widget.initialSubtopicIndex;
    if (targetIndex != null &&
        targetIndex >= 0 &&
        targetIndex < widget.material.subtopics.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final targetContext = _subtopicKeys[targetIndex].currentContext;
        if (targetContext != null) {
          Scrollable.ensureVisible(
            targetContext,
            duration: const Duration(milliseconds: 300),
            alignment: 0.18,
          );
        }
      });
    }
  }

  double get _readingProgress =>
      _readSubtopics.where((isRead) => isRead).length / _readSubtopics.length;

  bool get _allSubtopicsRead {
    final materialIndex =
        widget.materialIndex ?? learningMaterials.indexOf(widget.material);
    final progressState = widget.progressState;
    return progressState != null &&
        materialIndex >= 0 &&
        _readSubtopics.every((isRead) => isRead) &&
        progressState.allSubtopicsRead(
          materialIndex,
          widget.material.subtopics.length,
        );
  }

  void _setSubtopicRead(int index, bool isRead) {
    setState(() => _readSubtopics[index] = isRead);
  }

  Future<void> _openSubtopicReading(int index) async {
    final materialIndex =
        widget.materialIndex ?? learningMaterials.indexOf(widget.material);
    if (widget.progressState != null && materialIndex >= 0) {
      try {
        await widget.progressState!.rememberLastOpenedSubtopic(
          materialIndex,
          index,
        );
      } on Exception catch (error, stackTrace) {
        if (!mounted) return;
        _showProgressSaveError(context, error, stackTrace);
        return;
      }
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubtopicReadingScreen(
          material: widget.material,
          subtopicIndex: index,
          isRead: _readSubtopics[index],
          readingProgress: _readingProgress,
          onReadChanged: (isRead) async {
            if (widget.progressState != null && materialIndex >= 0) {
              await widget.progressState!.markSubtopicRead(
                materialIndex,
                index,
                widget.material.subtopics.length,
                isRead: isRead,
              );
            }
            if (mounted) _setSubtopicRead(index, isRead);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final materialIndex =
        widget.materialIndex ?? learningMaterials.indexOf(widget.material);
    final illustrationIndex =
        materialIndex >= 0 && materialIndex < _materialIllustrationAssets.length
        ? materialIndex
        : 0;

    return Scaffold(
      appBar: _materialAppBar('Detail Materi'),
      body: _MaterialPageBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE9EEF7)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF687CCB).withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAEAFF),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Image.asset(
                            _materialIllustrationAssets[illustrationIndex],
                            fit: BoxFit.contain,
                            semanticLabel: widget.material.subject,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          widget.material.subject,
                          style: const TextStyle(
                            color: Color(0xFF77849A),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.material.title,
                          style: const TextStyle(
                            color: NivoApp.ink,
                            fontSize: 23,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _MaterialStatusSummary(
                          status: widget.status == MaterialStatus.mastered
                              ? MaterialStatus.mastered
                              : _readingProgress > 0
                              ? MaterialStatus.inProgress
                              : widget.status,
                          progress: _readingProgress,
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Progress Membaca',
                                style: TextStyle(
                                  color: NivoApp.ink,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${(_readingProgress * 100).round()}%',
                              key: const Key('reading-progress-label'),
                              style: const TextStyle(
                                color: NivoApp.blue,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            key: const Key('reading-progress-bar'),
                            value: _readingProgress,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFEAF0FF),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              NivoApp.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(child: _SectionLabel(title: 'Submateri')),
                      _learningCharacter(widget.material.title, size: 84),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (
                    var index = 0;
                    index < widget.material.subtopics.length;
                    index++
                  )
                    Padding(
                      key: _subtopicKeys[index],
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SubtopicCard(
                        key: Key('subtopic-card-$index'),
                        title: widget.material.subtopics[index],
                        isRead: _readSubtopics[index],
                        onTap: () => _openSubtopicReading(index),
                      ),
                    ),
                  const SizedBox(height: 14),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_allSubtopicsRead) ...[
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Selesaikan semua submateri untuk membuka evaluasi.',
                      key: Key('evaluation-reading-notice'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF64738B), fontSize: 12),
                    ),
                  ),
                ],
                if (widget.remedialSubtopicIndexes.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      key: const Key('start-remedial-evaluation'),
                      onPressed: _allSubtopicsRead
                          ? _startRemedialEvaluation
                          : null,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Mulai Evaluasi Remedial'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: NivoApp.blue,
                        side: const BorderSide(color: Color(0xFFDCE5FF)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: _buildRegularEvaluationButton(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegularEvaluationButton() {
    return FilledButton.icon(
      key: const Key('start-regular-evaluation'),
      onPressed: _allSubtopicsRead
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EvaluationScreen(
                    material: widget.material,
                    materialIndex: widget.materialIndex,
                    progressState: widget.progressState,
                  ),
                ),
              );
            }
          : null,
      icon: const Icon(Icons.quiz_outlined),
      label: const Text('Mulai Evaluasi'),
      style: FilledButton.styleFrom(
        backgroundColor: NivoApp.blue,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  void _startRemedialEvaluation() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RemedialEvaluationScreen(
          material: widget.material,
          selectedSubtopicIndexes: widget.remedialSubtopicIndexes,
          materialIndex: widget.materialIndex,
          progressState: widget.progressState,
          previouslyMasteredSubtopics: widget.previouslyMasteredSubtopics,
        ),
      ),
    );
  }
}

class _SubtopicCard extends StatelessWidget {
  const _SubtopicCard({
    super.key,
    required this.title,
    required this.isRead,
    required this.onTap,
  });

  final String title;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: isRead,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Material(
          color: Colors.white,
          elevation: 2,
          shadowColor: const Color(0xFF687CCB).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
            decoration: BoxDecoration(
              color: isRead ? const Color(0xFFF5FBFF) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isRead
                    ? const Color(0xFFD8EFFF)
                    : const Color(0xFFE7EAF7),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: NivoApp.ink,
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  isRead
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isRead ? NivoApp.blue : const Color(0xFF9AA6B8),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SubtopicReadingScreen extends StatefulWidget {
  const SubtopicReadingScreen({
    super.key,
    required this.material,
    required this.subtopicIndex,
    required this.isRead,
    required this.readingProgress,
    required this.onReadChanged,
  });

  final LearningMaterial material;
  final int subtopicIndex;
  final bool isRead;
  final double readingProgress;
  final Future<void> Function(bool) onReadChanged;

  @override
  State<SubtopicReadingScreen> createState() => _SubtopicReadingScreenState();
}

class _SubtopicReadingScreenState extends State<SubtopicReadingScreen> {
  late bool _isRead;

  @override
  void initState() {
    super.initState();
    _isRead = widget.isRead;
  }

  @override
  Widget build(BuildContext context) {
    final content =
        widget.subtopicIndex < widget.material.subtopicContents.length
        ? widget.material.subtopicContents[widget.subtopicIndex]
        : null;
    final isCodeExample = content?.example.contains('\n') ?? false;
    final paragraphContents = content?.paragraphs ?? [widget.material.overview];
    final foundMaterialIndex = learningMaterials.indexOf(widget.material);
    final materialIndex = foundMaterialIndex < 0 ? 0 : foundMaterialIndex;
    final readingTopic =
        '${widget.material.title} '
        '${widget.material.subtopics[widget.subtopicIndex]}';
    final headerCharacter = _readingCharacterId(
      materialIndex,
      widget.subtopicIndex,
    );
    final paragraphCharacter = _readingCharacterId(
      materialIndex,
      widget.subtopicIndex,
      offset: 1,
    );
    final characterParagraphIndex =
        (materialIndex + widget.subtopicIndex) % paragraphContents.length;
    final characterPosition =
        _CardCharacterPosition.values[(materialIndex + widget.subtopicIndex) %
            _CardCharacterPosition.values.length];

    return Scaffold(
      appBar: _materialAppBar('Materi Bacaan'),
      body: _MaterialPageBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ReadingProgressIndicator(progress: widget.readingProgress),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE7EAF7)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF687CCB)
                                .withValues(alpha: 0.09),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.material.title,
                                  style: const TextStyle(
                                    color: Color(0xFF73809A),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  widget.material.subtopics[widget
                                      .subtopicIndex],
                                  style: const TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 19,
                                    height: 1.3,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Image.asset(
                            _readingCharacterAsset(
                              headerCharacter,
                              readingTopic,
                              -1,
                            ),
                            width: 72,
                            height: 82,
                            fit: BoxFit.contain,
                            key: const Key('reading-header-character'),
                            semanticLabel:
                                '$headerCharacter NIVO mendampingi bacaan',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _ContentCard(
                      heading:
                          content?.heading ??
                          '${widget.material.subtopics[widget.subtopicIndex]} — Uraian Materi',
                      paragraphs: paragraphContents,
                      keyPoints:
                          content?.keyPoints ?? widget.material.keyPoints,
                      colorOffset: materialIndex + widget.subtopicIndex,
                      characterParagraphIndex: characterParagraphIndex,
                      characterAsset: _readingCharacterAsset(
                        paragraphCharacter,
                        readingTopic,
                        characterParagraphIndex,
                      ),
                      characterPosition: characterPosition,
                      visual:
                          widget.material.subtopics[widget.subtopicIndex]
                              .toLowerCase()
                              .contains('input, proses')
                          ? const _InputProcessOutputDiagram()
                          : null,
                    ),
                    if (content != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFDCE5FF)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF687CCB)
                                  .withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline_rounded,
                                  color: NivoApp.blue,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Contoh',
                                  style: TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              content.example,
                              textAlign: isCodeExample
                                  ? TextAlign.left
                                  : TextAlign.justify,
                              style: TextStyle(
                                color: Color(0xFF344054),
                                fontSize: 14.5,
                                height: 1.65,
                                fontFamily: isCodeExample ? 'monospace' : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton.icon(
                        key: const Key('mark-subtopic-read'),
                        onPressed: () async {
                          if (!_isRead) {
                            try {
                              await widget.onReadChanged(true);
                            } on Exception catch (error, stackTrace) {
                              if (!context.mounted) return;
                              _showProgressSaveError(
                                context,
                                error,
                                stackTrace,
                              );
                              return;
                            }
                            if (!context.mounted) return;
                            setState(() => _isRead = true);
                          }
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          _isRead
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                        ),
                        label: Text(
                          _isRead
                              ? 'Sudah Selesai Dibaca'
                              : 'Tandai Selesai Dibaca',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: NivoApp.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadingProgressIndicator extends StatelessWidget {
  const _ReadingProgressIndicator({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final boundedProgress = progress.clamp(0.0, 1.0).toDouble();
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Progress Membaca',
                style: TextStyle(
                  color: Color(0xFF64738B),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${(boundedProgress * 100).round()}%',
              key: const Key('subtopic-reading-progress-label'),
              style: const TextStyle(
                color: NivoApp.blue,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            key: const Key('subtopic-reading-progress-bar'),
            value: boundedProgress,
            minHeight: 7,
            backgroundColor: const Color(0xFFE6E8FF),
            valueColor: const AlwaysStoppedAnimation<Color>(NivoApp.blue),
          ),
        ),
      ],
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({
    required this.heading,
    required this.paragraphs,
    required this.keyPoints,
    required this.colorOffset,
    required this.characterParagraphIndex,
    required this.characterAsset,
    required this.characterPosition,
    this.visual,
  });

  final String heading;
  final List<String> paragraphs;
  final List<String> keyPoints;
  final int colorOffset;
  final int characterParagraphIndex;
  final String characterAsset;
  final _CardCharacterPosition characterPosition;
  final Widget? visual;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFECEEFF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: NivoApp.blue,
                  size: 19,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  heading,
                  style: const TextStyle(
                    color: NivoApp.ink,
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (var index = 0; index < paragraphs.length; index++) ...[
          _ReadingParagraphCard(
            index: index,
            paragraph: paragraphs[index],
            colorIndex: colorOffset + index,
            characterAsset: index == characterParagraphIndex
                ? characterAsset
                : null,
            characterPosition: characterPosition,
          ),
          if (index < paragraphs.length - 1) const SizedBox(height: 12),
        ],
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF8DDF0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.lightbulb_rounded,
                    color: Color(0xFFE4B64A),
                    size: 21,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE5FF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Poin Penting',
                        style: TextStyle(
                          color: NivoApp.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (var index = 0; index < keyPoints.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index < keyPoints.length - 1 ? 9 : 0,
                  ),
                  child: index == 0
                      ? Text(
                          keyPoints[index],
                          textAlign: TextAlign.justify,
                          style: const TextStyle(
                            color: NivoApp.ink,
                            fontSize: 14,
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 7),
                              child: Icon(
                                Icons.circle,
                                color: NivoApp.mint,
                                size: 7,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                keyPoints[index],
                                textAlign: TextAlign.justify,
                                style: const TextStyle(
                                  color: NivoApp.ink,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
            ],
          ),
        ),
        if (visual != null) ...[const SizedBox(height: 14), visual!],
      ],
    );
  }
}

enum _CardCharacterPosition { topRight, topLeft, sideRight }

class _ReadingParagraphCard extends StatelessWidget {
  const _ReadingParagraphCard({
    required this.index,
    required this.paragraph,
    required this.colorIndex,
    required this.characterAsset,
    required this.characterPosition,
  });

  final int index;
  final String paragraph;
  final int colorIndex;
  final String? characterAsset;
  final _CardCharacterPosition characterPosition;

  @override
  Widget build(BuildContext context) {
    final (cardColor, badgeColor, iconColor) = switch (colorIndex % 5) {
      0 => (const Color(0xFFF0F7FF), const Color(0xFFDCEEFF), NivoApp.blue),
      1 => (
        const Color(0xFFF8F5FF),
        const Color(0xFFEAE3FF),
        const Color(0xFF7566C8),
      ),
      2 => (
        const Color(0xFFF0FAF5),
        const Color(0xFFDDF4E9),
        const Color(0xFF39876D),
      ),
      3 => (
        const Color(0xFFFFF5F9),
        const Color(0xFFFBE2EF),
        const Color(0xFFC05482),
      ),
      _ => (
        const Color(0xFFFFFAF0),
        const Color(0xFFF8EDCF),
        const Color(0xFF9B741F),
      ),
    };

    final leavesSpaceOnLeft =
        characterAsset != null &&
        characterPosition == _CardCharacterPosition.topLeft;
    final leavesSpaceOnRight = characterAsset != null && !leavesSpaceOnLeft;

    return Padding(
      padding: EdgeInsets.only(top: characterAsset == null ? 0 : 24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            key: Key('reading-paragraph-card-$index'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE8EAF6)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF687CCB).withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: leavesSpaceOnLeft ? 64 : 0,
                    right: leavesSpaceOnRight ? 64 : 0,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          (index + 1).toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: iconColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _readingIconForParagraph(paragraph),
                          color: iconColor,
                          size: 19,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  paragraph,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    color: Color(0xFF344054),
                    fontSize: 14.5,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
          if (characterAsset != null)
            Positioned(
              top: characterPosition == _CardCharacterPosition.sideRight
                  ? -24
                  : -32,
              left: characterPosition == _CardCharacterPosition.topLeft
                  ? -12
                  : null,
              right: characterPosition == _CardCharacterPosition.sideRight
                  ? -24
                  : characterPosition == _CardCharacterPosition.topRight
                  ? 8
                  : null,
              child: _PeekingReadingCharacter(assetPath: characterAsset!),
            ),
        ],
      ),
    );
  }
}

class _PeekingReadingCharacter extends StatelessWidget {
  const _PeekingReadingCharacter({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 72,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minWidth: 82,
          maxWidth: 82,
          minHeight: 126,
          maxHeight: 126,
          child: Image.asset(
            assetPath,
            key: const Key('reading-card-character'),
            width: 82,
            height: 126,
            fit: BoxFit.contain,
            semanticLabel: 'Karakter NIVO mengintip dari tepi kartu',
          ),
        ),
      ),
    );
  }
}

const _readingCharacterIds = ['bunny', 'bear', 'chick', 'frog', 'kitty'];

String _readingCharacterId(
  int materialIndex,
  int subtopicIndex, {
  int offset = 0,
}) {
  return _readingCharacterIds[(materialIndex * 3 + subtopicIndex + offset) %
      _readingCharacterIds.length];
}

String _readingCharacterAsset(String character, String topic, int poseIndex) {
  final normalizedTopic = topic.toLowerCase();
  final isLoop = normalizedTopic.contains('perulangan');
  final isThinking =
      normalizedTopic.contains('berpikir komputasional') ||
      normalizedTopic.contains('percabangan') ||
      normalizedTopic.contains('konsep kondisi');
  final poses = switch (character) {
    'bunny' =>
      isLoop
          ? [
              'melompat senang.png',
              'membaca.png',
              'maskot nivo.png',
              'bingung.png',
              'menyapa.png',
            ]
          : isThinking
          ? [
              'bingung.png',
              'maskot nivo.png',
              'membaca.png',
              'melompat senang.png',
              'menyapa.png',
            ]
          : [
              'membaca.png',
              'bingung.png',
              'maskot nivo.png',
              'melompat senang.png',
              'menyapa.png',
            ],
    'bear' =>
      isThinking
          ? [
              'bear berpikir.png',
              'bear membaca.png',
              'bear memberi semangat.png',
              'bear menyapa.png',
            ]
          : [
              'bear membaca.png',
              'bear berpikir.png',
              'bear menyapa.png',
              'bear memberi semangat.png',
            ],
    'chick' =>
      isLoop
          ? [
              'anak ayam Melompat senang.png',
              'anak ayam Membawa buku.png',
              'anak ayam Bingung.png',
              'ayam menyapa.png',
            ]
          : [
              'anak ayam Membawa buku.png',
              'anak ayam Bingung.png',
              'ayam menyapa.png',
              'anak ayam Melompat senang.png',
            ],
    'frog' =>
      isThinking
          ? [
              'kodok Memberi petunjuk.png',
              'kodok Mengerjakan soal.png',
              'kodok menyapa.png',
              'kodok Berhasil menjawab.png',
            ]
          : [
              'kodok Mengerjakan soal.png',
              'kodok Memberi petunjuk.png',
              'kodok Berhasil menjawab.png',
              'kodok menyapa.png',
            ],
    'kitty' =>
      isThinking
          ? [
              'Kitty berpikir.png',
              'Kitty membaca.png',
              'Kitty senang.png',
              'kitty menyapa.png',
            ]
          : [
              'Kitty membaca.png',
              'Kitty berpikir.png',
              'kitty menyapa.png',
              'Kitty senang.png',
            ],
    _ => ['membaca.png', 'bingung.png', 'maskot nivo.png', 'menyapa.png'],
  };
  final selectedPose = poseIndex < 0
      ? poses.last
      : poses[poseIndex % poses.length];
  return 'assets/characters/$character/$selectedPose';
}

IconData _readingIconForParagraph(String paragraph) {
  final normalized = paragraph.toLowerCase();
  if (normalized.contains('flowchart') || normalized.contains('diagram alir')) {
    return Icons.account_tree_rounded;
  }
  if (normalized.contains('perulangan') || normalized.contains('pengulangan')) {
    return Icons.repeat_rounded;
  }
  if (normalized.contains('percabangan') ||
      normalized.contains('kondisi') ||
      normalized.contains('keputusan')) {
    return Icons.alt_route_rounded;
  }
  if (normalized.contains('pseudocode') || normalized.contains('kode')) {
    return Icons.code_rounded;
  }
  if (normalized.contains('input') || normalized.contains('output')) {
    return Icons.input_rounded;
  }
  if (normalized.contains('variabel') ||
      normalized.contains('tipe data') ||
      normalized.contains('operator')) {
    return Icons.data_object_rounded;
  }
  if (normalized.contains('logika') ||
      normalized.contains('berpikir komputasional')) {
    return Icons.lightbulb_outline_rounded;
  }
  return Icons.menu_book_rounded;
}

class _InputProcessOutputDiagram extends StatelessWidget {
  const _InputProcessOutputDiagram();

  Widget _stage({
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: NivoApp.blue, size: 21),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: NivoApp.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDEBFF)),
      ),
      child: Row(
        children: [
          _stage(
            label: 'Input',
            icon: Icons.keyboard_rounded,
            color: const Color(0xFFE9F2FF),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: NivoApp.blue,
              size: 19,
            ),
          ),
          _stage(
            label: 'Proses',
            icon: Icons.settings_rounded,
            color: const Color(0xFFF0EAFF),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.arrow_forward_rounded,
              color: NivoApp.blue,
              size: 19,
            ),
          ),
          _stage(
            label: 'Output',
            icon: Icons.desktop_windows_rounded,
            color: const Color(0xFFFFEDF6),
          ),
        ],
      ),
    );
  }
}

class _QuestionReview extends StatelessWidget {
  const _QuestionReview({
    required this.questionNumber,
    required this.question,
    required this.selectedOption,
  });

  final int questionNumber;
  final EvaluationQuestion question;
  final int selectedOption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9EEF7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF687CCB).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$questionNumber. ${question.prompt}',
            style: const TextStyle(
              color: NivoApp.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Jawaban benar: ${question.options[question.correctOption]}',
            style: const TextStyle(
              color: NivoApp.blue,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (selectedOption != question.correctOption) ...[
            const SizedBox(height: 4),
            Text(
              'Jawaban kamu: ${question.options[selectedOption]}',
              style: const TextStyle(color: Color(0xFFAA681D), fontSize: 13),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            'Pembahasan: ${question.explanation}',
            style: const TextStyle(
              color: Color(0xFF64738B),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({
    super.key,
    required this.material,
    this.materialIndex,
    this.progressState,
  });

  final LearningMaterial material;
  final int? materialIndex;
  final MaterialProgressState? progressState;

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  late final List<EvaluationQuestion> _questions;
  late final List<int?> _answers;
  int _questionIndex = 0;
  int? _selectedOption;
  bool _isComplete = false;
  bool _showAllDiscussions = false;

  int get _correctAnswers => _answers
      .asMap()
      .entries
      .where((entry) => entry.value == _questions[entry.key].correctOption)
      .length;

  int _correctAnswersForSubtopic(int subtopicIndex) => _answers
      .asMap()
      .entries
      .where(
        (entry) =>
            _questions[entry.key].subtopicIndex == subtopicIndex &&
            entry.value == _questions[entry.key].correctOption,
      )
      .length;

  int _questionCountForSubtopic(int subtopicIndex) => _questions
      .where((question) => question.subtopicIndex == subtopicIndex)
      .length;

  List<bool> get _subtopicMastery => List<bool>.generate(
    widget.material.subtopics.length,
    (index) =>
        _correctAnswersForSubtopic(index) >
        _questionCountForSubtopic(index) / 2,
    growable: false,
  );

  @override
  void initState() {
    super.initState();
    final materialIndex =
        widget.materialIndex ?? learningMaterials.indexOf(widget.material);
    _questions = evaluationQuestionsFor(materialIndex);
    _answers = List<int?>.filled(_questions.length, null);
  }

  Future<void> _continue() async {
    if (_selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jawaban terlebih dahulu.')),
      );
      return;
    }

    _answers[_questionIndex] = _selectedOption;
    if (_questionIndex == _questions.length - 1) {
      final score = (_correctAnswers / _questions.length * 100).round();
      final progressState = widget.progressState;
      final materialIndex =
          widget.materialIndex ?? learningMaterials.indexOf(widget.material);
      if (progressState == null || materialIndex < 0) return;
      try {
        await progressState.recordEvaluation(
          materialIndex,
          score,
          _subtopicMastery,
        );
      } on Exception catch (error, stackTrace) {
        if (!mounted) return;
        _showProgressSaveError(context, error, stackTrace);
        return;
      }
      if (!mounted) return;
      setState(() => _isComplete = true);
      return;
    }

    setState(() {
      _questionIndex++;
      _selectedOption = _answers[_questionIndex];
    });
  }

  void _returnToMaterials() {
    Navigator.of(
      context,
    ).popUntil((route) => route.isFirst || route.settings.name == '/materials');
  }

  @override
  Widget build(BuildContext context) {
    if (_isComplete) return _buildResult(context);
    if (!_canEvaluateMaterial(
      material: widget.material,
      materialIndex: widget.materialIndex,
      progressState: widget.progressState,
    )) {
      return const _EvaluationReadRequirementScreen(title: 'Evaluasi');
    }

    final question = _questions[_questionIndex];

    return Scaffold(
      appBar: _materialAppBar('Evaluasi'),
      body: _MaterialPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.material.title,
                                  style: const TextStyle(
                                    color: Color(0xFF64738B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              _learningCharacter(
                                widget.material.title,
                                size: 72,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Soal ${_questionIndex + 1} dari ${_questions.length}',
                                  key: const Key('question-counter'),
                                  style: const TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${((_questionIndex + 1) / _questions.length * 100).round()}%',
                                style: const TextStyle(
                                  color: NivoApp.blue,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: (_questionIndex + 1) / _questions.length,
                              minHeight: 8,
                              backgroundColor: const Color(0xFFEAF0FF),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                NivoApp.blue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFE9EEF7),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF687CCB)
                                      .withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Text(
                              question.prompt,
                              style: const TextStyle(
                                color: NivoApp.ink,
                                fontSize: 20,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          for (
                            var optionIndex = 0;
                            optionIndex < question.options.length;
                            optionIndex++
                          )
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _AnswerOptionCard(
                                key: Key('evaluation-option-$optionIndex'),
                                label: String.fromCharCode(65 + optionIndex),
                                text: question.options[optionIndex],
                                isSelected: _selectedOption == optionIndex,
                                onTap: () => setState(
                                  () => _selectedOption = optionIndex,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: () async => _continue(),
                        style: FilledButton.styleFrom(
                          backgroundColor: NivoApp.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Lanjut'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context) {
    final score = (_correctAnswers / _questions.length * 100).round();
    final isMastered = score >= 75;
    final subtopicMastery = _subtopicMastery;
    final incorrectQuestionIndexes = [
      for (var index = 0; index < _questions.length; index++)
        if (_answers[index] != _questions[index].correctOption) index,
    ];
    final visibleQuestionIndexes = _showAllDiscussions
        ? List<int>.generate(_questions.length, (index) => index)
        : incorrectQuestionIndexes;
    final materialIndex =
        widget.materialIndex ?? learningMaterials.indexOf(widget.material);
    final hasNextMaterial =
        materialIndex >= 0 && materialIndex < learningMaterials.length - 1;

    return Scaffold(
      appBar: _materialAppBar(
        'Hasil Evaluasi',
        automaticallyImplyLeading: false,
      ),
      body: _MaterialPageBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                              key: const Key('evaluation-result-bunny'),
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
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: const Color(0xFFE9EEF7),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF687CCB)
                                      .withValues(alpha: 0.1),
                                  blurRadius: 22,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 82,
                                  height: 82,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF0FF),
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                  child: Image.asset(
                                    'assets/decorations/trophy.jpg.png',
                                    key: const Key('evaluation-result-trophy'),
                                    fit: BoxFit.contain,
                                    semanticLabel: 'Piala pencapaian',
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Evaluasi Selesai',
                                  style: TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  widget.material.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF64738B),
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  '$score/100',
                                  key: const Key('evaluation-score-out-of-100'),
                                  style: const TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '$score%',
                                  key: const Key('evaluation-score'),
                                  style: const TextStyle(
                                    color: NivoApp.blue,
                                    fontSize: 46,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isMastered
                                        ? const Color(0xFFE5F6F0)
                                        : const Color(0xFFFFEDF1),
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: Text(
                                    isMastered
                                        ? 'Dikuasai'
                                        : 'Perlu Belajar Lagi',
                                    key: const Key('overall-mastery-status'),
                                    style: TextStyle(
                                      color: isMastered
                                          ? const Color(0xFF22866F)
                                          : const Color(0xFFB5475D),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isMastered
                                      ? 'Hebat! Kamu berhasil menguasai materi ini. '
                                            'Lanjutkan ke materi berikutnya.'
                                      : 'Terus semangat! Pelajari kembali materi dan '
                                            'submateri yang belum dikuasai, lalu coba lagi.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF64738B),
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _EvaluationAnswerCount(
                                        key: const Key(
                                          'evaluation-correct-count-card',
                                        ),
                                        label: 'Jawaban benar',
                                        count: _correctAnswers,
                                        color: const Color(0xFF22866F),
                                        backgroundColor: const Color(
                                          0xFFE9F7F1,
                                        ),
                                        icon: Icons.check_circle_rounded,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _EvaluationAnswerCount(
                                        key: const Key(
                                          'evaluation-incorrect-count-card',
                                        ),
                                        label: 'Jawaban salah',
                                        count:
                                            _questions.length - _correctAnswers,
                                        color: const Color(0xFFB5475D),
                                        backgroundColor: const Color(
                                          0xFFFFEDF1,
                                        ),
                                        icon: Icons.cancel_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    key: const Key('evaluation-score-progress'),
                                    value: score / 100,
                                    minHeight: 10,
                                    backgroundColor: const Color(0xFFE9EEF7),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          NivoApp.blue,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '$_correctAnswers dari ${_questions.length} jawaban benar',
                                  key: const Key('evaluation-correct-count'),
                                  style: const TextStyle(
                                    color: Color(0xFF64738B),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE9EEF7)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF687CCB)
                                .withValues(alpha: 0.07),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Penguasaan Submateri',
                            style: TextStyle(
                              color: NivoApp.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          for (
                            var index = 0;
                            index < widget.material.subtopics.length;
                            index++
                          )
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _SubtopicMasteryResult(
                                title: widget.material.subtopics[index],
                                isMastered: subtopicMastery[index],
                                correctAnswers: _correctAnswersForSubtopic(
                                  index,
                                ),
                                totalQuestions: _questionCountForSubtopic(
                                  index,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE9EEF7)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF687CCB)
                                .withValues(alpha: 0.07),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.menu_book_rounded,
                                color: NivoApp.blue,
                                size: 22,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  _showAllDiscussions
                                      ? 'Semua Pembahasan'
                                      : 'Pembahasan Soal yang Salah',
                                  style: const TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (incorrectQuestionIndexes.isEmpty &&
                              !_showAllDiscussions) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE9F7F1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.celebration_rounded,
                                    color: Color(0xFF22866F),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Semua jawaban benar! Hebat, kamu berhasil menjawab seluruh soal.',
                                      style: TextStyle(
                                        color: Color(0xFF287560),
                                        fontSize: 14,
                                        height: 1.45,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (visibleQuestionIndexes.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            for (
                              var position = 0;
                              position < visibleQuestionIndexes.length;
                              position++
                            )
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _EvaluationDiscussionCard(
                                  key: Key(
                                    'evaluation-discussion-card-${visibleQuestionIndexes[position] + 1}',
                                  ),
                                  questionNumber:
                                      visibleQuestionIndexes[position] + 1,
                                  question:
                                      _questions[visibleQuestionIndexes[position]],
                                  selectedOption:
                                      _answers[visibleQuestionIndexes[position]]!,
                                  showCharacter: position == 0,
                                ),
                              ),
                          ],
                          const SizedBox(height: 4),
                          OutlinedButton.icon(
                            key: const Key('evaluation-all-discussions-toggle'),
                            onPressed: () {
                              setState(
                                () =>
                                    _showAllDiscussions = !_showAllDiscussions,
                              );
                            },
                            icon: Icon(
                              _showAllDiscussions
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                            ),
                            label: Text(
                              _showAllDiscussions
                                  ? 'Tutup Semua Pembahasan'
                                  : 'Lihat Semua Pembahasan',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: NivoApp.blue,
                              side: const BorderSide(color: Color(0xFFDCE5FF)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        key: const Key('evaluation-primary-result-action'),
                        onPressed: () {
                          if (isMastered) {
                            _returnToMaterials();
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                settings: const RouteSettings(
                                  name: '/review-recommendations',
                                ),
                                builder: (_) => ReviewRecommendationsScreen(
                                  material: widget.material,
                                  masteredSubtopics: subtopicMastery,
                                  materialIndex: widget.materialIndex,
                                  progressState: widget.progressState,
                                ),
                              ),
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: NivoApp.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          isMastered
                              ? hasNextMaterial
                                    ? 'Lanjut Materi Berikutnya'
                                    : 'Kembali ke Daftar Materi'
                              : 'Pelajari Kembali',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: isMastered
                            ? () => Navigator.of(context).pop()
                            : _returnToMaterials,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: NivoApp.blue,
                          side: const BorderSide(color: Color(0xFFDCE5FF)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Kembali ke Beranda'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EvaluationAnswerCount extends StatelessWidget {
  const _EvaluationAnswerCount({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: NivoApp.ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EvaluationDiscussionCard extends StatelessWidget {
  const _EvaluationDiscussionCard({
    super.key,
    required this.questionNumber,
    required this.question,
    required this.selectedOption,
    required this.showCharacter,
  });

  final int questionNumber;
  final EvaluationQuestion question;
  final int selectedOption;
  final bool showCharacter;

  @override
  Widget build(BuildContext context) {
    final isCorrect = selectedOption == question.correctOption;
    final accent = isCorrect
        ? const Color(0xFF5C67B7)
        : const Color(0xFFB5475D);

    return Padding(
      padding: EdgeInsets.only(top: showCharacter ? 17 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isCorrect
                  ? const Color(0xFFF2F0FF)
                  : const Color(0xFFFFF0F3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCorrect
                    ? const Color(0xFFE4E0FF)
                    : const Color(0xFFFFD8E0),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF687CCB).withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: showCharacter ? 56 : 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          '$questionNumber',
                          style: TextStyle(
                            color: accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          question.prompt,
                          style: const TextStyle(
                            color: NivoApp.ink,
                            fontSize: 14,
                            height: 1.45,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: isCorrect
                          ? const Color(0xFF22866F)
                          : const Color(0xFFB5475D),
                      size: 18,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        isCorrect
                            ? 'Jawabanmu benar'
                            : 'Jawabanmu kurang tepat',
                        style: TextStyle(
                          color: isCorrect
                              ? const Color(0xFF22866F)
                              : const Color(0xFFB5475D),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Jawaban kamu: ${question.options[selectedOption]}',
                  style: const TextStyle(
                    color: Color(0xFF8F4555),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Jawaban benar: ${question.options[question.correctOption]}',
                  style: const TextStyle(
                    color: Color(0xFF287560),
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pembahasan: ${question.explanation}',
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    color: Color(0xFF64738B),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (showCharacter)
            Positioned(
              top: -15,
              right: 12,
              child: Image.asset(
                'assets/characters/bear/bear berpikir.png',
                key: const Key('evaluation-discussion-character'),
                width: 62,
                height: 62,
                fit: BoxFit.contain,
                semanticLabel: 'Bear mendampingi pembahasan',
              ),
            ),
        ],
      ),
    );
  }
}

class RemedialEvaluationScreen extends StatefulWidget {
  const RemedialEvaluationScreen({
    super.key,
    required this.material,
    required this.selectedSubtopicIndexes,
    this.materialIndex,
    this.progressState,
    this.previouslyMasteredSubtopics = const [],
  });

  final LearningMaterial material;
  final List<int> selectedSubtopicIndexes;
  final int? materialIndex;
  final MaterialProgressState? progressState;
  final List<bool> previouslyMasteredSubtopics;

  @override
  State<RemedialEvaluationScreen> createState() =>
      _RemedialEvaluationScreenState();
}

class _RemedialEvaluationScreenState extends State<RemedialEvaluationScreen> {
  late final List<RemedialQuestion> _questions;
  late final List<int?> _answers;
  int _questionIndex = 0;
  int? _selectedOption;
  bool _isComplete = false;

  int get _correctAnswers => _answers
      .asMap()
      .entries
      .where((entry) => entry.value == _questions[entry.key].correctOption)
      .length;

  @override
  void initState() {
    super.initState();
    final materialIndex =
        widget.materialIndex ?? learningMaterials.indexOf(widget.material);
    _questions = buildRemedialQuestions(
      materialIndex,
      widget.selectedSubtopicIndexes,
    );
    _answers = List<int?>.filled(_questions.length, null);
  }

  Future<void> _continue() async {
    if (_selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jawaban terlebih dahulu.')),
      );
      return;
    }

    _answers[_questionIndex] = _selectedOption;
    if (_questionIndex == _questions.length - 1) {
      final score = (_correctAnswers / _questions.length * 100).round();
      final progressState = widget.progressState;
      final materialIndex =
          widget.materialIndex ?? learningMaterials.indexOf(widget.material);
      if (materialIndex < 0 || progressState == null) return;
      final updatedMastery = List<bool>.generate(
        widget.material.subtopics.length,
        (index) =>
            index < widget.previouslyMasteredSubtopics.length &&
            widget.previouslyMasteredSubtopics[index],
      );
      for (final subtopicIndex in widget.selectedSubtopicIndexes) {
        if (subtopicIndex >= 0 && subtopicIndex < updatedMastery.length) {
          updatedMastery[subtopicIndex] =
              _subtopicCorrectAnswers(subtopicIndex) >
              _subtopicQuestionCount(subtopicIndex) / 2;
        }
      }
      try {
        await progressState.recordEvaluation(
          materialIndex,
          score,
          updatedMastery,
          masteryRequiresAllSubtopics: true,
        );
      } on Exception catch (error, stackTrace) {
        if (!mounted) return;
        _showProgressSaveError(context, error, stackTrace);
        return;
      }
      if (!mounted) return;
      setState(() => _isComplete = true);
      return;
    }
    setState(() {
      _questionIndex++;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isComplete) return _buildResult();
    if (!_canEvaluateMaterial(
      material: widget.material,
      materialIndex: widget.materialIndex,
      progressState: widget.progressState,
    )) {
      return const _EvaluationReadRequirementScreen(title: 'Evaluasi Remedial');
    }
    final question = _questions[_questionIndex];

    return Scaffold(
      appBar: _materialAppBar('Evaluasi Remedial'),
      body: _MaterialPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.material.title,
                                  style: const TextStyle(
                                    color: Color(0xFF64738B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              _learningCharacter(
                                widget.material.title,
                                size: 72,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Soal untuk menguji kembali submateri yang perlu dikuasai.',
                            key: Key('remedial-description'),
                            style: TextStyle(
                              color: Color(0xFF64738B),
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: widget.selectedSubtopicIndexes
                                .toSet()
                                .map(
                                  (index) => Chip(
                                    key: Key('remedial-selected-topic-$index'),
                                    label: Text(
                                      widget.material.subtopics[index],
                                    ),
                                    backgroundColor: const Color(0xFFEAF0FF),
                                    labelStyle: const TextStyle(
                                      color: NivoApp.blue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Soal ${_questionIndex + 1} dari ${_questions.length}',
                                  key: const Key('remedial-question-counter'),
                                  style: const TextStyle(
                                    color: NivoApp.ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${((_questionIndex + 1) / _questions.length * 100).round()}%',
                                style: const TextStyle(
                                  color: NivoApp.blue,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              key: const Key('remedial-progress-bar'),
                              value: (_questionIndex + 1) / _questions.length,
                              minHeight: 8,
                              backgroundColor: const Color(0xFFEAF0FF),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                NivoApp.blue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFE9EEF7),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF687CCB)
                                      .withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Text(
                              question.prompt,
                              key: const Key('remedial-question-prompt'),
                              style: const TextStyle(
                                color: NivoApp.ink,
                                fontSize: 20,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          for (
                            var optionIndex = 0;
                            optionIndex < question.options.length;
                            optionIndex++
                          )
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _AnswerOptionCard(
                                key: Key('remedial-option-$optionIndex'),
                                label: String.fromCharCode(65 + optionIndex),
                                text: question.options[optionIndex],
                                isSelected: _selectedOption == optionIndex,
                                onTap: () => setState(
                                  () => _selectedOption = optionIndex,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: () async => _continue(),
                        style: FilledButton.styleFrom(
                          backgroundColor: NivoApp.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Lanjut'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    final score = (_correctAnswers / _questions.length * 100).round();
    final isMastered =
        score >= 75 &&
        List<bool>.generate(
          widget.material.subtopics.length,
          _isSubtopicMastered,
        ).every((value) => value);
    return Scaffold(
      appBar: _materialAppBar('Hasil Remedial'),
      body: _MaterialPageBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE9EEF7)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF687CCB).withValues(alpha: 0.1),
                        blurRadius: 22,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.replay_circle_filled_rounded,
                            color: NivoApp.blue,
                            size: 52,
                          ),
                          const SizedBox(width: 8),
                          _learningCharacter(widget.material.title, size: 82),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Remedial Selesai',
                        style: TextStyle(
                          color: NivoApp.ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$_correctAnswers dari ${_questions.length} jawaban benar',
                        key: const Key('remedial-correct-count'),
                        style: const TextStyle(
                          color: Color(0xFF64738B),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$score/100',
                        key: const Key('remedial-score'),
                        style: const TextStyle(
                          color: NivoApp.blue,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const SizedBox(height: 12),
                      Text(
                        '$score%',
                        key: const Key('remedial-percentage'),
                        style: const TextStyle(
                          color: Color(0xFF64738B),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        key: const Key('remedial-overall-status'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isMastered
                              ? const Color(0xFFE5F6F0)
                              : const Color(0xFFFFF2E2),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          isMastered
                              ? 'Materi berhasil dikuasai'
                              : 'Materi masih perlu dipelajari kembali',
                          style: TextStyle(
                            color: isMastered
                                ? const Color(0xFF22866F)
                                : const Color(0xFFAA681D),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isMastered ? 'Materi berikutnya telah terbuka.' : 'Tinjau kembali submateri yang masih belum dikuasai.',
                        key: const Key('remedial-follow-up-message'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF64738B),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Status Submateri',
                          style: const TextStyle(
                            color: NivoApp.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (
                        var index = 0;
                        index < widget.material.subtopics.length;
                        index++
                      )
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SubtopicMasteryResult(
                            title: widget.material.subtopics[index],
                            isMastered: _isSubtopicMastered(index),
                            correctAnswers: _subtopicCorrectAnswers(index),
                            totalQuestions: _subtopicQuestionCount(index),
                            notMasteredLabel: 'Perlu Dipelajari Kembali',
                          ),
                        ),
                      const SizedBox(height: 10),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Pembahasan',
                          style: TextStyle(
                            color: NivoApp.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (var index = 0; index < _questions.length; index++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _QuestionReview(
                            questionNumber: index + 1,
                            question: _questions[index],
                            selectedOption: _answers[index]!,
                          ),
                        ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          key: const Key('remedial-result-continue'),
                          onPressed: isMastered
                              ? _returnToMaterials
                              : _returnToRecommendations,
                          style: FilledButton.styleFrom(
                            backgroundColor: NivoApp.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('Lanjut ke Daftar Materi'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  int _subtopicCorrectAnswers(int subtopicIndex) {
    return _answers.asMap().entries.where((entry) {
      final question = _questions[entry.key];
      return question.subtopicIndex == subtopicIndex &&
          entry.value == question.correctOption;
    }).length;
  }

  int _subtopicQuestionCount(int subtopicIndex) => _questions
      .where((question) => question.subtopicIndex == subtopicIndex)
      .length;

  bool _isSubtopicMastered(int subtopicIndex) {
    final total = _subtopicQuestionCount(subtopicIndex);
    if (total == 0) {
      return subtopicIndex < widget.previouslyMasteredSubtopics.length &&
          widget.previouslyMasteredSubtopics[subtopicIndex];
    }
    return _subtopicCorrectAnswers(subtopicIndex) > total / 2;
  }

  void _returnToMaterials() {
    Navigator.of(
      context,
    ).popUntil((route) => route.isFirst || route.settings.name == '/materials');
  }

  void _returnToRecommendations() {
    final updatedMastery = List<bool>.generate(
      widget.material.subtopics.length,
      _isSubtopicMastered,
    );
    final navigator = Navigator.of(context);
    navigator.popUntil(
      (route) =>
          route.isFirst || route.settings.name == '/review-recommendations',
    );
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/review-recommendations'),
        builder: (_) => ReviewRecommendationsScreen(
          material: widget.material,
          masteredSubtopics: updatedMastery,
          materialIndex: widget.materialIndex,
          progressState: widget.progressState,
        ),
      ),
    );
  }
}

class ReviewRecommendationsScreen extends StatelessWidget {
  const ReviewRecommendationsScreen({
    super.key,
    required this.material,
    required this.masteredSubtopics,
    this.materialIndex,
    this.progressState,
  }) : assert(masteredSubtopics.length == 3);

  final LearningMaterial material;
  final List<bool> masteredSubtopics;
  final int? materialIndex;
  final MaterialProgressState? progressState;

  void _openSubtopic(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MaterialDetailScreen(
          material: material,
          materialIndex: materialIndex,
          progressState: progressState,
          status: materialIndex != null && progressState != null
              ? progressState!.statusFor(materialIndex!)
              : MaterialStatus.notStarted,
          progress: materialIndex != null && progressState != null
              ? progressState!.progressFor(materialIndex!)
              : 0,
          initialSubtopicIndex: index,
          remedialSubtopicIndexes: [index],
          previouslyMasteredSubtopics: List<bool>.of(masteredSubtopics),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _materialAppBar('Pelajari Kembali'),
      body: _MaterialPageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE7EAF7)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF687CCB)
                              .withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                material.title,
                                style: const TextStyle(
                                  color: NivoApp.ink,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Yuk perkuat bagian yang masih perlu kamu kuasai.',
                                style: TextStyle(
                                  color: Color(0xFF64738B),
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _learningCharacter(material.title, size: 78),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  for (
                    var index = 0;
                    index < material.subtopics.length;
                    index++
                  )
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ReviewRecommendationCard(
                        title: material.subtopics[index],
                        isMastered: masteredSubtopics[index],
                        onReview: () => _openSubtopic(context, index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewRecommendationCard extends StatelessWidget {
  const _ReviewRecommendationCard({
    required this.title,
    required this.isMastered,
    required this.onReview,
  });

  final String title;
  final bool isMastered;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final statusColor = isMastered
        ? const Color(0xFF22866F)
        : const Color(0xFFAA681D);

    return Container(
      key: Key('recommendation-${title.hashCode}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EEF7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF687CCB).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isMastered
                    ? Icons.check_circle_rounded
                    : Icons.replay_circle_filled_rounded,
                color: statusColor,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: NivoApp.ink,
                        fontSize: 15,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isMastered
                          ? 'Sudah Dikuasai'
                          : 'Perlu Dipelajari Kembali',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isMastered) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                key: Key('review-subtopic-${title.hashCode}'),
                onPressed: onReview,
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Pelajari Kembali'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: NivoApp.blue,
                  side: const BorderSide(color: Color(0xFFDCE5FF)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubtopicMasteryResult extends StatelessWidget {
  const _SubtopicMasteryResult({
    required this.title,
    required this.isMastered,
    required this.correctAnswers,
    required this.totalQuestions,
    this.notMasteredLabel = 'Belum Dikuasai',
  });

  final String title;
  final bool isMastered;
  final int correctAnswers;
  final int totalQuestions;
  final String notMasteredLabel;

  @override
  Widget build(BuildContext context) {
    final color = isMastered
        ? const Color(0xFF22866F)
        : const Color(0xFFAA681D);
    final status = isMastered ? 'Dikuasai' : notMasteredLabel;

    return Container(
      key: Key('subtopic-mastery-${title.hashCode}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9EEF7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF687CCB).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isMastered ? Icons.check_circle_rounded : Icons.refresh_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: NivoApp.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$status · $correctAnswers dari $totalQuestions benar',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerOptionCard extends StatelessWidget {
  const _AnswerOptionCard({
    super.key,
    required this.label,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? NivoApp.blue : const Color(0xFFE9EEF7);
    return Material(
      color: isSelected ? const Color(0xFFF0F4FF) : Colors.white,
      elevation: isSelected ? 2 : 1,
      shadowColor: const Color(0xFF687CCB).withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? NivoApp.blue : const Color(0xFFEAF0FF),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : NivoApp.blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: NivoApp.ink,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded, color: NivoApp.blue),
            ],
          ),
        ),
      ),
    );
  }
}

class _MaterialStatusSummary extends StatelessWidget {
  const _MaterialStatusSummary({required this.status, required this.progress});

  final MaterialStatus status;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      MaterialStatus.notStarted => const Color(0xFF77849A),
      MaterialStatus.inProgress => NivoApp.blue,
      MaterialStatus.notMastered => const Color(0xFFC47A22),
      MaterialStatus.mastered => const Color(0xFF22866F),
    };
    final icon = switch (status) {
      MaterialStatus.notStarted => Icons.radio_button_unchecked_rounded,
      MaterialStatus.inProgress => Icons.play_circle_fill_rounded,
      MaterialStatus.notMastered => Icons.error_outline_rounded,
      MaterialStatus.mastered => Icons.check_circle_rounded,
    };
    final detail = switch (status) {
      MaterialStatus.notStarted => 'Belum Dimulai',
      MaterialStatus.inProgress =>
        'Sedang Dipelajari · ${(progress * 100).round()}%',
      MaterialStatus.notMastered => 'Belum Dikuasai',
      MaterialStatus.mastered => 'Dikuasai',
    };

    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            detail,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _NivoWordmark extends StatelessWidget {
  const _NivoWordmark();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFE4ECFF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              color: NivoApp.blue,
              size: 25,
            ),
          ),
        ),
        SizedBox(width: 10),
        Text(
          'NIVO',
          style: TextStyle(
            color: NivoApp.ink,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),
      ],
    );
  }
}
