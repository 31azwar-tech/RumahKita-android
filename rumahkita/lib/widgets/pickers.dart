import 'package:flutter/material.dart';
import '../models/settings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'format.dart';

/// Toggle memilih akun pencatat (mirror AccountToggle).
class AccountToggle extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const AccountToggle({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Row(
      children: [
        for (final a in kAccounts) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(a.key),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: value == a.key
                      ? Color(a.accent).withOpacity(0.14)
                      : p.surface,
                  border: Border.all(
                      color: value == a.key ? Color(a.accent) : p.line),
                  borderRadius: BorderRadius.circular(RkRadius.sm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: Color(a.accent),
                      child: Text(a.name[0],
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    Text(a.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: value == a.key ? Color(a.accent) : p.ink)),
                  ],
                ),
              ),
            ),
          ),
          if (a != kAccounts.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

/// Segmented control sederhana (mirror .segsimple).
class RkSegmented<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;
  const RkSegmented(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceHigh,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(RkRadius.sm),
      ),
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(o.$1),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: value == o.$1 ? p.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    boxShadow:
                        value == o.$1 ? rkShadow(p.brightness) : null,
                  ),
                  child: Text(o.$2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: value == o.$1 ? p.ink : p.inkSoft)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kolom pemilih tanggal.
class DateField extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const DateField({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GestureDetector(
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (d != null) onChanged(d);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(RkRadius.sm),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, size: 16, color: p.inkSoft),
            const SizedBox(width: 10),
            Text(tanggal(value),
                style: TextStyle(color: p.ink, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

/// Pemilih jam (Hm) opsional.
class TimeFieldOptional extends StatelessWidget {
  final int? h, m;
  final void Function(int? h, int? m) onChanged;
  final String hint;
  const TimeFieldOptional(
      {super.key,
      required this.h,
      required this.m,
      required this.onChanged,
      this.hint = 'Pilih jam'});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final has = h != null && m != null;
    return GestureDetector(
      onTap: () async {
        final t = await showTimePicker(
          context: context,
          initialTime:
              has ? TimeOfDay(hour: h!, minute: m!) : TimeOfDay.now(),
        );
        if (t != null) onChanged(t.hour, t.minute);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(RkRadius.sm),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule_outlined, size: 16, color: p.inkSoft),
            const SizedBox(width: 10),
            Text(has ? jam(h!, m!) : hint,
                style: TextStyle(
                    color: has ? p.ink : p.inkSoft, fontSize: 14)),
            const Spacer(),
            if (has)
              GestureDetector(
                onTap: () => onChanged(null, null),
                child: Icon(Icons.close, size: 16, color: p.inkSoft),
              ),
          ],
        ),
      ),
    );
  }
}
