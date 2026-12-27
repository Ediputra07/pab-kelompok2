import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/pokemon_summary.dart';
import 'providers/collection_provider.dart';
import 'providers/team_provider.dart';
import 'screens/collection_screen.dart';
import 'screens/detail/pokemon_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pokemon_list_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/splash_screen.dart';
import 'services/bgm_service.dart';
import 'services/poke_api_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.apiService,
    this.teamProvider,
    this.collectionProvider,
  });

  final PokeApiService? apiService;
  final TeamProvider? teamProvider;
  final CollectionProvider? collectionProvider;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final PokeApiService _apiService;
  late final bool _ownsApiService;
  late final TeamProvider _teamProvider;
  late final bool _ownsTeamProvider;
  late final CollectionProvider _collectionProvider;
  late final bool _ownsCollectionProvider;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? PokeApiService();
    _ownsTeamProvider = widget.teamProvider == null;
    _teamProvider = widget.teamProvider ?? (TeamProvider()..loadTeam());
    _ownsCollectionProvider = widget.collectionProvider == null;
    _collectionProvider =
        widget.collectionProvider ?? (CollectionProvider()..loadCollection());
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    if (_ownsTeamProvider) {
      _teamProvider.dispose();
    }
    if (_ownsCollectionProvider) {
      _collectionProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TeamProvider>.value(value: _teamProvider),
        ChangeNotifierProvider<CollectionProvider>.value(
          value: _collectionProvider,
        ),
      ],
      child: MaterialApp(
        title: 'MonDex',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: SplashScreen(apiService: _apiService),
      ),
    );
  }
}

/// Kerangka navigasi utama dengan 4 tab (Beranda, Mondéx, Koleksi, Kuis)
/// dan navigasi dorong ke layar detail.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, this.apiService, this.initialIndex = 0});

  final PokeApiService? apiService;
  final int initialIndex;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with WidgetsBindingObserver {
  static const Color _navBorderColor = Color(0xFFE2E8F0);
  static const int _mondexTabIndex = 1;

  final BgmService _bgmService = BgmService();
  late int _currentIndex;
  bool _isQuizPlaying = false;
  int _quizResetToken = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialIndex;
    _syncBgm();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bgmService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _bgmService.pause();
    } else if (state == AppLifecycleState.resumed) {
      _bgmService.resume();
    }
  }

  void _syncBgm() {
    if (_isQuizPlaying) {
      _bgmService.playQuiz();
    } else {
      _bgmService.playMondex();
    }
  }

  Future<void> _selectTab(int index) async {
    if (_currentIndex == index) return;
    if (_currentIndex == 3 && index != 3 && _isQuizPlaying) {
      final shouldLeave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Tinggalkan Kuis?'),
          content: const Text(
            'Progres kuis saat ini akan hilang. Yakin mau meninggalkan kuis?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, Tinggalkan'),
            ),
          ],
        ),
      );
      if (shouldLeave != true || !mounted) return;
      _isQuizPlaying = false;
      _quizResetToken++;
    }
    setState(() {
      _currentIndex = index;
    });
    _syncBgm();
  }

  void _openDetail(PokemonSummary pokemon) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PokemonDetailScreen(
          pokemon: pokemon,
          apiService: widget.apiService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            apiService: widget.apiService,
            onOpenCollection: () => _selectTab(2),
            onOpenMondex: () => _selectTab(_mondexTabIndex),
          ),
          PokemonListScreen(
            apiService: widget.apiService,
            onPokemonTap: _openDetail,
          ),
          CollectionScreen(
            apiService: widget.apiService,
            isActive: _currentIndex == 2,
            onOpenMondex: () => _selectTab(_mondexTabIndex),
            onPokemonTap: _openDetail,
          ),
          QuizScreen(
            key: ValueKey(_quizResetToken),
            apiService: widget.apiService,
            onOpenMondex: () => _selectTab(_mondexTabIndex),
            onPlayingChanged: (playing) {
              _isQuizPlaying = playing;
              _syncBgm();
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: _navBorderColor)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.catching_pokemon_outlined),
              selectedIcon: Icon(Icons.catching_pokemon),
              label: 'Mondéx',
            ),
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark),
              label: 'Koleksi',
            ),
            NavigationDestination(
              icon: Icon(Icons.quiz_outlined),
              selectedIcon: Icon(Icons.quiz),
              label: 'Kuis',
            ),
          ],
        ),
      ),
    );
  }
}
