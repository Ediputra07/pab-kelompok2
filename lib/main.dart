import 'package:flutter/material.dart';

import 'screens/pokemon_list_screen.dart';
import 'services/poke_api_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.apiService});

  final PokeApiService? apiService;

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
