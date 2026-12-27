import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app_language.dart';
import '../../models/pokemon_detail.dart';
import '../../models/pokemon_summary.dart';
import '../../models/type_matchup.dart';
import '../../services/poke_api_service.dart';
import '../../utils/pokemon_labels.dart';
import '../../widgets/error_view.dart';
import 'detail_tabs.dart';

class BattleGuideScreen extends StatefulWidget {
  const BattleGuideScreen({
    super.key,
    required this.pokemon,
    required this.apiService,
  });

  final PokemonDetail pokemon;
  final PokeApiService apiService;

  @override
  State<BattleGuideScreen> createState() => _BattleGuideScreenState();
}

class _BattleGuideScreenState extends State<BattleGuideScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  String? _searchTerm;
  PokemonSummary? _opponent;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    setState(() => _searchTerm = null);
    final term = value.trim();
    if (term.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setState(() => _searchTerm = term);
    });
  }

  void _search() {
    _debounce?.cancel();
    final text = _query.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searchTerm = text;
    });
  }

  Future<(PokemonDetail, TypeMatchup)> _loadOpponent(int id) async {
    final detail = await widget.apiService.fetchDetail(id);
    final chart = await widget.apiService.fetchMatchup(detail.types);
    return (detail, chart);
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.pokemon;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Panduan Tipe', 'Type Guide'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              PokemonLabels.formatName(first.name),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              first.types
                  .map((type) => context.label(PokemonLabels.type(type)))
                  .join(' · '),
            ),
            const SizedBox(height: 12),
            _GuideData<TypeMatchup>(
              load: () => widget.apiService.fetchMatchup(first.types),
              message: context.tr(
                'Panduan tipe gagal dimuat.',
                'Could not load the type chart.',
              ),
              content: (chart) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Defense(chart: chart),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.compare_arrows_rounded),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('Bandingkan Pokémon', 'Compare Pokémon'),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_opponent == null) ...[
                      TextField(
                        controller: _query,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                        onChanged: _onQueryChanged,
                        decoration: InputDecoration(
                          labelText: context.tr(
                            'Nama atau nomor lawan',
                            'Opponent name or number',
                          ),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: context.tr('Cari lawan', 'Find opponent'),
                            onPressed: _search,
                            icon: const Icon(Icons.search),
                          ),
                        ),
                      ),
                      if (_searchTerm != null) _buildResults(_searchTerm!),
                    ] else ...[
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _opponent = null;
                          _searchTerm = null;
                          _query.clear();
                        }),
                        icon: const Icon(Icons.swap_horiz),
                        label: Text(
                          context.tr('Ganti lawan', 'Change opponent'),
                        ),
                      ),
                      _buildComparison(chart, _opponent!),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(String term) {
    return _GuideData<List<PokemonSummary>>(
      key: ValueKey(term),
      load: () => widget.apiService.search(term),
      message: context.tr('Pencarian gagal.', 'Search failed.'),
      content: (items) {
        final options = items
            .where((p) => p.id != widget.pokemon.id)
            .take(10)
            .toList();
        if (options.isEmpty) {
          return Text(
            context.tr(
              'Lawan tidak ditemukan. Coba nama atau nomor lain.',
              'No match. Try another name or number.',
            ),
          );
        }
        return Column(
          children: [
            for (final p in options)
              ListTile(
                title: Text(PokemonLabels.formatName(p.name)),
                leading: _Artwork(url: p.imageUrl, size: 46),
                subtitle: Text(PokemonLabels.number(p.id)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _opponent = p);
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildComparison(TypeMatchup chart, PokemonSummary opponent) {
    return _GuideData<(PokemonDetail, TypeMatchup)>(
      key: ValueKey(opponent.id),
      load: () => _loadOpponent(opponent.id),
      message: context.tr(
        'Perbandingan gagal dimuat.',
        'Could not load the comparison.',
      ),
      content: (data) {
        final (second, otherChart) = data;
        final first = widget.pokemon;
        final firstName = PokemonLabels.formatName(first.name);
        final secondName = PokemonLabels.formatName(second.name);
        final stats = {for (final stat in second.stats) stat.name: stat.value};
        return DetailSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _Artwork(url: first.imageUrl, size: 104)),
                  const Icon(Icons.compare_arrows_rounded, size: 32),
                  Expanded(child: _Artwork(url: second.imageUrl, size: 104)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final name in [firstName, secondName])
                    Expanded(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              for (final type in first.types)
                Text(
                  '$firstName → $secondName · ${context.label(PokemonLabels.type(type))} ${_factor(otherChart.against(type))}',
                ),
              for (final type in second.types)
                Text(
                  '$secondName → $firstName · ${context.label(PokemonLabels.type(type))} ${_factor(chart.against(type))}',
                ),
              const SizedBox(height: 8),
              Text(
                context.tr(
                  'Pengali berdasarkan tipe serangan dan tipe target. Kemampuan serta item bisa mengubah hasil.',
                  'Multipliers depend on the attack and target types. Abilities and items can change the result.',
                ),
              ),
              const Divider(height: 28),
              Table(
                columnWidths: const {1: FlexColumnWidth(1.6)},
                children: [
                  _row(firstName, context.tr('Statistik', 'Stats'), secondName),
                  for (final stat in first.stats)
                    _row(
                      '${stat.value}',
                      context.label(PokemonLabels.stat(stat.name)),
                      stats[stat.name]?.toString() ?? '—',
                    ),
                  _row('${first.totalStats}', 'Total', '${second.totalStats}'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  TableRow _row(String left, String label, String right) => TableRow(
    children: [
      for (final value in [left, label, right])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(value, textAlign: TextAlign.center),
        ),
    ],
  );
}

String _factor(double value) =>
    '${value.toString().replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',')}×';

class _Artwork extends StatelessWidget {
  const _Artwork({required this.url, required this.size});
  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.catching_pokemon, size: 36);
    return SizedBox.square(
      dimension: size,
      child: url.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

class _Defense extends StatelessWidget {
  const _Defense({required this.chart});
  final TypeMatchup chart;

  @override
  Widget build(BuildContext context) {
    final groups = <double, List<String>>{};
    for (final type in PokemonLabels.types.keys) {
      final factor = chart.against(type);
      if (factor == 1) continue;
      groups
          .putIfAbsent(factor, () => [])
          .add(context.label(PokemonLabels.type(type)));
    }
    return DetailSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Saat menerima serangan', 'When defending'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (groups.isEmpty)
            Text(
              context.tr(
                'Semua tipe memberi efek normal (1×).',
                'All types deal normal damage (1×).',
              ),
            ),
          for (final factor in [4.0, 2.0, 0.5, 0.25, 0.0])
            if (groups.containsKey(factor))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${factor == 0
                      ? context.tr('Kebal', 'Immune')
                      : factor > 1
                      ? context.tr('Lemah', 'Weak')
                      : context.tr('Tahan', 'Resistant')} ${_factor(factor)} · ${groups[factor]!.join(", ")}',
                ),
              ),
        ],
      ),
    );
  }
}

class _GuideData<T> extends StatefulWidget {
  const _GuideData({
    super.key,
    required this.load,
    required this.message,
    required this.content,
  });
  final Future<T> Function() load;
  final String message;
  final Widget Function(T value) content;
  @override
  State<_GuideData<T>> createState() => _GuideDataState<T>();
}

class _GuideDataState<T> extends State<_GuideData<T>> {
  late Future<T> _request = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _request,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: widget.message,
            onRetry: () => setState(() {
              _request = widget.load();
            }),
          );
        }
        return widget.content(snapshot.requireData);
      },
    );
  }
}
