import 'dart:math';
import 'package:flutter/material.dart';
import 'package:animal_ar/app_theme.dart';
import 'package:animal_ar/data/animal_info.dart';

class GuessGameScreen extends StatefulWidget {
  const GuessGameScreen({super.key});

  @override
  State<GuessGameScreen> createState() => _GuessGameScreenState();
}

class _GuessGameScreenState extends State<GuessGameScreen>
    with SingleTickerProviderStateMixin {
  // ── Estado del juego ──────────────────────────────────────────────────────
  late List<AnimalInfo> _animals;
  late AnimalInfo _target;
  int _hintsRevealed = 0;   // cuántas pistas se han mostrado
  int _attempts = 0;
  int _score = 0;
  bool _won = false;
  bool _lost = false;
  String _feedback = '';
  final TextEditingController _input = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // Pistas en orden de dificultad (de más difícil a más fácil)
  late List<_Hint> _hints;

  // Animación de shake cuando falla
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  static const int _maxHints = 4;
  static const int _maxAttempts = 5;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn),
    );
    _animals = AnimalDataRepository.getAllAnimals();
    _startNewGame();
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _input.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startNewGame() {
    final rng = Random();
    _target = _animals[rng.nextInt(_animals.length)];
    _hintsRevealed = 1; // siempre empieza con 1 pista
    _attempts = 0;
    _won = false;
    _lost = false;
    _feedback = '';
    _input.clear();

    _hints = [
      _Hint(
        icon: Icons.location_on_rounded,
        label: 'Hábitat',
        value: _target.habitat,
        color: Colors.teal,
      ),
      _Hint(
        icon: Icons.restaurant_rounded,
        label: 'Dieta',
        value: _target.dieta,
        color: Colors.orange,
      ),
      _Hint(
        icon: Icons.lightbulb_rounded,
        label: 'Curiosidad',
        value: _target.curiosidades.isNotEmpty
            ? _target.curiosidades[0]
            : '...',
        color: Colors.purple,
      ),
      _Hint(
        icon: Icons.hourglass_bottom_rounded,
        label: 'Esperanza de vida',
        value: _target.esperanzaVida,
        color: Colors.blue,
      ),
    ];

    setState(() {});
  }

  void _revealNextHint() {
    if (_hintsRevealed < _maxHints) {
      setState(() => _hintsRevealed++);
    }
  }

  void _submitGuess() {
    final guess = _input.text.trim().toLowerCase();
    if (guess.isEmpty) return;

    final correct = _target.nombre.toLowerCase();
    final isCorrect = correct.contains(guess) || guess.contains(correct.split(' ')[0]);

    setState(() {
      _attempts++;
      _input.clear();

      if (isCorrect) {
        _won = true;
        // Más puntos si adivinó con menos pistas y menos intentos
        final hintBonus = (_maxHints - _hintsRevealed + 1) * 100;
        final attemptBonus = (_maxAttempts - _attempts + 1) * 50;
        _score += hintBonus + attemptBonus;
        _feedback = '';
      } else if (_attempts >= _maxAttempts) {
        _lost = true;
        _feedback = '';
      } else {
        _feedback = _attempts == _maxAttempts - 1
            ? '¡Último intento!'
            : 'Incorrecto. ${_maxAttempts - _attempts} intentos restantes.';
        _shakeCtrl.forward(from: 0);
      }
    });
  }

  // ── UI ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adivina el Animal'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          // Puntuación
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text('$_score',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _won || _lost
          ? _ResultView(
              won: _won,
              animal: _target,
              score: _score,
              onNext: _startNewGame,
            )
          : _GameView(
              hints: _hints,
              hintsRevealed: _hintsRevealed,
              maxHints: _maxHints,
              attempts: _attempts,
              maxAttempts: _maxAttempts,
              feedback: _feedback,
              input: _input,
              focusNode: _focusNode,
              shakeAnim: _shakeAnim,
              onRevealHint: _hintsRevealed < _maxHints ? _revealNextHint : null,
              onSubmit: _submitGuess,
            ),
    );
  }
}

// ── Vista principal del juego ─────────────────────────────────────────────
class _GameView extends StatelessWidget {
  final List<_Hint> hints;
  final int hintsRevealed;
  final int maxHints;
  final int attempts;
  final int maxAttempts;
  final String feedback;
  final TextEditingController input;
  final FocusNode focusNode;
  final Animation<double> shakeAnim;
  final VoidCallback? onRevealHint;
  final VoidCallback onSubmit;

  const _GameView({
    required this.hints,
    required this.hintsRevealed,
    required this.maxHints,
    required this.attempts,
    required this.maxAttempts,
    required this.feedback,
    required this.input,
    required this.focusNode,
    required this.shakeAnim,
    required this.onRevealHint,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Card(
            color: AppTheme.primary.withValues(alpha: 0.1),
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('🔍',
                      style: TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text(
                    '¿Qué animal soy?',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Usa las pistas para adivinar',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Intentos restantes (bolitas)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(maxAttempts, (i) {
              Color color;
              if (i < attempts) {
                color = Colors.red.shade300;
              } else {
                color = Colors.green.shade300;
              }
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(
            '${maxAttempts - attempts} intentos restantes',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 20),

          // Pistas reveladas
          ...List.generate(hintsRevealed, (i) {
            final hint = hints[i];
            return TweenAnimationBuilder<double>(
              key: ValueKey(i),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (_, v, child) =>
                  Opacity(opacity: v, child: child),
              child: Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: hint.color.withValues(alpha: 0.15),
                    child: Icon(hint.icon, color: hint.color, size: 20),
                  ),
                  title: Text(hint.label,
                      style: TextStyle(
                          fontSize: 11,
                          color: hint.color,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(hint.value,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                ),
              ),
            );
          }),

          // Pistas bloqueadas
          ...List.generate(maxHints - hintsRevealed, (i) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.grey.shade100,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.grey.shade200,
                  child: const Icon(Icons.lock_rounded,
                      color: Colors.grey, size: 20),
                ),
                title: Text(
                  i == 0 && onRevealHint != null
                      ? 'Revelar pista ${hintsRevealed + 1}'
                      : 'Pista bloqueada',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                trailing: i == 0 && onRevealHint != null
                    ? TextButton(
                        onPressed: onRevealHint,
                        child: const Text('Revelar',
                            style: TextStyle(color: AppTheme.primary)),
                      )
                    : null,
              ),
            );
          }),

          const SizedBox(height: 16),

          // Input de respuesta con shake
          AnimatedBuilder(
            animation: shakeAnim,
            builder: (_, child) {
              final offset = sin(shakeAnim.value * pi * 4) * 8;
              return Transform.translate(
                  offset: Offset(offset, 0), child: child);
            },
            child: TextField(
              controller: input,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                hintText: 'Escribe el nombre del animal...',
                prefixIcon:
                    const Icon(Icons.pets, color: AppTheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.primary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppTheme.primary, width: 2),
                ),
                errorText: feedback.isNotEmpty ? feedback : null,
                errorStyle: const TextStyle(
                    color: Colors.orange, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: onSubmit,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Confirmar respuesta'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Vista de resultado (ganó / perdió) ────────────────────────────────────
class _ResultView extends StatelessWidget {
  final bool won;
  final AnimalInfo animal;
  final int score;
  final VoidCallback onNext;

  const _ResultView({
    required this.won,
    required this.animal,
    required this.score,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(won ? '🎉' : '😢',
                style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              won ? '¡Correcto!' : '¡Se acabaron los intentos!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: won ? AppTheme.primary : Colors.red.shade400,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'El animal era:',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(animal.emoji,
                        style: const TextStyle(fontSize: 56)),
                    const SizedBox(height: 8),
                    Text(
                      animal.nombre,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary),
                    ),
                    Text(
                      animal.especie,
                      style: const TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                          fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      animal.descripcion,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            if (won) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 28),
                  const SizedBox(width: 6),
                  Text(
                    '+$score puntos',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onNext,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Siguiente animal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 28),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Modelo de pista ───────────────────────────────────────────────────────
class _Hint {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _Hint({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}