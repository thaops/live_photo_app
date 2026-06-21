import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../domain/auth_provider.dart';

class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({super.key, required this.isRegister});
  final bool isRegister;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _usernameCtrl.dispose();
    _displayNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.isRegister) {
      await ref.read(authNotifierProvider.notifier).register(
            _usernameCtrl.text.trim(),
            _emailCtrl.text.trim(),
            _passwordCtrl.text,
            _displayNameCtrl.text.trim(),
          );
    } else {
      await ref.read(authNotifierProvider.notifier).login(
            _emailCtrl.text.trim(),
            _passwordCtrl.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authNotifierProvider).loading;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isRegister) ...[
              _Label('Tên hiển thị'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _displayNameCtrl,
                decoration: const InputDecoration(hintText: 'Nhập tên hiển thị'),
                validator: (v) => v == null || v.isEmpty ? 'Không được để trống' : null,
              ),
              const SizedBox(height: 16),
              _Label('Tên người dùng'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(hintText: 'username (không dấu)'),
                validator: (v) => v == null || v.length < 3 ? 'Ít nhất 3 ký tự' : null,
              ),
              const SizedBox(height: 16),
            ],
            _Label('Email'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(hintText: 'email@example.com'),
              validator: (v) => v == null || !v.contains('@') ? 'Email không hợp lệ' : null,
            ),
            const SizedBox(height: 16),
            _Label('Mật khẩu'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                hintText: '••••••••',
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) => v == null || v.length < 6 ? 'Ít nhất 6 ký tự' : null,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              label: widget.isRegister ? 'Tạo tài khoản' : 'Đăng nhập',
              onPressed: _submit,
              loading: loading,
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
        ),
      );
}
