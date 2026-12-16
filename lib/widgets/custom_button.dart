import 'package:material_ui/material_ui.dart';

enum CustomButtonStyle { primary, secondary, danger, outline }

/// Універсальна кнопка з чотирма стилями, іконкою і станом завантаження.
/// Під час [isLoading] натискання ігноруються. При натисканні кнопка
/// коротко "підстрибує" (масштаб 0.94 → 1).
class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonStyle style;
  final Widget? icon;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = CustomButtonStyle.primary,
    this.icon,
    this.isLoading = false,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  ButtonStyle _styleFor(ColorScheme c) {
    switch (widget.style) {
      case CustomButtonStyle.primary:
        return FilledButton.styleFrom(backgroundColor: c.primary, foregroundColor: c.onPrimary);
      case CustomButtonStyle.secondary:
        return FilledButton.styleFrom(backgroundColor: c.secondaryContainer, foregroundColor: c.onSecondaryContainer);
      case CustomButtonStyle.danger:
        return FilledButton.styleFrom(backgroundColor: c.error, foregroundColor: c.onError);
      case CustomButtonStyle.outline:
        return OutlinedButton.styleFrom(foregroundColor: c.primary, side: BorderSide(color: c.primary));
    }
  }

  void _handleTap() {
    setState(() => _pressed = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _pressed = false);
    });
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = widget.isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, key: const ValueKey('button-loader')),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 8)],
              Text(widget.text),
            ],
          );
    final onTap = _enabled ? _handleTap : null;
    final button = widget.style == CustomButtonStyle.outline
        ? OutlinedButton(onPressed: onTap, style: _styleFor(scheme), child: label)
        : FilledButton(onPressed: onTap, style: _styleFor(scheme), child: label);
    return AnimatedScale(
      scale: _pressed ? 0.94 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: button,
    );
  }
}
