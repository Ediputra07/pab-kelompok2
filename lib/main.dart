import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/pokemon_summary.dart';
import 'providers/team_provider.dart';
import 'screens/collection_screen.dart';
import 'screens/detail/pokemon_detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pokemon_list_screen.dart';
import 'screens/quiz_screen.dart';
import 'services/poke_api_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.apiService, this.teamProvider});

  final PokeApiService? apiService;
  final TeamProvider? teamProvider;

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

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? PokeApiService();
    _ownsTeamProvider = widget.teamProvider == null;
    _teamProvider = widget.teamProvider ?? (TeamProvider()..loadTeam());
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    if (_ownsTeamProvider) {
      _teamProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MonDex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: PokemonListScreen(apiService: apiService),
    );
  }
}
