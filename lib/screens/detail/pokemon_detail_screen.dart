import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/evolution_stage.dart';
import '../../models/pokemon_detail.dart';
import '../../models/pokemon_species.dart';
import '../../models/pokemon_summary.dart';
import '../../providers/team_provider.dart';
import '../../services/poke_api_service.dart';
import '../../utils/pokemon_labels.dart';
import 'detail_tabs.dart';

enum _ToastTone { added, removed, warning }

/// Layar detail Pokémon lengkap: header tipe, suara (cry), tab Info/Stats/Evolusi,
/// dan tombol tambah/hapus koleksi Tim Saya.
class PokemonDetailScreen extends StatefulWidget {
  const PokemonDetailScreen({
    super.key,
    required this.pokemon,
    this.apiService,
    this.onPlayCry,
  });

  final PokemonSummary pokemon;
  final PokeApiService? apiService;

  /// Opsional untuk menyuntikkan pemutar suara saat widget test.
  final Future<void> Function(String url)? onPlayCry;

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  static const Color _activeRed = Color(0xFFB91C1C);

  late final PokeApiService _apiService;
  late final bool _ownsApiService;
  AudioPlayer? _audioPlayer;
  StreamSubscription<void>? _audioCompleteSubscription;

  OverlayEntry? _toastEntry;
  Timer? _toastTimer;

  PokemonDetail? _detail;
  PokemonSpecies? _species;
  List<EvolutionStage> _evolutionStages = const [];

  bool _isLoading = true;
  String? _errorMessage;
  bool _isPlayingCry = false;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? PokeApiService();
    _loadData();
  }

  @override
  void dispose() {
    _removeToast();
    _audioCompleteSubscription?.cancel();
    _audioPlayer?.dispose();
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  void _removeToast() {
    _toastTimer?.cancel();
    _toastTimer = null;
    _toastEntry?.remove();
    _toastEntry = null;
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _apiService.fetchDetail(widget.pokemon.id),
        _apiService.fetchSpecies(widget.pokemon.id),
      ]);
      final detail = results[0] as PokemonDetail;
      final species = results[1] as PokemonSpecies;

      var evolutionStages = const <EvolutionStage>[];
      final evolutionUrl = species.evolutionChainUrl;
      if (evolutionUrl != null && evolutionUrl.isNotEmpty) {
        try {
          evolutionStages = await _apiService.fetchEvolution(evolutionUrl);
        } on PokeApiException {
          // Rantai evolusi gagal tidak memblokir data utama detail & stats.
          evolutionStages = const [];
        }
      }

      if (!mounted) return;
      setState(() {
        _detail = detail;
        _species = species;
        _evolutionStages = evolutionStages;
        _isLoading = false;
      });
    } on PokeApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat detail Pokémon. Coba lagi.';
      });
    }
  }

  Future<void> _playCry(String cryUrl) async {
    if (_isPlayingCry) return;

    setState(() {
      _isPlayingCry = true;
    });

    try {
      final customPlayer = widget.onPlayCry;
      if (customPlayer != null) {
        await customPlayer(cryUrl);
        if (mounted) {
          setState(() {
            _isPlayingCry = false;
          });
        }
        return;
      }

      _audioPlayer ??= AudioPlayer();
      _audioCompleteSubscription ??= _audioPlayer!.onPlayerComplete.listen((_) {
        if (!mounted) return;
        setState(() {
          _isPlayingCry = false;
        });
      });

      await _audioPlayer!.stop();
      await _audioPlayer!.play(UrlSource(cryUrl));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPlayingCry = false;
      });
      _showFloatingToast(
        title: 'Suara gagal diputar',
        subtitle: 'Periksa koneksi internet lalu coba lagi.',
        tone: _ToastTone.warning,
      );
    }
  }

  Future<void> _toggleTeam(TeamProvider teamProvider) async {
    final name = PokemonLabels.formatName(widget.pokemon.name);
    final number = PokemonLabels.number(widget.pokemon.id);
    final inTeam = teamProvider.isInTeam(widget.pokemon.id);

    if (inTeam) {
      await teamProvider.removePokemon(widget.pokemon.id);
      if (!mounted) return;
      _showFloatingToast(
        title: 'Dihapus dari Koleksi',
        subtitle:
            '$name ($number) · ${teamProvider.count}/${TeamProvider.maxTeamSize} slot',
        tone: _ToastTone.removed,
      );
      return;
    }

    if (teamProvider.isFull) {
      _showFloatingToast(
        title: 'Koleksi Sudah Penuh',
        subtitle:
            'Maksimal ${TeamProvider.maxTeamSize} Pokémon. Hapus salah satu dulu.',
        tone: _ToastTone.warning,
      );
      return;
    }

    final added = await teamProvider.addPokemon(widget.pokemon);
    if (!mounted) return;
    if (added) {
      _showFloatingToast(
        title: 'Ditambahkan ke Koleksi',
        subtitle:
            '$name ($number) · ${teamProvider.count}/${TeamProvider.maxTeamSize} slot',
        tone: _ToastTone.added,
      );
    }
  }

  void _showFloatingToast({
    required String title,
    required String subtitle,
    required _ToastTone tone,
  }) {
    _removeToast();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (overlayContext) => _FloatingTopToast(
        title: title,
        subtitle: subtitle,
        tone: tone,
        onDismiss: _removeToast,
      ),
    );
    _toastEntry = entry;
    overlay.insert(entry);
    _toastTimer = Timer(const Duration(seconds: 3), _removeToast);
  }

  void _openEvolutionDetail(PokemonSummary target) {
    _removeToast();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PokemonDetailScreen(
          pokemon: target,
          apiService: _apiService,
          onPlayCry: widget.onPlayCry,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teamProvider = context.watch<TeamProvider>();
    final inTeam = teamProvider.isInTeam(widget.pokemon.id);
    final palette = paletteForType(
      _detail?.types.isNotEmpty == true ? _detail!.types.first : null,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _buildBody(context, palette, inTeam, teamProvider),
      bottomNavigationBar: _isLoading || _detail == null
          ? null
          : _BottomCollectionBar(
              inTeam: inTeam,
              isFull: teamProvider.isFull,
              onPressed: () => _toggleTeam(teamProvider),
            ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    PokemonTypePalette palette,
    bool inTeam,
    TeamProvider teamProvider,
  ) {
    if (_isLoading) {
      return Column(
        children: [
          _buildHeader(context, palette, inTeam, teamProvider),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Memuat detail Pokémon...'),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final detail = _detail;
    if (_errorMessage != null || detail == null) {
      return Column(
        children: [
          _buildHeader(context, palette, inTeam, teamProvider),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 48,
                      color: Color(0xFF475569),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage ?? 'Data detail Pokémon tidak tersedia.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: const Color(0xFF334155)),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _loadData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _activeRed,
                        minimumSize: const Size(160, 44),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context, palette, inTeam, teamProvider),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PokemonAboutTab(detail: detail, species: _species),
                const SizedBox(height: 14),
                PokemonStatsTab(detail: detail),
                const SizedBox(height: 14),
                PokemonEvolutionTab(
                  currentPokemonId: detail.id,
                  stages: _evolutionStages,
                  onSelectPokemon: _openEvolutionDetail,
                ),
                const SizedBox(height: 14),
                Text(
                  'Data dari PokeAPI',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: const Color(0xFF475569)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    PokemonTypePalette palette,
    bool inTeam,
    TeamProvider teamProvider,
  ) {
    final theme = Theme.of(context);
    final detail = _detail;
    final displayName = PokemonLabels.formatName(
      detail?.name ?? widget.pokemon.name,
    );
    final dexNumber = PokemonLabels.number(widget.pokemon.id);
    final imageUrl = detail?.imageUrl ?? widget.pokemon.imageUrl;
    final cryUrl = detail?.cryUrl;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      decoration: BoxDecoration(
        color: palette.bannerBackground,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CircleHeaderButton(
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
                  onPressed: () {
                    _removeToast();
                    Navigator.maybePop(context);
                  },
                ),
                Text(
                  dexNumber,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF334155),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _CircleHeaderButton(
                  tooltip: inTeam
                      ? 'Hapus dari koleksi'
                      : 'Tambahkan ke koleksi',
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      inTeam ? Icons.favorite : Icons.favorite_border,
                      key: ValueKey<bool>(inTeam),
                      color: inTeam ? _activeRed : const Color(0xFF475569),
                    ),
                  ),
                  onPressed: () => _toggleTeam(teamProvider),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: 136,
              height: 136,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Icon(
                  Icons.catching_pokemon,
                  size: 44,
                  color: Color(0xFF94A3B8),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.catching_pokemon,
                  size: 44,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              displayName,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final typeSlug in detail.types)
                    _TypeBadge(
                      label: PokemonLabels.type(typeSlug),
                      palette: paletteForType(typeSlug),
                    ),
                  if (cryUrl != null)
                    _CryButton(
                      isPlaying: _isPlayingCry,
                      onPressed: () => _playCry(cryUrl),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloatingTopToast extends StatefulWidget {
  const _FloatingTopToast({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.onDismiss,
  });

  final String title;
  final String subtitle;
  final _ToastTone tone;
  final VoidCallback onDismiss;

  @override
  State<_FloatingTopToast> createState() => _FloatingTopToastState();
}

class _FloatingTopToastState extends State<_FloatingTopToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (badgeBg, badgeIcon, iconColor) = switch (widget.tone) {
      _ToastTone.added => (
        const Color(0xFFFEE2E2),
        Icons.favorite,
        const Color(0xFFB91C1C),
      ),
      _ToastTone.removed => (
        const Color(0xFFF1F5F9),
        Icons.favorite_border,
        const Color(0xFF475569),
      ),
      _ToastTone.warning => (
        const Color(0xFFFEF3C7),
        Icons.info_outline_rounded,
        const Color(0xFFB45309),
      ),
    };

    return Positioned(
      top: 0,
      left: 16,
      right: 16,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Material(
                color: Colors.transparent,
                child: Dismissible(
                  key: ValueKey<String>('${widget.title}-${widget.subtitle}'),
                  direction: DismissDirection.up,
                  onDismissed: (_) => widget.onDismiss(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A)
                              .withValues(alpha: 0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: badgeBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(badgeIcon, size: 20, color: iconColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.title,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: const Color(0xFF0F172A),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tutup notifikasi',
                          onPressed: widget.onDismiss,
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: Color(0xFF475569),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleHeaderButton extends StatelessWidget {
  const _CircleHeaderButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: icon,
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label, required this.palette});

  final String label;
  final PokemonTypePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: palette.chipBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: palette.chipForeground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CryButton extends StatelessWidget {
  const _CryButton({required this.isPlaying, required this.onPressed});

  final bool isPlaying;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(side: BorderSide(color: Color(0xFFCBD5E1))),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 34,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPlaying ? Icons.graphic_eq : Icons.volume_up_rounded,
                  size: 17,
                  color: const Color(0xFF0F172A),
                ),
                const SizedBox(width: 6),
                Text(
                  isPlaying ? 'Memutar...' : 'Putar Suara',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w600,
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

class _BottomCollectionBar extends StatelessWidget {
  const _BottomCollectionBar({
    required this.inTeam,
    required this.isFull,
    required this.onPressed,
  });

  final bool inTeam;
  final bool isFull;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const activeRed = Color(0xFFB91C1C);

    final label = inTeam
        ? 'Hapus dari Koleksi'
        : isFull
        ? 'Koleksi Penuh (Maks ${TeamProvider.maxTeamSize})'
        : 'Tambahkan ke Koleksi';

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: inTeam
            ? OutlinedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.favorite, color: activeRed),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: activeRed,
                  side: const BorderSide(color: activeRed),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              )
            : FilledButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.catching_pokemon),
                label: Text(label),
                style: FilledButton.styleFrom(
                  backgroundColor: isFull ? const Color(0xFF64748B) : activeRed,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
      ),
    );
  }
}
