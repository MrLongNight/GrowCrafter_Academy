import 'package:material_ui/material_ui.dart';

/// Skippable, code-drawn startup animation with reduced-motion support.
class IntroScreen extends StatefulWidget {
  const IntroScreen({required this.onComplete, super.key});

  final VoidCallback onComplete;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  bool _completed = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2200),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) _complete();
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _complete());
    } else if (!_completed && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_completed) return;
    if (state == AppLifecycleState.resumed) {
      if (_paused) {
        _paused = false;
        _controller.forward();
      }
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _paused = true;
      _controller.stop(canceled: false);
    }
  }

  void _complete() {
    if (_completed || !mounted) return;
    _completed = true;
    widget.onComplete();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGerman = Localizations.localeOf(context).languageCode == 'de';
    final colors = Theme.of(context).colorScheme;
    final animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF101A18),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, child) => Opacity(
                  opacity: animation.value,
                  child: Transform.scale(
                    scale: 0.88 + 0.12 * animation.value,
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.primary, width: 2),
                        color: const Color(0xFF1D302A),
                      ),
                      child: Icon(
                        Icons.eco_rounded,
                        size: 58,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'GrowCrafter Academy',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isGerman
                          ? 'Dein Spiel. Dein Wissen. Dein Grow.'
                          : 'Your game. Your knowledge. Your grow.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      width: 180,
                      child: LinearProgressIndicator(
                        value: animation.value,
                        minHeight: 3,
                        color: colors.primary,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: TextButton(
                onPressed: _complete,
                child: Text(isGerman ? 'Überspringen' : 'Skip'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
