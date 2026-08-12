import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'format.dart';

/// Kartu dasar (mirror .card di CSS).
class RkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const RkCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.card,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(RkRadius.lg),
        boxShadow: rkShadow(p.brightness),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RkRadius.lg),
      child: card,
    );
  }
}

/// Chip label kecil (mirror .chip).
class RkChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const RkChip({super.key, required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(RkRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Tombol utama berwarna solid (mirror .btn variants).
class RkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final bool fullWidth;
  final EdgeInsets padding;
  const RkButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = RkColors.gold,
    this.textColor = Colors.white,
    this.icon,
    this.fullWidth = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 6),
        ],
        Text(label,
            style: TextStyle(
                color: textColor, fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
    return Material(
      color: onTap == null ? color.withOpacity(0.5) : color,
      borderRadius: BorderRadius.circular(RkRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RkRadius.sm),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Checkbox bulat-kotak (mirror .check).
class RkCheck extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onChanged;
  final double size;
  const RkCheck(
      {super.key, required this.on, required this.onChanged, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GestureDetector(
      onTap: () => onChanged(!on),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: on ? RkColors.income : Colors.transparent,
          border: Border.all(
              color: on ? RkColors.income : p.line, width: 1.5),
          borderRadius: BorderRadius.circular(7),
        ),
        child: on
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }
}

/// Header di dalam bottom sheet (grip + judul).
class SheetHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SheetHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(top: 6, bottom: 12),
          decoration: BoxDecoration(
            color: p.line,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(title,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: p.ink)),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

/// Menampilkan bottom sheet bergaya RumahKita.
Future<T?> showRkSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.rk;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.9,
          ),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            bottom: 18 + MediaQuery.of(ctx).padding.bottom,
          ),
          child: SingleChildScrollView(child: child),
        ),
      );
    },
  );
}

/// Label kolom form (mirror .label).
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.rk.inkSoft)),
    );
  }
}

/// Input teks bergaya .field.
class RkField extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool autofocus;
  const RkField({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      autofocus: autofocus,
      style: TextStyle(color: p.ink, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.inkSoft),
        filled: true,
        fillColor: p.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RkRadius.sm),
          borderSide: BorderSide(color: p.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RkRadius.sm),
          borderSide: BorderSide(color: p.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RkRadius.sm),
          borderSide: const BorderSide(color: RkColors.gold, width: 1.4),
        ),
      ),
    );
  }
}

/// Input nominal uang dengan pemformatan ribuan otomatis.
class MoneyInput extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final String? hint;
  const MoneyInput(
      {super.key, required this.value, required this.onChanged, this.hint});

  @override
  State<MoneyInput> createState() => _MoneyInputState();
}

class _MoneyInputState extends State<MoneyInput> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(
        text: widget.value > 0 ? angka(widget.value) : '');
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return TextField(
      controller: _c,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: TextStyle(
          color: p.ink, fontSize: 16, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        prefixText: 'Rp  ',
        prefixStyle: TextStyle(
            color: p.inkSoft, fontSize: 15, fontWeight: FontWeight.w600),
        hintText: widget.hint,
        hintStyle: TextStyle(color: p.inkSoft),
        filled: true,
        fillColor: p.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RkRadius.sm),
          borderSide: BorderSide(color: p.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RkRadius.sm),
          borderSide: BorderSide(color: p.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RkRadius.sm),
          borderSide: const BorderSide(color: RkColors.gold, width: 1.4),
        ),
      ),
      onChanged: (t) {
        final digits = t.replaceAll(RegExp(r'[^0-9]'), '');
        final val = digits.isEmpty ? 0 : int.parse(digits);
        final formatted = val > 0 ? angka(val) : '';
        _c.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
        widget.onChanged(val);
      },
    );
  }
}

/// Progress bar tipis (mirror .progress).
class RkProgress extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  final double height;
  const RkProgress(
      {super.key,
      required this.value,
      required this.color,
      this.height = 10});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: height,
        color: p.surfaceHigh,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0, 1),
          child: Container(color: color),
        ),
      ),
    );
  }
}

/// Toast ringan.
void rkToast(BuildContext context, String msg) {
  final p = context.rk;
  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      bottom: 96,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: p.ink,
              borderRadius: BorderRadius.circular(RkRadius.sm),
            ),
            child: Text(msg,
                style: TextStyle(
                    color: p.bg,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 1600), entry.remove);
}
