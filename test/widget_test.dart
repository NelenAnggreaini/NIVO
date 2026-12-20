import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/data/evaluation_questions.dart';
import 'package:flutter_application_1/data/learning_materials.dart';
import 'package:flutter_application_1/models/nivo_avatar.dart';
import 'package:flutter_application_1/models/student_profile.dart';
import 'package:flutter_application_1/screens/nivo_avatar_picker_screen.dart';
import 'package:flutter_application_1/screens/student_profile_screen.dart';
import 'package:flutter_application_1/screens/student_auth_screen.dart';
import 'package:flutter_application_1/widgets/student_account_info_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _testMaterial = LearningMaterial(
  subject: 'Logika Pemrograman',
  title: 'Materi 1 — Pengenalan Logika Pemrograman',
  subtopics: [
    '1. Pengertian Pemrograman dan Logika',
    '2. Berpikir Komputasional',
    '3. Konsep Input, Proses, dan Output',
  ],
  overviewHeading: 'Berpikir terstruktur untuk menyelesaikan masalah',
  overview: 'Logika menyusun langkah penyelesaian masalah.',
  keyPoints: ['Program menjalankan instruksi yang tersusun.'],
);

void main() {
  test('learning content and assessments match the five-topic structure', () {
    expect(learningMaterials, hasLength(5));
    for (final material in learningMaterials) {
      expect(material.subtopics, hasLength(3));
      expect(material.subtopicContents, hasLength(3));
      for (final content in material.subtopicContents) {
        final wordCount = RegExp(r'[A-Za-zÀ-ÿ0-9]+')
            .allMatches(content.paragraphs.join(' '))
            .length;
        expect(wordCount, inInclusiveRange(300, 500), reason: content.heading);
        expect(content.example, isNotEmpty);
        expect(content.keyPoints, isNotEmpty);
      }
    }

    expect(evaluationQuestionBanks, hasLength(5));
    expect(evaluationQuestionBanks.expand((bank) => bank), hasLength(50));
    expect(remedialQuestionBanks, hasLength(5));
    for (var materialIndex = 0; materialIndex < 5; materialIndex++) {
      final questions = evaluationQuestionBanks[materialIndex];
      expect(questions, hasLength(10));
      expect(
        questions.map((question) => question.difficulty).toSet(),
        containsAll(QuestionDifficulty.values),
      );
      for (final question in questions) {
        expect(question.subtopicIndex, inInclusiveRange(0, 2));
        expect(question.prompt, isNotEmpty);
        expect(question.options, hasLength(4));
        expect(question.correctOption, inInclusiveRange(0, 3));
        expect(question.explanation, isNotEmpty);
      }
      for (var subtopicIndex = 0; subtopicIndex < 3; subtopicIndex++) {
        expect(
          questions
              .where((question) => question.subtopicIndex == subtopicIndex)
              .length,
          inInclusiveRange(3, 4),
        );
        expect(
          remedialQuestionBanks[materialIndex][subtopicIndex],
          hasLength(4),
        );
      }
    }
    expect(buildRemedialQuestions(2, [2]), hasLength(4));
  });

  testWidgets('shows the NIVO splash screen and navigates to home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NivoApp());

    expect(find.text('NIVO'), findsOneWidget);
    expect(find.text('Belajar Logika,\nKuasai Pemrograman'), findsOneWidget);
    expect(find.text('Halo, Selamat Datang di NIVO'), findsNothing);
    expect(find.text('Mulai Belajar'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Pengunjung!\u00A0👋'), findsOneWidget);
    expect(find.text('Pilih Materi'), findsOneWidget);
    expect(find.byKey(const Key('home-progress-percent')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('home-progress-percent'))).data,
      '0%',
    );
    expect(find.text('0 dari 5 materi selesai'), findsOneWidget);
    expect(find.text('Belum ada materi yang dibuka'), findsOneWidget);
  });

  testWidgets('splash adapts to a compact phone without layout overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 32);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);

    final progress = MaterialProgressState.guest();
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      MaterialApp(home: SplashScreen(progressState: progress)),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('NIVO'), findsOneWidget);
    expect(find.text('Belajar Logika,\nKuasai Pemrograman'), findsOneWidget);
    expect(find.text('Menyiapkan ruang belajar...'), findsOneWidget);
    final splashScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(splashScaffold.backgroundColor, Colors.transparent);
    expect(
      tester.getSize(find.byKey(const Key('splash-full-screen-background'))),
      tester.getSize(find.byKey(const Key('splash-screen-stack'))),
    );
    expect(
      tester.getSize(find.byKey(const Key('splash-screen-stack'))),
      const Size(320, 640),
    );
    final systemUi = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
    );
    expect(systemUi.value.systemNavigationBarColor, Colors.transparent);
    expect(systemUi.value.systemNavigationBarContrastEnforced, isFalse);
    expect(find.byKey(const Key('splash-nivo-logo')), findsNothing);
    expect(find.byKey(const Key('splash-rabbit-mascot')), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Mulai Belajar'), findsNothing);
    final mascot = tester.widget<Image>(
      find.byKey(const Key('splash-rabbit-mascot')),
    );
    expect(
      (mascot.image as AssetImage).assetName,
      'assets/characters/bunny/membaca.png',
    );
    expect(mascot.fit, BoxFit.contain);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('core screens fit the requested CSS viewport sizes', (
    WidgetTester tester,
  ) async {
    const viewportSizes = [
      Size(320, 568),
      Size(375, 667),
      Size(375, 812),
      Size(390, 844),
      Size(430, 932),
      Size(440, 956),
      Size(360, 800),
      Size(393, 852),
      Size(412, 915),
      Size(432, 960),
      Size(768, 1024),
      Size(1440, 900),
    ];
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState.guest();
    final completeProgress = MaterialProgressState.guest();
    for (
      var index = 0;
      index < learningMaterials[0].subtopics.length;
      index++
    ) {
      await completeProgress.markSubtopicRead(
        0,
        index,
        learningMaterials[0].subtopics.length,
      );
    }
    addTearDown(progress.dispose);
    addTearDown(completeProgress.dispose);

    for (final size in viewportSizes) {
      tester.view.physicalSize = size;

      await tester.pumpWidget(
        MaterialApp(home: SplashScreen(progressState: progress)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Splash at $size');

      await tester.pumpWidget(
        MaterialApp(home: MainNavigationScreen(progressState: progress)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Beranda at $size');
      expect(
        tester.getTopLeft(find.text('Halo, Pengunjung!\u00A0👋')).dy,
        lessThan(size.width > 440 ? 200 : 140),
        reason: 'Beranda must start near the top at $size',
      );
      expect(find.text('Progress Belajar'), findsOneWidget);
      expect(find.text('Sedang Dipelajari'), findsOneWidget);
      expect(find.text('Pilih Materi'), findsOneWidget);
      final bottomNavigation = find.byKey(const Key('main-bottom-navigation'));
      expect(bottomNavigation, findsOneWidget);
      expect(
        tester.getBottomRight(bottomNavigation).dy,
        lessThanOrEqualTo(size.height),
        reason: 'Bottom navigation must stay within the viewport at $size',
      );
      if (size.width <= 440) {
        final homeContentBottom = tester
            .getBottomRight(find.byKey(const Key('home-continue-card')))
            .dy;
        final navigationTop = tester.getTopLeft(bottomNavigation).dy;
        expect(
          navigationTop - homeContentBottom,
          lessThanOrEqualTo(120),
          reason: 'Home content must not leave excessive bottom space at $size',
        );
      }

      await tester.tap(find.byKey(const Key('main-tab-profile')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('guest-profile-card')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('guest-profile-card'))).dy,
        lessThan(260),
        reason: 'Profil tamu must not be vertically centered at $size',
      );
      expect(tester.takeException(), isNull, reason: 'Profil tamu at $size');

      await tester.pumpWidget(
        const MaterialApp(home: StudentAuthScreen(auth: null)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Login at $size');
      expect(
        tester.getTopLeft(find.byKey(const Key('student-auth-form-card'))).dy,
        lessThan(size.height),
        reason: 'Login form must start near the top at $size',
      );
      await tester.ensureVisible(
        find.byKey(const Key('student-auth-toggle-mode')),
      );
      await tester.tap(find.byKey(const Key('student-auth-toggle-mode')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Buat akun siswa NIVO'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Registrasi at $size');

      await tester.pumpWidget(
        const MaterialApp(
          home: NivoAvatarPickerScreen(selectedAvatarId: 'bear'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('nivo-avatar-bear')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Pilih avatar at $size');

      await tester.pumpWidget(
        MaterialApp(home: MaterialsListScreen(progressState: progress)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Daftar Materi at $size');

      await tester.pumpWidget(
        MaterialApp(
          home: MaterialDetailScreen(
            material: learningMaterials[0],
            materialIndex: 0,
            progressState: completeProgress,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Detail Materi at $size');

      await tester.pumpWidget(
        MaterialApp(
          home: SubtopicReadingScreen(
            material: learningMaterials[0],
            subtopicIndex: 0,
            isRead: true,
            readingProgress: 1 / 3,
            onReadChanged: (_) async {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Materi Bacaan at $size');

      await tester.pumpWidget(
        MaterialApp(
          home: EvaluationScreen(
            material: learningMaterials[0],
            materialIndex: 0,
            progressState: completeProgress,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull, reason: 'Evaluasi at $size');

      await tester.pumpWidget(
        MaterialApp(
          home: RemedialEvaluationScreen(
            material: learningMaterials[0],
            materialIndex: 0,
            selectedSubtopicIndexes: const [0],
            progressState: completeProgress,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Evaluasi Remedial at $size',
      );
    }

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('main navigation switches tabs and prompts guest profile login', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = MaterialProgressState.guest();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      progress.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(home: MainNavigationScreen(progressState: progress)),
    );

    expect(find.text('Halo, Pengunjung!\u00A0👋'), findsOneWidget);
    expect(find.byKey(const Key('main-bottom-navigation')), findsOneWidget);

    await tester.tap(find.byKey(const Key('main-tab-materials')));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Materi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('main-tab-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Profil Siswa'), findsOneWidget);
    expect(find.text('Yuk, mulai perjalanan belajarmu!'), findsOneWidget);
    expect(
      find.text(
        'Masuk atau daftar untuk menyimpan progres dan melihat profilmu.',
      ),
      findsOneWidget,
    );
    expect(find.text('Simpan progres belajar'), findsOneWidget);
    expect(find.text('Pilih avatar favoritmu'), findsOneWidget);
    expect(find.byKey(const Key('guest-profile-bunny')), findsOneWidget);
    expect(find.byKey(const Key('guest-profile-card')), findsOneWidget);
    expect(
      tester
          .widget<NavigationBar>(
            find.byKey(const Key('main-bottom-navigation')),
          )
          .selectedIndex,
      2,
    );
    expect(tester.takeException(), isNull);

    final loginButton = find.byKey(const Key('guest-profile-login'));
    await tester.ensureVisible(loginButton);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(loginButton).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(const Key('main-bottom-navigation'))).top,
      ),
    );
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.byType(StudentAuthScreen), findsOneWidget);
  });

  testWidgets('logout confirmation supports cancel and confirm', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                confirmed = await showDialog<bool>(
                  context: context,
                  builder: (_) => const StudentLogoutConfirmationDialog(),
                );
              },
              child: const Text('Open logout confirmation'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open logout confirmation'));
    await tester.pumpAndSettle();
    expect(find.text('Yakin ingin keluar?'), findsOneWidget);
    expect(
      find.text(
        'Apakah kamu yakin ingin keluar dari akun NIVO? '
        'Tenang, seluruh progres dan perjalanan belajarmu tetap '
        'tersimpan. Kamu bisa kembali kapan saja!',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('student-logout-cancel')));
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);

    await tester.tap(find.text('Open logout confirmation'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('student-logout-confirm')));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login fields expose browser credential autofill hints', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: StudentAuthScreen(auth: null)),
    );

    final emailField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('student-auth-email')),
        matching: find.byType(TextField),
      ),
    );
    final passwordField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('student-auth-password')),
        matching: find.byType(TextField),
      ),
    );
    expect(find.byType(AutofillGroup), findsOneWidget);
    expect(emailField.autofillHints, [AutofillHints.username]);
    expect(emailField.keyboardType, TextInputType.emailAddress);
    expect(passwordField.autofillHints, [AutofillHints.password]);
    expect(passwordField.obscureText, isTrue);
    expect(
      find.ancestor(
        of: find.byKey(const Key('student-auth-email')),
        matching: find.byType(AutofillGroup),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const Key('student-auth-toggle-password')),
    );
    await tester.tap(find.byKey(const Key('student-auth-toggle-password')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('student-auth-password')),
              matching: find.byType(TextField),
            ),
          )
          .obscureText,
      isFalse,
    );
    await tester.tap(find.byKey(const Key('student-auth-toggle-password')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('student-auth-toggle-mode')),
    );
    await tester.tap(find.byKey(const Key('student-auth-toggle-mode')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('student-auth-email')),
              matching: find.byType(TextField),
            ),
          )
          .autofillHints,
      [AutofillHints.email],
    );
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('student-auth-password')),
              matching: find.byType(TextField),
            ),
          )
          .autofillHints,
      [AutofillHints.newPassword],
    );
  });

  testWidgets('saved login email can be selected or replaced', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'nivo_saved_login_emails': ['rani@example.com'],
    });
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: StudentAuthScreen(auth: null)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('student-auth-email')), 'rani');
    await tester.pumpAndSettle();

    expect(find.text('rani@example.com'), findsOneWidget);
    expect(
      find.byKey(const Key('student-auth-use-another-account')),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.byKey(const Key('student-auth-use-another-account')),
    );
    await tester.tap(find.byKey(const Key('student-auth-use-another-account')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('student-auth-email')),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      isEmpty,
    );

    await tester.enterText(find.byKey(const Key('student-auth-email')), 'rani');
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('student-auth-saved-email-0')),
    );
    await tester.tap(find.byKey(const Key('student-auth-saved-email-0')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('student-auth-email')),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      'rani@example.com',
    );
    expect(tester.takeException(), isNull);
  });

  test('profiles preserve available avatars and use Bear as the default', () {
    expect(NivoAvatar.all.map((avatar) => avatar.id), [
      'bear',
      'chick',
      'frog',
    ]);
    expect(NivoAvatar.byId('unknown').id, NivoAvatar.defaultAvatar.id);
    for (final removedAvatarId in [
      'rabbit',
      'cat',
      'panda',
      'fox',
      'penguin',
      'koala',
    ]) {
      expect(NivoAvatar.byId(removedAvatarId).id, 'bear');
      expect(
        StudentProfile.fromMap('student-removed', {
          'avatarId': removedAvatarId,
        }).avatarId,
        'bear',
      );
    }
    expect(
      NivoAvatar.all.every((avatar) => avatar.assetPath.startsWith('assets/')),
      isTrue,
    );

    final selectedProfile = StudentProfile.fromMap('student-1', {
      'fullName': 'Rani Putri',
      'email': 'rani@example.com',
      'avatarId': 'fox',
    });
    expect(selectedProfile.uid, 'student-1');
    expect(selectedProfile.fullName, 'Rani Putri');
    expect(selectedProfile.avatarId, 'bear');

    final defaultProfile = StudentProfile.fromMap('student-2', null);
    expect(defaultProfile.avatarId, NivoAvatar.defaultAvatar.id);

    final invalidAvatarProfile = StudentProfile.fromMap('student-3', {
      'avatarId': 'unknown',
    });
    expect(invalidAvatarProfile.avatarId, 'bear');
    for (final avatarId in ['bear', 'chick', 'frog']) {
      expect(NivoAvatar.byId(avatarId).id, avatarId);
      expect(
        StudentProfile.fromMap('student-$avatarId', {
          'avatarId': avatarId,
        }).avatarId,
        avatarId,
      );
    }
  });

  testWidgets(
    'account info formats Indonesian dates and handles missing date',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentAccountInfoSection(
              email: 'rani@example.com',
              creationTime: null,
            ),
          ),
        ),
      );

      expect(find.text('Informasi Akun'), findsOneWidget);
      expect(find.text('rani@example.com'), findsOneWidget);
      expect(find.text('Tidak diketahui'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentAccountInfoSection(
              email: 'rani@example.com',
              creationTime: DateTime(2026, 12, 19, 10),
            ),
          ),
        ),
      );

      expect(find.text('19 Desember 2026'), findsOneWidget);
    },
  );

  testWidgets('avatar gallery only returns the three available choices', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    NivoAvatar? selectedAvatar;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                selectedAvatar = await Navigator.of(context).push<NivoAvatar>(
                  MaterialPageRoute<NivoAvatar>(
                    builder: (_) => const NivoAvatarPickerScreen(
                      selectedAvatarId: 'rabbit',
                    ),
                  ),
                );
              },
              child: const Text('Open avatars'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open avatars'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Avatar NIVO'), findsOneWidget);
    expect(find.text('Bear'), findsOneWidget);
    expect(find.text('Chick'), findsOneWidget);
    expect(find.text('Frog'), findsOneWidget);
    for (final removedAvatarName in [
      'Bunny',
      'Kitty',
      'Panda',
      'Rubah',
      'Penguin',
      'Koala',
    ]) {
      expect(find.text(removedAvatarName), findsNothing);
    }

    for (final avatarId in ['bear', 'chick', 'frog']) {
      if (avatarId != 'bear') {
        await tester.tap(find.text('Open avatars'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byKey(Key('nivo-avatar-$avatarId')));
      await tester.pumpAndSettle();
      expect(selectedAvatar?.id, avatarId);
    }
  });

  testWidgets(
    'home keeps learning progress and materials remain in their tab',
    (WidgetTester tester) async {
      await tester.pumpWidget(const NivoApp());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Progress Belajar'), findsOneWidget);
      expect(find.text('Sedang Dipelajari'), findsOneWidget);
      expect(find.text('Belum ada materi yang dibuka'), findsOneWidget);
      expect(find.text('Target Belajar Hari Ini'), findsNothing);
      expect(find.text('Rekomendasi Materi'), findsNothing);
      expect(find.text('Pencapaian Belajar'), findsNothing);
      expect(find.text('Lihat seluruh materi pembelajaran'), findsNothing);
      await tester.tap(find.byKey(const Key('main-tab-materials')));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Materi'), findsOneWidget);
      expect(
        find.text('Yuk pilih materi yang ingin kamu pelajari.'),
        findsOneWidget,
      );
      expect(
        find.text('Materi 1 — Pengenalan Logika Pemrograman'),
        findsOneWidget,
      );
      expect(
        find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
        findsOneWidget,
      );
      expect(
        find.text('Materi 3 — Variabel, Tipe Data, dan Operator'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Materi 4 — Struktur Percabangan'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Materi 4 — Struktur Percabangan'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Materi 5 — Struktur Perulangan'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Materi 5 — Struktur Perulangan'), findsOneWidget);
    },
  );

  testWidgets('home content remains usable on a compact phone width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = MaterialProgressState.guest();
    addTearDown(progress.dispose);
    await progress.rememberLastOpenedSubtopic(0, 2);
    await progress.markSubtopicRead(0, 2, 3);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(progressState: progress)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-mascot')), findsOneWidget);
    final homeMascot = tester.widget<Image>(
      find.byKey(const Key('home-mascot-character')),
    );
    expect(
      (homeMascot.image as AssetImage).assetName,
      'assets/characters/bunny/menyapa.png',
    );
    expect(find.text('Progress Belajar'), findsOneWidget);
    expect(find.text('Sedang Dipelajari'), findsOneWidget);
    expect(find.text('Terakhir dibaca'), findsOneWidget);
    await tester.ensureVisible(find.text('Lanjutkan Membaca'));
    expect(find.text('Lanjutkan Membaca'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('last opened subtopic persists and can be resumed from home', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();

    await tester.pumpWidget(
      MaterialApp(
        home: MaterialDetailScreen(
          material: learningMaterials[0],
          materialIndex: 0,
          progressState: progress,
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const Key('subtopic-card-1')));
    await tester.tap(find.byKey(const Key('subtopic-card-1')));
    await tester.pumpAndSettle();

    expect(find.text('Materi Bacaan'), findsOneWidget);
    expect(progress.lastOpenedMaterialIndex, 0);
    expect(progress.lastOpenedSubtopicIndex, 1);
    expect(find.text('Tandai Selesai Dibaca'), findsOneWidget);

    final restoredProgress = await MaterialProgressState.load();
    expect(restoredProgress.lastOpenedMaterialIndex, 0);
    expect(restoredProgress.lastOpenedSubtopicIndex, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          progressState: restoredProgress,
          isAuthenticated: true,
        ),
      ),
    );
    expect(
      find.text('Materi 1 — Pengenalan Logika Pemrograman'),
      findsOneWidget,
    );
    expect(find.text('2. Berpikir Komputasional'), findsOneWidget);
    expect(find.textContaining('Belum selesai dibaca'), findsOneWidget);

    await tester.ensureVisible(find.text('Lanjutkan Membaca'));
    await tester.tap(find.text('Lanjutkan Membaca'));
    await tester.pumpAndSettle();
    expect(find.text('Materi Bacaan'), findsOneWidget);
    expect(find.text('2. Berpikir Komputasional'), findsOneWidget);
  });

  testWidgets('guest sees all materials locked and is prompted to log in', (
    WidgetTester tester,
  ) async {
    final progress = MaterialProgressState.guest();
    await tester.pumpWidget(
      MaterialApp(home: MaterialsListScreen(progressState: progress)),
    );

    expect(progress.statusFor(0), MaterialStatus.notStarted);
    expect(progress.isUnlocked(0), isTrue);
    for (var number = 1; number <= 5; number++) {
      await _expectMaterialCard(
        tester,
        number: number,
        access: 'Terkunci',
        icon: Icons.lock_rounded,
      );
    }

    final firstMaterial = find.text('Materi 1 — Pengenalan Logika Pemrograman');
    await tester.scrollUntilVisible(
      firstMaterial,
      -300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, 120));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('material-card-1')));
    await tester.pumpAndSettle();
    expect(find.byType(StudentAuthScreen), findsOneWidget);
    expect(find.text('Detail Materi'), findsNothing);
    progress.dispose();
  });

  testWidgets('materials list fits a compact phone width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = MaterialProgressState.guest();
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      MaterialApp(home: MaterialsListScreen(progressState: progress)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daftar Materi'), findsOneWidget);
    expect(
      find.text('Yuk pilih materi yang ingin kamu pelajari.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('materials-header-mascot')), findsOneWidget);
    final firstIllustration = tester.widget<Image>(
      find.byKey(const Key('material-illustration-1')),
    );
    expect(
      (firstIllustration.image as AssetImage).assetName,
      'assets/materials/Logika pemrograman.png',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('material-card-5')),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reading screens preserve full content on compact phones', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final usedCharacterSpecies = <String>{};
    for (final material in learningMaterials) {
      for (var index = 0; index < material.subtopics.length; index++) {
        final content = material.subtopicContents[index];
        await tester.pumpWidget(
          MaterialApp(
            home: SubtopicReadingScreen(
              material: material,
              subtopicIndex: index,
              isRead: false,
              readingProgress: 0,
              onReadChanged: (_) async {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(content.heading), findsOneWidget);
        for (
          var paragraphIndex = 0;
          paragraphIndex < content.paragraphs.length;
          paragraphIndex++
        ) {
          final paragraph = content.paragraphs[paragraphIndex];
          expect(find.text(paragraph), findsOneWidget);
          expect(
            tester.widget<Text>(find.text(paragraph)).textAlign,
            TextAlign.justify,
          );
          expect(
            find.byKey(Key('reading-paragraph-card-$paragraphIndex')),
            findsOneWidget,
          );
        }
        expect(
          find.byKey(
            Key('reading-paragraph-card-${content.paragraphs.length}'),
          ),
          findsNothing,
        );
        for (final point in content.keyPoints) {
          expect(find.text(point), findsOneWidget);
        }
        expect(find.text(content.example), findsOneWidget);
        expect(find.text('Poin Penting'), findsOneWidget);
        final readingCharacterAssets = tester
            .widgetList<Image>(find.byType(Image))
            .map((image) => image.image)
            .whereType<AssetImage>()
            .map((image) => image.assetName)
            .where((asset) => asset.startsWith('assets/characters/'))
            .toList();
        expect(readingCharacterAssets, hasLength(2));
        final characterSpecies = readingCharacterAssets
            .map((asset) => asset.split('/')[2])
            .toSet();
        expect(characterSpecies, hasLength(2));
        usedCharacterSpecies.addAll(characterSpecies);
        expect(find.byKey(const Key('reading-card-character')), findsOneWidget);
        expect(
          find.byKey(const Key('subtopic-reading-progress-bar')),
          findsOneWidget,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${material.subtopics[index]} should fit a compact screen',
        );
      }
    }
    expect(
      usedCharacterSpecies,
      containsAll(['bunny', 'bear', 'chick', 'frog', 'kitty']),
    );
  });

  test(
    'guest and user progress remain separate from legacy preferences',
    () async {
      SharedPreferences.setMockInitialValues({
        'nivo_progress_statuses': ['mastered'],
        'nivo_progress_statuses_user_alice': ['inProgress'],
      });

      final guest = MaterialProgressState.guest();
      await _markAllSubtopicsRead(guest, materialIndex: 1);
      await guest.recordEvaluation(1, 75, List<bool>.filled(3, true));
      final legacy = await MaterialProgressState.load();
      final alice = await MaterialProgressState.load(userId: 'alice');
      final bob = await MaterialProgressState.load(userId: 'bob');

      expect(legacy.statusFor(0), MaterialStatus.mastered);
      expect(legacy.statusFor(1), MaterialStatus.notStarted);
      expect(alice.statusFor(0), MaterialStatus.inProgress);
      expect(bob.statusFor(0), MaterialStatus.notStarted);
      expect(bob.statusFor(1), MaterialStatus.notStarted);

      guest.dispose();
      legacy.dispose();
      alice.dispose();
      bob.dispose();
    },
  );

  testWidgets('mastery unlocks the next material in sequence', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialsListScreen(
          progressState: progress,
          isAuthenticated: true,
        ),
      ),
    );

    await _expectMaterialCard(
      tester,
      number: 1,
      access: 'Terbuka',
      icon: Icons.lock_open_rounded,
      status: 'Belum Dimulai',
    );
    await _expectMaterialCard(
      tester,
      number: 2,
      access: 'Terkunci',
      icon: Icons.lock_rounded,
    );

    await _markAllSubtopicsRead(progress);
    await progress.recordEvaluation(0, 75, List<bool>.filled(3, true));
    await tester.pump();
    expect(progress.isUnlocked(1), isTrue);
    expect(progress.isUnlocked(2), isFalse);
    await _expectMaterialCard(
      tester,
      number: 1,
      access: 'Terbuka',
      icon: Icons.lock_open_rounded,
      status: 'Dikuasai',
    );
    await _expectMaterialCard(
      tester,
      number: 2,
      access: 'Terbuka',
      icon: Icons.lock_open_rounded,
      status: 'Belum Dimulai',
    );
    for (var number = 3; number <= 5; number++) {
      await _expectMaterialCard(
        tester,
        number: number,
        access: 'Terkunci',
        icon: Icons.lock_rounded,
      );
    }

    await tester.ensureVisible(
      find.text('Materi 3 — Variabel, Tipe Data, dan Operator'),
    );
    await tester.tap(find.text('Materi 3 — Variabel, Tipe Data, dan Operator'));
    await tester.pumpAndSettle();
    expect(
      find.text('Selesaikan dan kuasai materi sebelumnya terlebih dahulu.'),
      findsOneWidget,
    );
    expect(find.text('Detail Materi'), findsNothing);
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
    );
    await tester.tap(find.text('Materi 2 — Algoritma dan Penyajian Algoritma'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Materi'), findsOneWidget);
    expect(
      find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
      findsOneWidget,
    );

    await _markAllSubtopicsRead(progress, materialIndex: 1);
    await progress.recordEvaluation(1, 75, List<bool>.filled(3, true));
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialsListScreen(
          progressState: progress,
          isAuthenticated: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(progress.isUnlocked(2), isTrue);
    expect(progress.isUnlocked(3), isFalse);
    expect(progress.statusFor(0), MaterialStatus.mastered);
    expect(progress.statusFor(1), MaterialStatus.mastered);
    expect(progress.statusFor(2), MaterialStatus.notStarted);

    progress.dispose();
  });

  testWidgets('detail reading progress leads to the selected evaluation', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final progress = MaterialProgressState();
    final material = learningMaterials[0];
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialDetailScreen(
          material: material,
          materialIndex: 0,
          progressState: progress,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Materi 1 — Pengenalan Logika Pemrograman'),
      findsOneWidget,
    );
    expect(find.text('Progress Membaca'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Dikuasai'), findsNothing);

    for (var index = 0; index < 3; index++) {
      final subtopic = find.byKey(Key('subtopic-card-$index'));
      await tester.ensureVisible(subtopic);
      await tester.tap(subtopic);
      await tester.pumpAndSettle();
      expect(find.text('Materi Bacaan'), findsOneWidget);
      final readingHeadings = [
        'Pengertian Pemrograman dan Logika',
        'Berpikir Komputasional',
        'Konsep Input, Proses, dan Output',
      ];
      expect(find.text(readingHeadings[index]), findsOneWidget);
      expect(find.text('${(index / 3 * 100).round()}%'), findsOneWidget);
      if (index == 2) {
        expect(find.text('Input'), findsOneWidget);
        expect(find.text('Proses'), findsOneWidget);
        expect(find.text('Output'), findsOneWidget);
      }
      expect(find.text('Contoh'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('mark-subtopic-read')));
      await tester.tap(find.byKey(const Key('mark-subtopic-read')));
      await tester.pumpAndSettle();
      expect(find.text('${((index + 1) / 3 * 100).round()}%'), findsOneWidget);
    }

    expect(progress.statusFor(0), MaterialStatus.inProgress);
    expect(progress.progressFor(0), 1);
    expect(progress.statusFor(0), isNot(MaterialStatus.mastered));

    await tester.tap(find.text('Mulai Evaluasi'));
    await tester.pumpAndSettle();
    expect(find.text('Soal 1 dari 10'), findsOneWidget);
    expect(
      find.text('Materi 1 — Pengenalan Logika Pemrograman'),
      findsOneWidget,
    );

    progress.dispose();
  });

  testWidgets(
    'regular and remedial evaluations stay locked until every subtopic is read',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final progress = MaterialProgressState();
      addTearDown(progress.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: MaterialDetailScreen(
            material: _testMaterial,
            materialIndex: 0,
            progressState: progress,
            remedialSubtopicIndexes: const [1],
          ),
        ),
      );

      FilledButton regularButton() => tester.widget<FilledButton>(
        find.byKey(const Key('start-regular-evaluation')),
      );
      OutlinedButton remedialButton() => tester.widget<OutlinedButton>(
        find.byKey(const Key('start-remedial-evaluation')),
      );

      expect(regularButton().onPressed, isNull);
      expect(remedialButton().onPressed, isNull);
      expect(
        find.byKey(const Key('evaluation-reading-notice')),
        findsOneWidget,
      );

      for (var index = 0; index < _testMaterial.subtopics.length; index++) {
        final card = find.byKey(Key('subtopic-card-$index'));
        await tester.ensureVisible(card);
        await tester.tap(card);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('mark-subtopic-read')));
        await tester.tap(find.byKey(const Key('mark-subtopic-read')));
        await tester.pumpAndSettle();

        if (index < _testMaterial.subtopics.length - 1) {
          expect(regularButton().onPressed, isNull);
          expect(remedialButton().onPressed, isNull);
        }
      }

      expect(regularButton().onPressed, isNotNull);
      expect(remedialButton().onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('start-regular-evaluation')));
      await tester.pumpAndSettle();
      expect(find.text('Soal 1 dari 10'), findsOneWidget);
    },
  );

  testWidgets('evaluation routes cannot bypass the all-read requirement', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();
    addTearDown(progress.dispose);

    await expectLater(
      progress.recordEvaluation(0, 75, [true, true, true]),
      throwsStateError,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationScreen(
          material: _testMaterial,
          materialIndex: 0,
          progressState: progress,
        ),
      ),
    );
    expect(
      find.byKey(const Key('evaluation-reading-required')),
      findsOneWidget,
    );
    expect(find.text('Soal 1 dari 10'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: RemedialEvaluationScreen(
          material: _testMaterial,
          selectedSubtopicIndexes: const [0],
          materialIndex: 0,
          progressState: progress,
        ),
      ),
    );
    expect(
      find.byKey(const Key('evaluation-reading-required')),
      findsOneWidget,
    );
    expect(find.text('Soal 1 dari 4'), findsNothing);
  });

  test(
    'serialized progress saves restore reading, evaluation, and last position',
    () async {
      SharedPreferences.setMockInitialValues({});
      final progress = await MaterialProgressState.load(userId: 'alice');

      await Future.wait([
        progress.markSubtopicRead(0, 0, 3),
        progress.markSubtopicRead(0, 1, 3),
        progress.markSubtopicRead(0, 2, 3),
        progress.rememberLastOpenedSubtopic(4, 2),
      ]);
      await progress.recordEvaluation(0, 74, [true, false, false]);

      final restored = await MaterialProgressState.load(userId: 'alice');
      expect(restored.readSubtopicsFor(0, 3), [true, true, true]);
      expect(restored.statusFor(0), MaterialStatus.notMastered);
      expect(restored.progressFor(0), 1);
      expect(restored.masteredCount, 0);
      expect(restored.overallProgress, closeTo(0.2, 0.0001));
      expect(restored.evaluationScoreFor(0), 74);
      expect(restored.lastOpenedMaterialIndex, 4);
      expect(restored.lastOpenedSubtopicIndex, 2);

      await restored.recordEvaluation(0, 75, [true, true, true]);
      expect(restored.statusFor(0), MaterialStatus.mastered);
      expect(restored.progressFor(0), 1);
      progress.dispose();
      restored.dispose();
    },
  );

  test('read progress restores without a subtopic mastery record', () async {
    SharedPreferences.setMockInitialValues({
      'nivo_read_subtopics_user_alice': '{"0":[true,false,true]}',
    });

    final progress = await MaterialProgressState.load(userId: 'alice');
    expect(progress.readSubtopicsFor(0, 3), [true, false, true]);
    expect(progress.progressFor(0), closeTo(2 / 3, 0.0001));
    expect(progress.statusFor(0), MaterialStatus.inProgress);
    progress.dispose();
  });

  test(
    'switching UIDs restores isolated progress and reading positions',
    () async {
      SharedPreferences.setMockInitialValues({});
      final progress = await MaterialProgressState.load(userId: 'alice');

      await progress.markSubtopicRead(0, 0, 3);
      await progress.rememberLastOpenedSubtopic(0, 0);
      await progress.switchUser('bob');
      expect(progress.statusFor(0), MaterialStatus.notStarted);
      expect(progress.readSubtopicsFor(0, 3), [false, false, false]);
      expect(progress.lastOpenedMaterialIndex, isNull);

      await progress.markSubtopicRead(1, 2, 3);
      await progress.rememberLastOpenedSubtopic(1, 2);
      await progress.switchUser('alice');
      expect(progress.statusFor(0), MaterialStatus.inProgress);
      expect(progress.readSubtopicsFor(0, 3), [true, false, false]);
      expect(progress.lastOpenedMaterialIndex, 0);
      expect(progress.lastOpenedSubtopicIndex, 0);

      final bob = await MaterialProgressState.load(userId: 'bob');
      expect(bob.statusFor(0), MaterialStatus.notStarted);
      expect(bob.statusFor(1), MaterialStatus.inProgress);
      expect(bob.readSubtopicsFor(1, 3), [false, false, true]);
      expect(bob.lastOpenedMaterialIndex, 1);
      expect(bob.lastOpenedSubtopicIndex, 2);
      progress.dispose();
      bob.dispose();
    },
  );

  test('logout and sign-in with the same UID restore saved progress', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = await MaterialProgressState.load(userId: 'alice');

    await _markAllSubtopicsRead(progress, materialIndex: 0);
    await progress.recordEvaluation(0, 82, [true, true, false]);
    await progress.markSubtopicRead(1, 1, 3);
    await progress.rememberLastOpenedSubtopic(1, 1);
    await progress.flushPendingSaves();

    await progress.switchUser(null);
    final preferences = await SharedPreferences.getInstance();
    expect(
      preferences.containsKey('nivo_progress_statuses_user_alice'),
      isTrue,
    );
    expect(progress.statusFor(0), MaterialStatus.notStarted);

    await progress.switchUser('alice');
    expect(progress.statusFor(0), MaterialStatus.mastered);
    expect(progress.evaluationScoreFor(0), 82);
    expect(progress.subtopicMasteryFor(0), [true, true, false]);
    expect(progress.statusFor(1), MaterialStatus.inProgress);
    expect(progress.readSubtopicsFor(1, 3), [false, true, false]);
    expect(progress.lastOpenedMaterialIndex, 1);
    expect(progress.lastOpenedSubtopicIndex, 1);
    progress.dispose();
  });

  testWidgets(
    'evaluation requires answers and shows a result after ten questions',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final progress = MaterialProgressState();
      await _markAllSubtopicsRead(progress);
      addTearDown(progress.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: EvaluationScreen(
            material: _testMaterial,
            materialIndex: 0,
            progressState: progress,
          ),
        ),
      );

      expect(find.text('Soal 1 dari 10'), findsOneWidget);
      expect(find.byKey(const Key('evaluation-option-0')), findsOneWidget);
      expect(find.byKey(const Key('evaluation-option-1')), findsOneWidget);
      expect(find.byKey(const Key('evaluation-option-2')), findsOneWidget);
      expect(find.byKey(const Key('evaluation-option-3')), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pump();
      expect(find.text('Soal 1 dari 10'), findsOneWidget);
      expect(find.text('Pilih jawaban terlebih dahulu.'), findsOneWidget);
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('evaluation-option-1')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      await tester.tap(find.byKey(const Key('evaluation-option-2')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Soal 2 dari 10'), findsOneWidget);

      for (var question = 1; question < 10; question++) {
        expect(find.text('Soal ${question + 1} dari 10'), findsOneWidget);
        await tester.tap(find.byKey(const Key('evaluation-option-0')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lanjut'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Hasil Evaluasi'), findsOneWidget);
      expect(find.text('Evaluasi Selesai'), findsOneWidget);
      expect(find.text('Perlu Belajar Lagi'), findsOneWidget);
      expect(find.text('Pelajari Kembali'), findsOneWidget);
      expect(find.byKey(const Key('evaluation-correct-count')), findsOneWidget);
      expect(find.byKey(const Key('evaluation-score')), findsOneWidget);
    },
  );

  testWidgets(
    'evaluation result defaults to wrong answers and can show all discussions',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final progress = MaterialProgressState();
      await _markAllSubtopicsRead(progress);
      addTearDown(progress.dispose);

      final questions = evaluationQuestionsFor(0);
      final options =
          questions.map((question) => question.correctOption).toList()
            ..[0] =
                (questions[0].correctOption + 1) % questions[0].options.length;
      await tester.pumpWidget(
        MaterialApp(
          home: EvaluationScreen(
            material: _testMaterial,
            materialIndex: 0,
            progressState: progress,
          ),
        ),
      );
      await _answerEvaluation(tester, options);

      expect(find.text('90%'), findsOneWidget);
      expect(
        find.byKey(const Key('evaluation-discussion-card-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('evaluation-discussion-card-2')),
        findsNothing,
      );
      expect(find.text('Lihat Semua Pembahasan'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('evaluation-all-discussions-toggle')),
      );
      await tester.tap(
        find.byKey(const Key('evaluation-all-discussions-toggle')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('evaluation-discussion-card-10')),
        findsOneWidget,
      );
      expect(find.text('Tutup Semua Pembahasan'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('evaluation-all-discussions-toggle')),
      );
      await tester.tap(
        find.byKey(const Key('evaluation-all-discussions-toggle')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('evaluation-discussion-card-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('evaluation-discussion-card-2')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'all-correct result congratulates and still reveals all discussions',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final progress = MaterialProgressState();
      await _markAllSubtopicsRead(progress);
      addTearDown(progress.dispose);

      final questions = evaluationQuestionsFor(0);
      await tester.pumpWidget(
        MaterialApp(
          home: EvaluationScreen(
            material: _testMaterial,
            materialIndex: 0,
            progressState: progress,
          ),
        ),
      );
      await _answerEvaluation(
        tester,
        questions.map((question) => question.correctOption).toList(),
      );

      expect(
        find.text(
          'Semua jawaban benar! Hebat, kamu berhasil menjawab seluruh soal.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('evaluation-discussion-card-1')),
        findsNothing,
      );
      expect(find.text('Lihat Semua Pembahasan'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const Key('evaluation-all-discussions-toggle')),
      );
      await tester.tap(
        find.byKey(const Key('evaluation-all-discussions-toggle')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('evaluation-discussion-card-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('evaluation-discussion-card-10')),
        findsOneWidget,
      );
    },
  );

  testWidgets('all-wrong result immediately displays every wrong answer', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();
    await _markAllSubtopicsRead(progress);
    addTearDown(progress.dispose);

    final questions = evaluationQuestionsFor(0);
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationScreen(
          material: _testMaterial,
          materialIndex: 0,
          progressState: progress,
        ),
      ),
    );
    await _answerEvaluation(
      tester,
      questions
          .map(
            (question) =>
                (question.correctOption + 1) % question.options.length,
          )
          .toList(),
    );

    for (
      var questionNumber = 1;
      questionNumber <= questions.length;
      questionNumber++
    ) {
      expect(
        find.byKey(Key('evaluation-discussion-card-$questionNumber')),
        findsOneWidget,
      );
    }
  });

  testWidgets('last material result does not offer a missing next material', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();
    final materialIndex = learningMaterials.length - 1;
    await _markAllSubtopicsRead(progress, materialIndex: materialIndex);
    addTearDown(progress.dispose);

    final material = learningMaterials[materialIndex];
    final questions = evaluationQuestionsFor(materialIndex);
    await tester.pumpWidget(
      MaterialApp(
        home: EvaluationScreen(
          material: material,
          materialIndex: materialIndex,
          progressState: progress,
        ),
      ),
    );
    await _answerEvaluation(
      tester,
      questions.map((question) => question.correctOption).toList(),
    );

    expect(find.text('Kembali ke Daftar Materi'), findsOneWidget);
    expect(find.text('Lanjut Materi Berikutnya'), findsNothing);
  });

  testWidgets('a score below 75 offers review and does not master material', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();
    await _markAllSubtopicsRead(progress);
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialsListScreen(
          progressState: progress,
          isAuthenticated: true,
        ),
      ),
    );

    await tester.tap(find.text(_testMaterial.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai Evaluasi'));
    await tester.pumpAndSettle();
    await _answerEvaluation(tester, _evaluationOptions(masteredSubtopics: {0}));

    expect(find.text('Perlu Belajar Lagi'), findsOneWidget);
    expect(find.text('Pelajari Kembali'), findsOneWidget);
    expect(find.text('Lanjut Materi Berikutnya'), findsNothing);
    expect(progress.statusFor(0), isNot(MaterialStatus.mastered));

    await tester.ensureVisible(find.text('Pelajari Kembali'));
    await tester.tap(find.text('Pelajari Kembali'));
    await tester.pumpAndSettle();

    expect(
      find.text('Yuk perkuat bagian yang masih perlu kamu kuasai.'),
      findsOneWidget,
    );
    expect(find.text(_testMaterial.subtopics[0]), findsOneWidget);
    expect(find.text(_testMaterial.subtopics[1]), findsOneWidget);
    expect(find.text(_testMaterial.subtopics[2]), findsOneWidget);
    expect(find.text('Sudah Dikuasai'), findsOneWidget);
    expect(find.text('Perlu Dipelajari Kembali'), findsNWidgets(2));
    expect(find.text('Pelajari Kembali'), findsNWidgets(3));
    expect(
      find.byKey(Key('review-subtopic-${_testMaterial.subtopics[1].hashCode}')),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(Key('review-subtopic-${_testMaterial.subtopics[1].hashCode}')),
    );
    await tester.tap(
      find.byKey(Key('review-subtopic-${_testMaterial.subtopics[1].hashCode}')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Detail Materi'), findsOneWidget);
    expect(find.text(_testMaterial.subtopics[1]), findsOneWidget);
    final selectedSubtopicRect = tester.getRect(
      find.byKey(const Key('subtopic-card-1')),
    );
    expect(selectedSubtopicRect.top, greaterThan(0));
    expect(selectedSubtopicRect.top, lessThan(600));

    await tester.tap(find.byKey(const Key('start-remedial-evaluation')));
    await tester.pumpAndSettle();
    expect(find.text('Evaluasi Remedial'), findsOneWidget);
    expect(find.text('Soal 1 dari 4'), findsOneWidget);
    expect(find.text(_testMaterial.subtopics[1]), findsOneWidget);
    final remedialPrompt = tester.widget<Text>(
      find.byKey(const Key('remedial-question-prompt')),
    );
    expect(remedialPrompt.data, contains('Membagi tugas menyusun jadwal'));

    await tester.tap(find.text('Lanjut'));
    await tester.pump();
    expect(find.text('Soal 1 dari 4'), findsOneWidget);
    expect(find.text('Pilih jawaban terlebih dahulu.'), findsOneWidget);
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    for (var questionIndex = 0; questionIndex < 4; questionIndex++) {
      final option = find.byKey(
        Key('remedial-option-${_remedialOptions(0, [1])[questionIndex]}'),
      );
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      if (questionIndex < 3) {
        expect(find.text('Soal ${questionIndex + 2} dari 4'), findsOneWidget);
      }
    }

    expect(find.text('Hasil Remedial'), findsOneWidget);
    expect(find.text('Remedial Selesai'), findsOneWidget);
    expect(find.byKey(const Key('remedial-correct-count')), findsOneWidget);
    expect(find.byKey(const Key('remedial-score')), findsOneWidget);
    expect(find.text('Materi masih perlu dipelajari kembali'), findsOneWidget);
    expect(find.textContaining('Perlu Dipelajari Kembali ·'), findsNWidgets(2));
    expect(progress.statusFor(0), isNot(MaterialStatus.mastered));

    await tester.ensureVisible(
      find.byKey(const Key('remedial-result-continue')),
    );
    await tester.tap(find.byKey(const Key('remedial-result-continue')));
    await tester.pumpAndSettle();
    expect(
      find.text('Yuk perkuat bagian yang masih perlu kamu kuasai.'),
      findsOneWidget,
    );
    expect(find.text('Perlu Dipelajari Kembali'), findsNWidgets(2));
    expect(find.text('Materi berhasil dikuasai'), findsNothing);
    progress.dispose();
  });

  testWidgets(
    'passing remedial masters material and returns to materials list',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final progress = MaterialProgressState();
      await _markAllSubtopicsRead(progress);
      await tester.pumpWidget(
        MaterialApp(
          home: MaterialsListScreen(
            progressState: progress,
            isAuthenticated: true,
          ),
        ),
      );
      await tester.tap(find.text(_testMaterial.title));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai Evaluasi'));
      await tester.pumpAndSettle();
      await _answerEvaluation(
        tester,
        _evaluationOptions(masteredSubtopics: {0, 2}),
      );
      await tester.ensureVisible(find.text('Pelajari Kembali'));
      await tester.tap(find.text('Pelajari Kembali'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(
          Key('review-subtopic-${_testMaterial.subtopics[1].hashCode}'),
        ),
      );
      await tester.tap(
        find.byKey(
          Key('review-subtopic-${_testMaterial.subtopics[1].hashCode}'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('start-remedial-evaluation')));
      await tester.pumpAndSettle();

      await _answerRemedial(tester, _remedialOptions(0, [1], correct: true));

      expect(find.text('Hasil Remedial'), findsOneWidget);
      expect(find.text('100/100'), findsOneWidget);
      expect(find.text('Materi berhasil dikuasai'), findsOneWidget);
      expect(find.text('Materi berikutnya telah terbuka.'), findsOneWidget);
      expect(progress.statusFor(0), MaterialStatus.mastered);
      expect(progress.isUnlocked(1), isTrue);

      await tester.ensureVisible(
        find.byKey(const Key('remedial-result-continue')),
      );
      await tester.tap(find.byKey(const Key('remedial-result-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Materi'), findsOneWidget);
      expect(progress.statusFor(0), MaterialStatus.mastered);
      expect(progress.isUnlocked(1), isTrue);
      await _expectMaterialCard(
        tester,
        number: 1,
        access: 'Terbuka',
        icon: Icons.lock_open_rounded,
        status: 'Dikuasai',
      );
      await _expectMaterialCard(
        tester,
        number: 2,
        access: 'Terbuka',
        icon: Icons.lock_open_rounded,
        status: 'Belum Dimulai',
      );
      for (var number = 3; number <= 5; number++) {
        await _expectMaterialCard(
          tester,
          number: number,
          access: 'Terkunci',
          icon: Icons.lock_rounded,
        );
      }
      await tester.ensureVisible(
        find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
      );
      await tester.tap(
        find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Detail Materi'), findsOneWidget);
      expect(
        find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
        findsOneWidget,
      );
      progress.dispose();
    },
  );

  testWidgets('a passing score masters the material and unlocks the next', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final progress = MaterialProgressState();
    await _markAllSubtopicsRead(progress);
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialsListScreen(
          progressState: progress,
          isAuthenticated: true,
        ),
      ),
    );

    await tester.tap(find.text(_testMaterial.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai Evaluasi'));
    await tester.pumpAndSettle();
    await _answerEvaluation(
      tester,
      _evaluationOptions(masteredSubtopics: {0, 1, 2}),
    );

    expect(find.text('Dikuasai'), findsOneWidget);
    expect(find.textContaining('Dikuasai ·'), findsNWidgets(3));
    expect(find.text('Lanjut Materi Berikutnya'), findsOneWidget);
    await tester.ensureVisible(find.text('Lanjut Materi Berikutnya'));
    await tester.tap(find.text('Lanjut Materi Berikutnya'));
    await tester.pumpAndSettle();

    expect(progress.statusFor(0), MaterialStatus.mastered);
    expect(progress.isUnlocked(1), isTrue);
    await tester.ensureVisible(
      find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
    );
    await tester.tap(find.text('Materi 2 — Algoritma dan Penyajian Algoritma'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Materi'), findsOneWidget);
    expect(
      find.text('Materi 2 — Algoritma dan Penyajian Algoritma'),
      findsOneWidget,
    );
    progress.dispose();
  });
}

Future<void> _markAllSubtopicsRead(
  MaterialProgressState progress, {
  int materialIndex = 0,
}) async {
  final subtopicCount = learningMaterials[materialIndex].subtopics.length;
  for (var index = 0; index < subtopicCount; index++) {
    await progress.markSubtopicRead(materialIndex, index, subtopicCount);
  }
}

List<int> _evaluationOptions({required Set<int> masteredSubtopics}) =>
    evaluationQuestionBanks[0]
        .map(
          (question) => masteredSubtopics.contains(question.subtopicIndex)
              ? question.correctOption
              : (question.correctOption + 1) % question.options.length,
        )
        .toList();

List<int> _remedialOptions(
  int materialIndex,
  List<int> subtopicIndexes, {
  bool correct = false,
}) => buildRemedialQuestions(materialIndex, subtopicIndexes)
    .map(
      (question) => correct
          ? question.correctOption
          : (question.correctOption + 1) % question.options.length,
    )
    .toList();

Future<void> _answerEvaluation(
  WidgetTester tester,
  List<int> selectedOptions,
) async {
  for (final optionIndex in selectedOptions) {
    final option = find.byKey(Key('evaluation-option-$optionIndex'));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
  }
}

Future<void> _answerRemedial(
  WidgetTester tester,
  List<int> selectedOptions,
) async {
  for (final optionIndex in selectedOptions) {
    final option = find.byKey(Key('remedial-option-$optionIndex'));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
  }
}

Future<void> _expectMaterialCard(
  WidgetTester tester, {
  required int number,
  required String access,
  required IconData icon,
  String? status,
}) async {
  final card = find.byKey(Key('material-card-$number'));
  if (!tester.any(card)) {
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }
  expect(
    find.descendant(of: card, matching: find.text(access)),
    findsOneWidget,
  );
  expect(
    find.descendant(of: card, matching: find.byIcon(icon)),
    findsOneWidget,
  );
  if (status != null) {
    expect(
      find.descendant(of: card, matching: find.text(status)),
      findsOneWidget,
    );
  }
}
