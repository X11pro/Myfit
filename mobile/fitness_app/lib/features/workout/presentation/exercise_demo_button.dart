import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../application/exercise_demo_provider.dart';

class ExerciseDemoButton extends StatelessWidget {
  const ExerciseDemoButton({
    super.key,
    required this.exerciseName,
    required this.en,
  });

  final String exerciseName;
  final bool en;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _ExerciseDemoDialog(name: exerciseName, en: en),
        ),
        icon: const Icon(Icons.play_circle_outline, size: 18),
        label: Text(en ? 'View exercise' : 'Ver ejercicio'),
      );
}

class _ExerciseDemoDialog extends ConsumerStatefulWidget {
  const _ExerciseDemoDialog({required this.name, required this.en});

  final String name;
  final bool en;

  @override
  ConsumerState<_ExerciseDemoDialog> createState() =>
      _ExerciseDemoDialogState();
}

class _ExerciseDemoDialogState extends ConsumerState<_ExerciseDemoDialog> {
  String? _selectedExercise;
  ExerciseDemoMatch? _searchSelection;
  String? _searchQuery;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    final selection = _searchSelection;
    final name = selection?.name ?? _selectedExercise ?? widget.name;
    final isPreview = selection != null || _selectedExercise != null;
    final demo = selection == null
        ? ref.watch(exerciseDemoProvider(name))
        : ref.watch(exerciseDemoPreviewProvider(selection.id));
    return AlertDialog(
      title: Text(name),
      scrollable: true,
      content: SizedBox(
        width: 320,
        child: demo.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(
            error is ExerciseDemoSignInRequired
                ? (en
                    ? 'Open an online session from Account to view exercise demonstrations. Guest access works without email.'
                    : 'Abrí una sesión en línea desde Cuenta para ver demostraciones. Podés entrar como invitado sin correo.')
                : (en
                    ? 'The demonstration is temporarily unavailable.'
                    : 'La demostración no está disponible en este momento.'),
          ),
          data: (result) {
            final media = result.media;
            if (media != null) {
              return _ExerciseDemoPlayer(
                key: ValueKey(name),
                media: media,
                en: en,
              );
            }
            final related = result.relatedOptions.isNotEmpty;
            final options = related ? result.relatedOptions : result.options;
            if (options.isEmpty && isPreview) {
              return Text(en
                  ? 'No demonstration for this exercise yet.'
                  : 'Este ejercicio todavía no tiene demostración.');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(options.isEmpty
                    ? (en
                        ? 'No demonstration for this exercise yet.'
                        : 'Este ejercicio todavía no tiene demostración.')
                    : related
                        ? (en
                            ? 'No exact demonstration. You can preview this related movement:'
                            : 'No hay una demostración exacta. Podés ver este movimiento relacionado:')
                        : (en
                            ? 'Choose the movement you want to see.'
                            : 'Elegí el movimiento que querés ver.')),
                const SizedBox(height: 8),
                for (final option in options)
                  TextButton.icon(
                    onPressed: () => setState(() => _selectedExercise = option),
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(option),
                  ),
                const SizedBox(height: 12),
                ..._buildSearch(),
              ],
            );
          },
        ),
      ),
      actions: [
        if (isPreview)
          TextButton(
            onPressed: () => setState(() {
              _selectedExercise = null;
              _searchSelection = null;
            }),
            child: Text(en ? 'Back' : 'Volver'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(en ? 'Close' : 'Cerrar'),
        ),
      ],
    );
  }

  List<Widget> _buildSearch() {
    final en = widget.en;
    void search() {
      final query = _searchController.text.trim();
      if (query.isEmpty) return;
      FocusScope.of(context).unfocus();
      setState(() => _searchQuery = query);
    }

    final query = _searchQuery;
    return [
      TextField(
        controller: _searchController,
        maxLength: 80,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: en ? 'Search demonstrations' : 'Buscar demostraciones',
          hintText: en ? 'e.g. bench press' : 'Ej. bench press (en inglés)',
          counterText: '',
          suffixIcon: IconButton(
            onPressed: search,
            tooltip: en ? 'Search' : 'Buscar',
            icon: const Icon(Icons.search),
          ),
        ),
        onSubmitted: (_) => search(),
      ),
      if (query != null)
        ref.watch(exerciseDemoSearchProvider(query)).when(
              loading: () => const LinearProgressIndicator(),
              error: (_, __) => Text(en
                  ? 'Search is temporarily unavailable.'
                  : 'La búsqueda no está disponible en este momento.'),
              data: (matches) => matches.isEmpty
                  ? Text(en
                      ? 'No results. Try a shorter exercise name.'
                      : 'Sin resultados. Probá con un nombre más corto en inglés.')
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final match in matches)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.play_circle_outline),
                            title: Text(match.name),
                            subtitle: match.equipment.isEmpty
                                ? null
                                : Text(match.equipment),
                            onTap: () =>
                                setState(() => _searchSelection = match),
                          ),
                      ],
                    ),
            ),
    ];
  }
}

class _ExerciseDemoPlayer extends StatefulWidget {
  const _ExerciseDemoPlayer({super.key, required this.media, required this.en});

  final ExerciseDemo media;
  final bool en;

  @override
  State<_ExerciseDemoPlayer> createState() => _ExerciseDemoPlayerState();
}

class _ExerciseDemoPlayerState extends State<_ExerciseDemoPlayer> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;

  Future<void> _play() async {
    final controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.media.videoUrl));
    setState(() {
      _controller = controller;
      _loading = true;
      _failed = false;
    });
    try {
      await controller.initialize().timeout(const Duration(seconds: 15));
      if (!mounted) return;
      await controller.play();
    } catch (_) {
      if (!mounted) return;
      _controller = null;
      _failed = true;
      await controller.dispose();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final en = widget.en;
    final controller = _controller;
    final supportsVideo = kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final videoError = en
        ? 'Could not play the demonstration.'
        : 'No se pudo reproducir la demostración.';
    if (controller != null && !_loading) {
      return ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) {
          if (value.hasError) return Text(videoError);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: value.aspectRatio,
                child: VideoPlayer(controller),
              ),
              IconButton(
                tooltip: value.isPlaying
                    ? (en ? 'Pause' : 'Pausar')
                    : (en ? 'Play' : 'Reproducir'),
                icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () async {
                  if (value.isPlaying) {
                    await controller.pause();
                  } else {
                    if (value.isCompleted) {
                      await controller.seekTo(Duration.zero);
                    }
                    await controller.play();
                  }
                },
              ),
            ],
          );
        },
      );
    }
    final imageUrl = widget.media.imageUrl;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (imageUrl != null)
          Image.network(
            imageUrl,
            height: 180,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        if (_failed) Text(videoError),
        if (_loading)
          const LinearProgressIndicator()
        else if (supportsVideo)
          TextButton.icon(
            onPressed: _play,
            icon: const Icon(Icons.play_arrow),
            label: Text(en ? 'Play demonstration' : 'Reproducir demostración'),
          )
        else
          Text(en
              ? 'Video playback is unavailable on this platform.'
              : 'El video no se puede reproducir en esta plataforma.'),
      ],
    );
  }
}
