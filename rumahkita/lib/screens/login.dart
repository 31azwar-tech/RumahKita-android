import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../models/settings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import 'splash.dart';

/// Password demo (sama dgn sumber: 123456).
const _demoPassword = '123456';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 56),
                const SizedBox(height: 14),
                Text('Siapa yang masuk?',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: p.ink)),
                const SizedBox(height: 4),
                Text('Pilih akun keluarga',
                    style: TextStyle(color: p.inkSoft)),
                const SizedBox(height: 30),
                for (final a in kAccounts) ...[
                  _AccountCard(
                    account: a,
                    onTap: () => _askPassword(a),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _askPassword(Account a) {
    showRkSheet(context, _PasswordSheet(account: a, onOk: () {
      ref.read(activeAccountProvider.notifier).state = a;
      Navigator.pop(context);
    }));
  }
}

class _AccountCard extends StatelessWidget {
  final Account account;
  final VoidCallback onTap;
  const _AccountCard({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = Color(account.accent);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RkRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(RkRadius.lg),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
              child: Text(account.name[0],
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                Text(account.roleLabel,
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.85), fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordSheet extends StatefulWidget {
  final Account account;
  final VoidCallback onOk;
  const _PasswordSheet({required this.account, required this.onOk});
  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _c = TextEditingController();
  String? _err;
  bool _show = false;

  void _submit() {
    if (_c.text.isEmpty) {
      setState(() => _err = 'Kata sandi belum diisi.');
      return;
    }
    if (_c.text == _demoPassword) {
      widget.onOk();
    } else {
      setState(() => _err = 'Kata sandi salah. (Demo: 123456)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHeader(title: ''),
        Text('Masuk sebagai ${widget.account.name}',
            style: TextStyle(
                fontWeight: FontWeight.w800, fontSize: 18, color: p.ink)),
        const SizedBox(height: 4),
        Text(widget.account.email,
            style: TextStyle(color: p.inkSoft, fontSize: 12)),
        const SizedBox(height: 16),
        TextField(
          controller: _c,
          obscureText: !_show,
          keyboardType: TextInputType.number,
          autofocus: true,
          style: TextStyle(color: p.ink),
          onChanged: (_) => setState(() => _err = null),
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            hintText: 'Kata sandi',
            filled: true,
            fillColor: p.surface,
            suffixIcon: IconButton(
              icon: Icon(_show ? Icons.visibility_off : Icons.visibility,
                  color: p.inkSoft, size: 20),
              onPressed: () => setState(() => _show = !_show),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RkRadius.sm),
              borderSide: BorderSide(color: p.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RkRadius.sm),
              borderSide: BorderSide(color: p.line),
            ),
          ),
        ),
        if (_err != null) ...[
          const SizedBox(height: 8),
          Text(_err!,
              style: const TextStyle(color: RkColors.expense, fontSize: 12)),
        ],
        const SizedBox(height: 16),
        RkButton(
          label: 'Masuk',
          onTap: _submit,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
