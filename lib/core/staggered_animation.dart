import 'package:flutter/material.dart';

/// Widget qui applique une animation d'apparition décalée (staggered fade-in + slide).
/// Chaque widget enfant reçoit un index qui détermine le délai avant son animation.
class StaggeredFadeIn extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration duration;

  const StaggeredFadeIn({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 350),
  });

  @override
  State<StaggeredFadeIn> createState() => _StaggeredFadeInState();
}

class _StaggeredFadeInState extends State<StaggeredFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    // Délai calculé à partir de l'index (80ms par élément)
    final delay = widget.index * 80;
    // Fraction du début de l'intervalle, bornée pour éviter l'assertion
    // Interval (begin < end) avec un grand nombre d'éléments.
    final beginFraction =
        (delay / widget.duration.inMilliseconds).clamp(0.0, 0.85);
    // Animation d'opacité avec un intervalle décalé
    _opacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(beginFraction, 1.0, curve: Curves.easeOut),
      ),
    );
    // Animation de glissement vertical
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(beginFraction, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    // Déclenche l'animation après le délai calculé
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => SlideTransition(
        position: _slide,
        child: FadeTransition(opacity: _opacity, child: child),
      ),
      child: widget.child,
    );
  }
}
