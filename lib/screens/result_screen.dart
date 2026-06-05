import 'dart:io';
import 'package:flutter/material.dart';
import 'package:animal_ar/app_theme.dart';
import 'package:animal_ar/data/animal_info.dart';
import 'package:animal_ar/services/animal_labeler_service.dart';
import 'package:share_plus/share_plus.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final AnimalLabelerService labelerService;

  const ResultScreen({
    super.key,
    required this.imagePath,
    required this.labelerService,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  AnimalInfo? _info;
  bool _loading = true;
  String? _error;

  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _analyze();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    if (!AnimalLabelerService.isSupported) {
      setState(() {
        _loading = false;
        _info = AnimalDataRepository.getDefault();
      });
      return;
    }
    try {
      final info = await widget.labelerService
          .identifyFromPath(widget.imagePath);
      if (mounted) {
        setState(() {
          _info = info ?? AnimalDataRepository.getDefault();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString();
          _info = AnimalDataRepository.getDefault();
        });
      }
    }
  }

  Future<void> _shareResult() async {
    if (_info == null) return;
    final text = '''
${_info!.emoji} ${_info!.nombre} — ${_info!.especie}

${_info!.descripcion}

🏠 Hábitat: ${_info!.habitat}
🍽️ Dieta: ${_info!.dieta}
⏳ Esperanza de vida: ${_info!.esperanzaVida}

Identificado con Animal AR 🐾
''';
    await Share.shareXFiles(
      [XFile(widget.imagePath)],
      text: text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (!_loading && _info != null)
            IconButton(
              icon: const Icon(Icons.share_rounded),
              tooltip: 'Compartir',
              onPressed: _shareResult,
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppTheme.darkSurface, AppTheme.darkCard]
                : [
                    AppTheme.secondary.withValues(alpha: 0.3),
                    AppTheme.secondary.withValues(alpha: 0.1),
                  ],
          ),
        ),
        child: _loading
            ? _SkeletonLoader(shimmer: _shimmerController)
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Imagen con Hero
                    Hero(
                      tag: widget.imagePath,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.file(
                          File(widget.imagePath),
                          height: 230,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.orange.shade700, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Análisis aproximado. Intenta con otra foto.',
                              style: TextStyle(
                                  color: Colors.orange.shade700, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    if (_info != null)
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        builder: (_, opacity, child) =>
                            Opacity(opacity: opacity, child: child),
                        child: _AnimalInfoCard(info: _info!),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

// ─── Skeleton Loader ─────────────────────────────────────────────────────────
class _SkeletonLoader extends StatelessWidget {
  final AnimationController shimmer;
  const _SkeletonLoader({required this.shimmer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: AnimatedBuilder(
        animation: shimmer,
        builder: (_, __) {
          final gradient = LinearGradient(
            begin: Alignment(-1 + shimmer.value * 3, 0),
            end: Alignment(0 + shimmer.value * 3, 0),
            colors: const [Color(0xFFE0E0E0), Color(0xFFF5F5F5), Color(0xFFE0E0E0)],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ShimmerBox(height: 230, radius: 20, gradient: gradient),
              const SizedBox(height: 20),
              _ShimmerBox(height: 60, radius: 12, gradient: gradient),
              const SizedBox(height: 12),
              _ShimmerBox(height: 80, radius: 12, gradient: gradient),
              const SizedBox(height: 12),
              _ShimmerBox(height: 120, radius: 12, gradient: gradient),
            ],
          );
        },
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double height;
  final double radius;
  final Gradient gradient;
  const _ShimmerBox(
      {required this.height, required this.radius, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

// ─── Info Card ───────────────────────────────────────────────────────────────
class _AnimalInfoCard extends StatelessWidget {
  final AnimalInfo info;
  const _AnimalInfoCard({required this.info});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado con emoji + nombre
            Row(
              children: [
                Text(info.emoji, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.nombre,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        info.especie,
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Fichas rápidas: hábitat, dieta, esperanza de vida, peligro
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(icon: Icons.location_on_rounded, label: info.habitat),
                _InfoChip(icon: Icons.restaurant_rounded, label: info.dieta),
                _InfoChip(
                    icon: Icons.hourglass_bottom_rounded,
                    label: info.esperanzaVida),
                _InfoChip(
                    icon: Icons.warning_amber_rounded,
                    label: info.nivelPeligro,
                    color: _dangerColor(info.nivelPeligro)),
              ],
            ),
            const SizedBox(height: 16),

            // Descripción
            Text(
              info.descripcion,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 20),

            // Cuidados
            _SectionTitle(title: 'Cuidados', icon: Icons.favorite_rounded),
            const SizedBox(height: 8),
            ...info.cuidados.map((e) => _BulletItem(text: e)),

            const SizedBox(height: 16),

            // Curiosidades
            _SectionTitle(
                title: 'Curiosidades', icon: Icons.lightbulb_rounded),
            const SizedBox(height: 8),
            ...info.curiosidades.map((e) => _BulletItem(text: e)),
          ],
        ),
      ),
    );
  }

  Color _dangerColor(String nivel) {
    final n = nivel.toLowerCase();
    if (n.contains('crítico') || n.contains('extinto')) return Colors.red;
    if (n.contains('peligro')) return Colors.orange;
    if (n.contains('vulnerable')) return Colors.amber;
    return AppTheme.primary;
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _InfoChip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  const _BulletItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(color: AppTheme.primary, fontSize: 16)),
          Expanded(
            child: Text(text,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(height: 1.4)),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}