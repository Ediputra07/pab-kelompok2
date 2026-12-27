import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    this.questionImage,
  });

  final VoidCallback onOpenMondex;
  final PokeApiService? apiService;
  final ValueChanged<bool>? onPlayingChanged;
  final ImageProvider Function(String url)? questionImage;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _historyKey = 'quiz_scores_v1';
  bool _numberMode = false;
  int _optionCount = 4;
  List<String> _history = [];
  bool _saveFailed = false;

  Future<void> _loadScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_historyKey) ?? [];
      if (mounted && _history.isEmpty) {
        setState(() => _history = saved.take(5).toList());
      }
    } on Exception {
      // Kuis tetap bisa dimainkan saat penyimpanan tidak tersedia.
    }
  }

  Future<void> _saveScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setStringList(_historyKey, _history);
      if (mounted && !saved) setState(() => _saveFailed = true);
    } on Exception {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  String get _mode => _numberMode ? 'Tebak Nomor' : 'Tebak Siluet';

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
  bool _imageReady = false;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    _loadScores();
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
        _imageReady = false;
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
      final options = [answer, ...distractors.take(_optionCount - 1)]
        ..shuffle(_random);
      return _QuizQuestion(answer: answer, options: options);
    }).toList();
  }

  void _selectAnswer(PokemonSummary option) {
    if (!_imageReady || _selectedOptionId != null) return;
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
        _imageReady = false;
      });
    } else {
      setState(() {
        _stage = _QuizStage.result;
        _saveFailed = false;
        final score =
            '$_correctCount/${_questions.length} · $_mode · $_optionCount pilihan';
        _history = [score, ..._history.take(4)];
      });
      _saveScores();
      widget.onPlayingChanged?.call(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.label(_mode))),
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
              if (MediaQuery.sizeOf(context).height >= 700) ...[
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
              ],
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
                _numberMode
                    ? context.tr(
                        'Lihat nama dan gambar Pokémon, lalu pilih nomor yang tepat.',
                        'Look at the Pokémon and choose its Pokédex number.',
                      )
                    : context.tr(
                        'Kenali Pokémon dari siluetnya dan pilih nama yang tepat.',
                        'Identify the Pokémon by its silhouette and choose its name.',
                      ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(context.label('Siluet')),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(context.label('Nomor')),
                  ),
                ],
                selected: {_numberMode},
                onSelectionChanged: (value) =>
                    setState(() => _numberMode = value.single),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr(
                  '10 soal · $_optionCount pilihan per soal',
                  '10 questions · $_optionCount choices each',
                ),
              ),
              Wrap(
                spacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final level in const {
                    2: 'Mudah',
                    4: 'Normal',
                    6: 'Sulit',
                  }.entries)
                    ChoiceChip(
                      label: Text(context.label(level.value)),
                      selected: _optionCount == level.key,
                      onSelected: (_) =>
                          setState(() => _optionCount = level.key),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _startQuiz,
                  child: Text(context.label('Mulai Kuis')),
                ),
              ),
              if (_history.isNotEmpty) ...[
                const SizedBox(height: 12),
                ExpansionTile(
                  title: Text(context.label('Riwayat skor')),
                  subtitle: Text(
                    context.label('Lima permainan terakhir di HP ini'),
                  ),
                  children: [
                    for (final score in _history)
                      ListTile(
                        title: Text(
                          context.inEnglish
                              ? score
                                    .replaceAll(
                                      'Tebak Siluet',
                                      'Guess the Silhouette',
                                    )
                                    .replaceAll(
                                      'Tebak Nomor',
                                      'Guess the Number',
                                    )
                                    .replaceAll('pilihan', 'choices')
                              : score,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _questionImage(_QuizQuestion question, bool answered) {
    final url = question.answer.imageUrl;
    final attempt = _attempt;
    return Image(
      key: ValueKey((_currentIndex, attempt)),
      image: widget.questionImage?.call(url) ?? CachedNetworkImageProvider(url),
      fit: BoxFit.contain,
      frameBuilder: (context, child, frame, _) {
        if (frame == null) return const CircularProgressIndicator();
        if (!_imageReady) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted &&
                _stage == _QuizStage.playing &&
                _questions[_currentIndex] == question &&
                attempt == _attempt) {
              setState(() => _imageReady = true);
            }
          });
        }
        if (answered || _numberMode) return child;
        return ColorFiltered(
          colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          child: child,
        );
      },
      errorBuilder: (context, error, stack) => TextButton.icon(
        onPressed: () => setState(() {
          _imageReady = false;
          _attempt++;
        }),
        icon: const Icon(Icons.refresh),
        label: Text(context.tr('Muat ulang gambar', 'Retry image')),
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
          if (_numberMode)
            Text(
              PokemonLabels.formatName(question.answer.name),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          Container(
            height: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusBanner),
              border: Border.all(color: AppTheme.outline),
            ),
            child: Center(child: _questionImage(question, isAnswered)),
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
                onTap: !_imageReady || isAnswered
                    ? null
                    : () => _selectAnswer(option),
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
                    _numberMode
                        ? PokemonLabels.number(option.id)
                        : PokemonLabels.formatName(option.name),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _imageReady ? text : AppTheme.textSecondary,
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
                if (_saveFailed)
                  Text(
                    context.tr(
                      'Riwayat gagal disimpan di HP.',
                      'Unable to save scores on this device.',
                    ),
                  ),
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
                TextButton(
                  onPressed: () => setState(() => _stage = _QuizStage.start),
                  child: Text(context.label('Pengaturan kuis')),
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
