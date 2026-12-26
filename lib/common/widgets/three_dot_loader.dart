import 'package:flutter/material.dart';

class ThreeDotLoader extends StatefulWidget {
  const ThreeDotLoader({
    super.key,
    this.size = 24,
    this.color,
    this.duration = const Duration(milliseconds: 1200),
  });

  final double size;
  final Color? color;
  final Duration duration;

  @override
  State<ThreeDotLoader> createState() => _ThreeDotLoaderState();
}

class _ThreeDotLoaderState extends State<ThreeDotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
    _createAnimations();
  }

  @override
  void didUpdateWidget(covariant ThreeDotLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
      _controller
        ..reset()
        ..repeat();
    }
  }

  void _createAnimations() {
    _animations = List.generate(3, (index) {
      final start = index * 0.2;
      final end = (start + 0.6).clamp(0.0, 1.0).toDouble();
      return Tween<double>(begin: 0.45, end: 1).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeInOut),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: widget.size,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedBuilder(
              animation: _animations[index],
              builder: (context, child) => Opacity(
                opacity: _animations[index].value,
                child: Transform.scale(
                  scale: _animations[index].value,
                  child: child,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: widget.size * 0.28),
              ),
            ),
          );
        }),
      ),
    );
  }
}
