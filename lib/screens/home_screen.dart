import 'package:flutter/material.dart';
import 'package:animal_ar/app_theme.dart';
import 'package:animal_ar/screens/result_screen.dart';
import 'package:animal_ar/screens/explorer_screen.dart';
import 'package:animal_ar/screens/guess_game_screen.dart';
import 'package:animal_ar/services/animal_labeler_service.dart';
import 'package:image_picker/image_picker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final AnimalLabelerService _labelerService = AnimalLabelerService();
  final ImagePicker _picker = ImagePicker();

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _labelerService.dispose();
    super.dispose();
  }

  Future<void> _openCamera() async {
    final XFile? photo =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 92);
    if (photo != null && mounted) _processImage(photo.path);
  }

  Future<void> _openGallery() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
    if (image != null && mounted) _processImage(image.path);
  }

  Future<void> _processImage(String path) async {
    if (!AnimalLabelerService.isSupported) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'La identificación está disponible en Android e iOS. '
              'En otras plataformas puedes explorar el catálogo.',
            ),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, animation, __) =>
          ResultScreen(imagePath: path, labelerService: _labelerService),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0.05, 0), end: Offset.zero)
              .animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        ),
      ),
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bool showCamera = AnimalLabelerService.isSupported;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppTheme.darkSurface, AppTheme.primary.withValues(alpha: 0.15)]
                : [
                    AppTheme.primary.withValues(alpha: 0.15),
                    AppTheme.secondary.withValues(alpha: 0.4),
                  ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.7, end: 1.0),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.elasticOut,
                        builder: (_, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🐾', style: TextStyle(fontSize: 56)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Identificador de Animales',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Toma una foto o elige una imagen y descubre el animal al instante.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: isDark ? Colors.white70 : Colors.black54),
                      ),
                      const SizedBox(height: 36),

                      // ── Identificar ───────────────────────────────────
                      const _SectionLabel(label: 'Identificar'),
                      const SizedBox(height: 10),
                      if (showCamera) ...[
                        _ActionButton(
                          icon: Icons.camera_alt_rounded,
                          label: 'Tomar foto',
                          onPressed: _openCamera,
                        ),
                        const SizedBox(height: 12),
                      ],
                      _ActionButton(
                        icon: Icons.photo_library_rounded,
                        label: 'Elegir de galería',
                        onPressed: _openGallery,
                      ),

                      const SizedBox(height: 24),

                      // ── Explorar y jugar ──────────────────────────────
                      const _SectionLabel(label: 'Explorar y jugar'),
                      const SizedBox(height: 10),
                      _ActionButton(
                        icon: Icons.menu_book_rounded,
                        label: 'Explorar animales',
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const ExplorerScreen())),
                        outlined: true,
                      ),
                      const SizedBox(height: 12),
                      _ActionButton(
                        icon: Icons.emoji_events_rounded,
                        label: '¿Adivinas el animal?',
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const GuessGameScreen())),
                        outlined: true,
                        accentColor: Colors.amber.shade700,
                      ),

                      if (!showCamera) ...[
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'La identificación por cámara está disponible en Android e iOS.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.black38),
                          ),
                        ),
                      ],
                    ],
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

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade500,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool outlined;
  final Color? accentColor;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppTheme.primary;
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: color),
              label: Text(label, style: TextStyle(color: color)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: color, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, color: Colors.white),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
    );
  }
}