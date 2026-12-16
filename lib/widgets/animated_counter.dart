import 'package:material_ui/material_ui.dart';

/// Лічильник зі значенням від 0 до [maxValue].
/// Анімації: масштаб числа при зміні, плавна зміна кольору при досягненні
/// максимуму, "пружинка" на кнопках, плавний індикатор прогресу.
class AnimatedCounter extends StatefulWidget {
  final int initialValue;
  final int maxValue;
  final Duration animationDuration;
  final Color? primaryColor;

  const AnimatedCounter({
    super.key,
    this.initialValue = 0,
    this.maxValue = 100,
    this.animationDuration = const Duration(milliseconds: 300),
    this.primaryColor,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late int _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.clamp(0, widget.maxValue);
    _controller = AnimationController(vsync: this, duration: widget.animationDuration);
    // 1 -> 1.35 -> 1: число "підскакує" при кожній зміні
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 60),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
    }
    if (_value > widget.maxValue) setState(() => _value = widget.maxValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _change(int delta) {
    final next = (_value + delta).clamp(0, widget.maxValue);
    if (next == _value) return;
    setState(() => _value = next);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.primaryColor ?? Theme.of(context).colorScheme.primary;
    final atMax = _value == widget.maxValue;
    final color = atMax ? Colors.green.shade600 : base;
    final progress = widget.maxValue == 0 ? 0.0 : _value / widget.maxValue;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _scale,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: color),
            duration: widget.animationDuration,
            builder: (context, c, _) => Text(
              '$_value',
              key: const ValueKey('counter-value'),
              style: TextStyle(fontSize: 56, fontWeight: FontWeight.w700, color: c),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 220,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: widget.animationDuration,
            builder: (context, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(atMax ? 'Максимум досягнуто' : '$_value з ${widget.maxValue}', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BounceButton(key: const ValueKey('dec'), icon: Icons.remove, onTap: _value == 0 ? null : () => _change(-1)),
            const SizedBox(width: 16),
            _BounceButton(key: const ValueKey('inc'), icon: Icons.add, onTap: atMax ? null : () => _change(1)),
          ],
        ),
      ],
    );
  }
}

class _BounceButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _BounceButton({super.key, required this.icon, required this.onTap});

  @override
  State<_BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<_BounceButton> {
  double _scale = 1;

  Future<void> _tap() async {
    setState(() => _scale = 0.8);
    await Future.delayed(const Duration(milliseconds: 90));
    if (!mounted) return;
    setState(() => _scale = 1);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 160),
      curve: Curves.elasticOut,
      child: FilledButton.tonal(
        onPressed: widget.onTap == null ? null : _tap,
        style: FilledButton.styleFrom(shape: const CircleBorder(), minimumSize: const Size(52, 52), padding: EdgeInsets.zero),
        child: Icon(widget.icon),
      ),
    );
  }
}
