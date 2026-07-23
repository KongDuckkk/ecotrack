import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ecotrack/presentation/providers/app_providers.dart';
import 'package:ecotrack/core/theme/app_theme.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _hide = true, _loading = false;
  String? _error;

  @override
  void dispose() { _name.dispose(); _email.dispose(); _pass.dispose(); _confirm.dispose(); super.dispose(); }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authRepositoryProvider).signUpWithEmail(
          email: _email.text.trim(), password: _pass.text, displayName: _name.text.trim());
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
            const SizedBox(height: 20),
            Row(children: [IconButton(icon: const Icon(Icons.arrow_back_ios_new), onPressed: () => context.pop())]),
            const Text('Tao tai khoan', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            const Text('Bat dau hanh trinh song xanh cua ban', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 28),
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(_error!, style: const TextStyle(color: AppTheme.error))),
            Form(key: _form, child: Column(children: [
              TextFormField(controller: _name,
                decoration: const InputDecoration(labelText: 'Ho ten', prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => (v == null || v.isEmpty) ? 'Nhap ho ten' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                validator: (v) => (v == null || !v.contains('@')) ? 'Email khong hop le' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _pass, obscureText: _hide,
                decoration: InputDecoration(labelText: 'Mat khau', prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _hide = !_hide))),
                validator: (v) => (v == null || v.length < 6) ? 'Toi thieu 6 ky tu' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _confirm, obscureText: true,
                decoration: const InputDecoration(labelText: 'Xac nhan mat khau', prefixIcon: Icon(Icons.lock_outlined)),
                validator: (v) => v != _pass.text ? 'Mat khau khong khop' : null),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, height: 54,
                child: ElevatedButton(onPressed: _loading ? null : _register,
                  child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Dang ky'))),
            ])),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('Da co tai khoan? ', style: TextStyle(color: AppTheme.textSecondary)),
              GestureDetector(onTap: () => context.pop(),
                child: const Text('Dang nhap', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 24),
          ]),
        )),
      ),
    );
  }
}
