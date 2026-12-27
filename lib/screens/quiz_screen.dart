import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../app_language.dart';

import '../models/pokemon_summary.dart';
import '../services/poke_api_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/pokemon_labels.dart';

enum _QuizStage { start, loading, error, playing, result }

class _QuizQuestion {
  const _QuizQuestion({required this.answer, required this.options});

  final PokemonSummary answer;
  final List<PokemonSummary> options;
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.onOpenMondex,
    this.apiService,
    this.onPlayingChanged,
  });

  final VoidCallback onOpenMondex;
  final PokeApiService? apiService;
  final ValueChanged<bool>? onPlayingChanged;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _totalQuestions = 10;

  late final PokeApiService _apiService;
  late final bool _ownsApiService;
  final Random _random = Random();

  _QuizStage _stage = _QuizStage.start;
  String? _errorMessage;
  List<PokemonSummary> _allSpecies = [];
  List<_QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int _correctCount = 0;
  int? _selectedOptionId;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? PokeApiService();
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  Future<void> _startQuiz() async {
    setState(() {
      _stage = _QuizStage.loading;
      _errorMessage = null;
    });

    try {
      if (_allSpecies.length < _totalQuestions) {
        _allSpecies = await _apiService.fetchAllSpecies();
      }
      if (!mounted) return;
      if (_allSpecies.length < _totalQuestions) {
        setState(() {
          _errorMessage = context.tr(
            "Data belum cukup untuk membuat $_totalQuestions soal.",
            'Not enough data for $_totalQuestions questions.',
          );
          _stage = _QuizStage.error;
        });
        return;
      }
      final questions = _generateQuestions(_allSpecies);
      setState(() {
        _questions = questions;
        _currentIndex = 0;
        _correctCount = 0;
        _selectedOptionId = null;
        _stage = _QuizStage.playing;
      });
      widget.onPlayingChanged?.call(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data Pokémon untuk kuis.';
        _stage = _QuizStage.error;
      });
    }
  }

  List<_QuizQuestion> _generateQuestions(List<PokemonSummary> species) {
    final pool = List<PokemonSummary>.from(species)..shuffle(_random);
    final selectedAnswers = pool.take(_totalQuestions).toList();

    return selectedAnswers.map((answer) {
      final distractors = species.where((item) => item.id != answer.id).toList()
        ..shuffle(_random);
      final options = [answer, ...distractors.take(3)]..shuffle(_random);
      return _QuizQuestion(answer: answer, options: options);
    }).toList();
  }

  void _selectAnswer(PokemonSummary option) {
    if (_selectedOptionId != null) return;
    final current = _questions[_currentIndex];
    setState(() {
      _selectedOptionId = option.id;
      if (option.id == current.answer.id) {
        _correctCount++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionId = null;
      });
    } else {
      setState(() {
        _stage = _QuizStage.result;
      });
      widget.onPlayingChanged?.call(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.label('Tebak Siluet'))),
      body: SafeArea(
        child: switch (_stage) {
          _QuizStage.start => _buildStartView(),
          _QuizStage.loading => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text(context.label('Menyiapkan 10 soal kuis...')),
              ],
            ),
          ),
          _QuizStage.error => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    context.label(_errorMessage ?? 'Terjadi kesalahan.'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _startQuiz,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.label('Coba lagi')),
                  ),
                ],
              ),
            ),
          ),
          _QuizStage.playing => _buildGameplayView(),
          _QuizStage.result => _buildResultView(),
        },
      ),
    );
  }

  Widget _buildStartView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: AppTheme.selectedSurface,
                  shape: BoxShape.circle,
                ),
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    AppTheme.primary,
                    BlendMode.srcIn,
                  ),
                  child: CachedNetworkImage(
                    imageUrl: ApiConstants.artworkUrl(25),
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Icon(
                      Icons.catching_pokemon,
                      size: 40,
                      color: AppTheme.primary,
                    ),
                    errorWidget: (context, url, error) => const Icon(
                      Icons.catching_pokemon,
                      size: 40,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.label('Siapa Pokémon Ini?'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.displayFont,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.label(
                  'Tebak 10 siluet Pokémon secara acak. Pilih satu nama yang benar dari 4 pilihan.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _startQuiz,
                  child: Text(context.label('Mulai Kuis')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameplayView() {
    final question = _questions[_currentIndex];
    final isAnswered = _selectedOptionId != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr(
                  'Soal ${_currentIndex + 1} / ${_questions.length}',
                  'Question ${_currentIndex + 1} / ${_questions.length}',
                ),
                style: const TextStyle(
                  fontFamily: AppTheme.monoFont,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.selectedSurface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.tr('Skor: $_correctCount', 'Score: $_correctCount'),
                  style: const TextStyle(
                    fontFamily: AppTheme.monoFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusBanner),
              border: Border.all(color: AppTheme.outline),
            ),
            child: Center(
              child: ColorFiltered(
                colorFilter: isAnswered
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.mode(Colors.black, BlendMode.srcIn),
                child: CachedNetworkImage(
                  imageUrl: question.answer.imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) =>
                      const CircularProgressIndicator(),
                  errorWidget: (context, url, error) => const Icon(
                    Icons.catching_pokemon,
                    size: 64,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...question.options.map((option) {
            final isCorrect = option.id == question.answer.id;
            final isSelected = option.id == _selectedOptionId;

            Color bg = AppQuizColors.defaultBg;
            Color border = AppQuizColors.defaultBorder;
            Color text = AppQuizColors.defaultText;

            if (isAnswered) {
              if (isCorrect) {
                bg = AppQuizColors.correctBg;
                border = AppQuizColors.correctBorder;
                text = AppQuizColors.correctText;
              } else if (isSelected) {
                bg = AppQuizColors.wrongBg;
                border = AppQuizColors.wrongBorder;
                text = AppQuizColors.wrongText;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: isAnswered ? null : () => _selectAnswer(option),
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                    border: Border.all(color: border, width: 1.5),
                  ),
                  child: Text(
                    PokemonLabels.formatName(option.name),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: text,
                    ),
                  ),
                ),
              ),
            );
          }),
          if (isAnswered) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _nextQuestion,
                child: Text(
                  _currentIndex + 1 < _questions.length
                      ? context.label('Soal Berikutnya')
                      : context.label('Lihat Hasil'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultView() {
    final wrongCount = _questions.length - _correctCount;
    final accuracy = _questions.isEmpty
        ? 0
        : ((_correctCount / _questions.length) * 100).round();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusBanner),
              border: Border.all(color: AppTheme.outline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.label('Kuis Selesai!'),
                  style: TextStyle(
                    fontFamily: AppTheme.displayFont,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '$accuracy%',
                  style: const TextStyle(
                    fontFamily: AppTheme.monoFont,
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
                Text(
                  context.label('Akurasi'),
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ResultStat(
                      label: context.label('Benar'),
                      value: '$_correctCount',
                      color: AppQuizColors.correctBorder,
                    ),
                    _ResultStat(
                      label: context.label('Salah'),
                      value: '$wrongCount',
                      color: AppQuizColors.wrongBorder,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _startQuiz,
                    child: Text(context.label('Main Lagi')),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: widget.onOpenMondex,
                    child: Text(context.label('Kembali ke Mondéx')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTheme.monoFont,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
