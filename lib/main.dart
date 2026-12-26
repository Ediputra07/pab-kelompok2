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
import 'services/poke_api_service.dart';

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
  static const Color _activeRed = Color(0xFFB91C1C);
  static const Color _activePill = Color(0xFFFDE8E8);
  static const Color _inactiveSlate = Color(0xFF475569);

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
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _activeRed,
      primary: _activeRed,
      primaryContainer: _activePill,
      onPrimaryContainer: _activeRed,
    );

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
        theme: ThemeData(
          colorScheme: colorScheme,
          useMaterial3: true,
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: _activePill,
            indicatorShape: const StadiumBorder(),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(
                color: selected ? _activeRed : _inactiveSlate,
                size: 24,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? _activeRed : _inactiveSlate,
              );
            }),
          ),
        ),
        home: MainNavigation(apiService: _apiService),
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

class _MainNavigationState extends State<MainNavigation> {
  static const Color _navBorderColor = Color(0xFFE2E8F0);
  static const int _mondexTabIndex = 1;

  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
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
          HomeScreen(onOpenMondex: () => _selectTab(_mondexTabIndex)),
          PokemonListScreen(
            apiService: widget.apiService,
            onPokemonTap: _openDetail,
          ),
          CollectionScreen(
            onOpenMondex: () => _selectTab(_mondexTabIndex),
            onPokemonTap: _openDetail,
          ),
          QuizScreen(onOpenMondex: () => _selectTab(_mondexTabIndex)),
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
