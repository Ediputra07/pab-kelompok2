import 'package:flutter/material.dart';

import '../app_language.dart';
import '../models/pokemon_filter.dart';
import '../utils/pokemon_labels.dart';

/// Nilai filter lanjutan yang dipilih pengguna melalui [PokemonFilterSheet].
class PokemonFilterResult {
  const PokemonFilterResult({
    this.types = const [],
    required this.generation,
    required this.sortOption,
  });

  final List<String> types;
  final PokemonGeneration? generation;
  final PokemonSortOption sortOption;
}

/// Membuka Bottom Sheet Filter Pokémon (Generasi & Pengurutan) sesuai desain Figma.
Future<PokemonFilterResult?> showPokemonFilterSheet(
  BuildContext context, {
  List<String> initialTypes = const [],
  required PokemonGeneration? initialGeneration,
  required PokemonSortOption initialSortOption,
}) {
  return showModalBottomSheet<PokemonFilterResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => PokemonFilterSheet(
      initialTypes: initialTypes,
      initialGeneration: initialGeneration,
      initialSortOption: initialSortOption,
    ),
  );
}

/// Bottom sheet untuk memilih filter generasi (Gen I–IX) dan urutan daftar Pokémon.
class PokemonFilterSheet extends StatefulWidget {
  const PokemonFilterSheet({
    super.key,
    this.initialTypes = const [],
    required this.initialGeneration,
    required this.initialSortOption,
  });

  final List<String> initialTypes;
  final PokemonGeneration? initialGeneration;
  final PokemonSortOption initialSortOption;

  @override
  State<PokemonFilterSheet> createState() => _PokemonFilterSheetState();
}

class _PokemonFilterSheetState extends State<PokemonFilterSheet> {
  static const Color _navyPrimary = Color(0xFF172554);
  static const Color _textSlate = Color(0xFF1E293B);
  static const Color _borderSlate = Color(0xFFE2E8F0);
  static const Color _closeBg = Color(0xFFF1F5F9);
  static const Color _selectedRadioBg = Color(0xFFEFF0FF);
  static const Color _selectedRadioBorder = Color(0xFFDCE1FF);
  static const Color _applyRed = Color(0xFFB91A24);

  late final _types = List<String>.of(widget.initialTypes);
  late PokemonGeneration? _selectedGeneration;
  late PokemonSortOption _selectedSortOption;

  @override
  void initState() {
    super.initState();
    _selectedGeneration = widget.initialGeneration;
    _selectedSortOption = widget.initialSortOption;
  }

  void _handleReset() {
    setState(() {
      _types.clear();
      _selectedGeneration = null;
      _selectedSortOption = PokemonSortOption.numberAsc;
    });
  }

  void _handleApply() {
    Navigator.of(context).pop(
      PokemonFilterResult(
        types: List.unmodifiable(_types),
        generation: _selectedGeneration,
        sortOption: _selectedSortOption,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Generasi'),
                    const SizedBox(height: 12),
                    _buildGenerationGrid(),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Urutkan Berdasarkan'),
                    const SizedBox(height: 12),
                    _buildSortOptions(),
                    const SizedBox(height: 16),
                    Material(
                      color: Colors.transparent,
                      child: ExpansionTile(
                        title: Text(
                          context.tr('Kombinasi tipe', 'Type combination'),
                        ),
                        subtitle: Text(
                          _types.isEmpty
                              ? context.tr(
                                  'Pilih hingga dua tipe',
                                  'Select up to two types',
                                )
                              : _types
                                    .map(
                                      (type) => context.label(
                                        PokemonLabels.type(type),
                                      ),
                                    )
                                    .join(' + '),
                        ),
                        tilePadding: EdgeInsets.zero,
                        children: [
                          Text(
                            context.tr(
                              'Dengan dua tipe, Pokémon harus memiliki keduanya.',
                              'Choose two types to show Pokémon that have both.',
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final type in PokemonLabels.types.keys)
                                FilterChip(
                                  label: Text(
                                    context.label(PokemonLabels.type(type)),
                                  ),
                                  selected: _types.contains(type),
                                  onSelected:
                                      _types.length == 2 &&
                                          !_types.contains(type)
                                      ? null
                                      : (selected) => setState(() {
                                          if (selected) {
                                            _types.add(type);
                                          } else {
                                            _types.remove(type);
                                          }
                                        }),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 6,
            decoration: BoxDecoration(
              color: _borderSlate,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filter Pokémon',
                style: TextStyle(
                  fontSize: 20,
                  height: 1.3,
                  letterSpacing: -0.2,
                  fontWeight: FontWeight.w700,
                  color: _textSlate,
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: _closeBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 16, color: _textSlate),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: _textSlate,
      ),
    );
  }

  Widget _buildGenerationGrid() {
    final options = <PokemonGeneration?>[...PokemonGeneration.values, null];

    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 3;
        const spacing = 8.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: options.map((generation) {
            final isSelected = _selectedGeneration == generation;
            final label = generation?.label ?? context.label('Semua Gen');

            return SizedBox(
              width: itemWidth,
              child: Material(
                color: isSelected ? _navyPrimary : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: BorderSide(
                    color: isSelected ? _navyPrimary : _borderSlate,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () {
                    setState(() {
                      _selectedGeneration = generation;
                    });
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        letterSpacing: 0.2,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : _textSlate,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildSortOptions() {
    return RadioGroup<PokemonSortOption>(
      groupValue: _selectedSortOption,
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          _selectedSortOption = value;
        });
      },
      child: Column(
        children: [
          for (var i = 0; i < PokemonSortOption.values.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _buildSortOptionTile(PokemonSortOption.values[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildSortOptionTile(PokemonSortOption option) {
    final isSelected = _selectedSortOption == option;

    return Material(
      color: isSelected ? _selectedRadioBg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? _selectedRadioBorder : _borderSlate,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          setState(() {
            _selectedSortOption = option;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.label(option.label),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.3,
                    letterSpacing: 0.1,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? _navyPrimary : _textSlate,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 24,
                height: 24,
                child: Radio<PokemonSortOption>(
                  value: option,
                  activeColor: _navyPrimary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _borderSlate)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _handleReset,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                backgroundColor: Colors.white,
                foregroundColor: _navyPrimary,
                side: const BorderSide(color: _borderSlate),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Reset',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: _handleApply,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                backgroundColor: _applyRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                context.label('Terapkan Filter'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
