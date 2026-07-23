import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ecotrack/presentation/providers/app_providers.dart';
import 'package:ecotrack/core/theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true, _loading = false;
  String? _error;

  @override
  void dispose() { _email.dispose(); _pass.dispose(); super.dispose(); }

  Future<void> _loginEmail() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).signInWithEmail(email: _email.text.trim(), password: _pass.text);
      if (mounted) context.go('/home');
    } catch (e) { setState(() => _error = e.toString()); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _loginGoogle() async {
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (mounted) context.go('/home');
    } catch (e) { setState(() => _error = e.toString()); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFE8F5E9), Color(0xFFF1F8E9), Colors.white],
              begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(children: [
            const SizedBox(height: 48),
            Container(width: 90, height: 90,
              decoration: BoxDecoration(gradient: AppTheme.greenGradient, borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))]),
              child: const Center(child: Text('🌍', style: TextStyle(fontSize: 44)))),
            const SizedBox(height: 20),
            const Text('Chao mung tro lai!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            const Text('Dang nhap de tiep tuc hanh trinh xanh', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 36),
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.error.withOpacity(0.3))),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: AppTheme.error, size: 18), const SizedBox(width: 8),
                  Expanded(child: Text(_error!, style: const TextStyle(color: AppTheme.error, fontSize: 13))),
                ]),
              ),
            Form(key: _form, child: Column(children: [
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                validator: (v) => (v == null || !v.contains('@')) ? 'Email khong hop le' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _pass, obscureText: _hide,
                decoration: InputDecoration(labelText: 'Mat khau', prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _hide = !_hide))),
                validator: (v) => (v == null || v.length < 6) ? 'Toi thieu 6 ky tu' : null),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerRight,
                child: TextButton(onPressed: () {}, child: const Text('Quen mat khau?', style: TextStyle(color: AppTheme.primary)))),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, height: 54,
                child: ElevatedButton(onPressed: _loading ? null : _loginEmail,
                  child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Dang nhap'))),
            ])),
            const SizedBox(height: 24),
            Row(children: [
              const Expanded(child: Divider()),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('hoac', style: TextStyle(color: Colors.grey.shade500))),
              const Expanded(child: Divider()),
            ]),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, height: 54,
              child: OutlinedButton.icon(onPressed: _loading ? null : _loginGoogle,
                style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    side: const BorderSide(color: Color(0xFFE0E0E0))),
                icon: const Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.red)),
                label: const Text('Dang nhap voi Google', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)))),
            const SizedBox(height: 32),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('Chua co tai khoan? ', style: TextStyle(color: AppTheme.textSecondary)),
              GestureDetector(onTap: () => context.push('/register'),
                child: const Text('Dang ky ngay', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 24),
          ]),
        )),
      ),
    );
  }
}
