import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/pages/levels_screen.dart';
import 'features/home/presentation/pages/level_detail_screen.dart';
import 'features/vocabulary/presentation/pages/vocabulary_screen.dart';
import 'features/quiz/presentation/pages/quiz_screen.dart';
import 'features/progress/presentation/pages/progress_screen.dart';
import 'features/progress/presentation/bloc/progress_cubit.dart';
import 'features/vocabulary/presentation/bloc/vocabulary_cubit.dart';
import 'features/quiz/presentation/bloc/quiz_cubit.dart';
import 'features/quiz/domain/entities/quiz_entities.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await initDependencies();
  sl<ProgressCubit>().loadProgress();

  runApp(const VocabMasterApp());
}

class VocabMasterApp extends StatelessWidget {
  const VocabMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProgressCubit>(
          create: (_) => sl<ProgressCubit>(),
        ),
      ],
      child: MaterialApp(
        title: 'VocabMaster',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  static Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _fade(const _MainShell());

      case '/level-detail':
        final levelId = settings.arguments as int;
        return _slide(
          BlocProvider<QuizCubit>(
            create: (_) => sl<QuizCubit>(),
            child: LevelDetailScreen(levelId: levelId),
          ),
        );

      case '/vocabulary':
        final levelId = settings.arguments as int;
        return _slide(
          BlocProvider<VocabularyCubit>(
            create: (_) => sl<VocabularyCubit>(),
            child: VocabularyScreen(levelId: levelId),
          ),
        );

      case '/quiz':
        final args = settings.arguments;
        QuizRouteArgs quizArgs;
        if (args is QuizRouteArgs) {
          quizArgs = args;
        } else {
          final dynamic a = args;
          quizArgs = QuizRouteArgs(
            levelId: a.levelId as int,
            quizIndex: a.quizIndex as int,
            type: a.type as QuizType,
            fromVocab: (a as dynamic).fromVocab == true,
          );
        }
        return _slide(
          BlocProvider<QuizCubit>(
            create: (_) => sl<QuizCubit>(),
            child: QuizScreen(args: quizArgs),
          ),
        );

      case '/progress':
        return _slide(const ProgressScreen());

      default:
        return _fade(const _MainShell());
    }
  }

  static PageRoute _fade(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 250),
      );

  static PageRoute _slide(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 320),
      );
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _selectedIndex = 0;

  static const _pages = [
    LevelsScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.selectedIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        border: Border(
          top: BorderSide(color: Color(0xFF334155), width: 1),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onTap,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: const Color(0xFF4F46E5),
        unselectedItemColor: const Color(0xFF64748B),
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book_rounded),
            label: 'Levels',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
