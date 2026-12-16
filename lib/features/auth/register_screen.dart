import 'package:jasosupporter/app/app_routes.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/api_error_message.dart';
import 'package:jasosupporter/core/utils/auth_form_validator.dart';
import 'package:jasosupporter/data/providers/auth_provider.dart';
import 'package:jasosupporter/features/auth/auth_page_scaffold.dart';
import 'package:jasosupporter/features/auth/social_login_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// 회원가입 전용 화면 (`/auth/register`).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _passwordConfirm = TextEditingController();
  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordConfirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final String? basic = AuthFormValidator.credentials(
      emailValue: _email.text,
      passwordValue: _password.text,
    );
    if (basic != null) {
      setState(() => _error = basic);
      return;
    }
    if (_password.text != _passwordConfirm.text) {
      setState(() => _error = '비밀번호 확인이 일치하지 않습니다.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).register(_email.text, _password.text);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원가입 및 로그인되었습니다.')),
      );
      context.go(AppRoutes.home);
    } catch (e) {
      if (mounted) {
        setState(() => _error = apiErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _social(String provider) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).loginWithProvider(provider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('로그인되었습니다.')),
      );
      context.go(AppRoutes.home);
    } catch (e) {
      if (mounted) {
        setState(() => _error = apiErrorMessage(e));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      title: '회원가입',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            enabled: !_busy,
            cursorColor: AppColors.primary,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            decoration: authFieldDecoration(label: '이메일'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            enabled: !_busy,
            cursorColor: AppColors.primary,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.newPassword],
            decoration: authFieldDecoration(
              label: '비밀번호 (8자 이상)',
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? '비밀번호 보기' : '비밀번호 숨기기',
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordConfirm,
            enabled: !_busy,
            cursorColor: AppColors.primary,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.newPassword],
            onSubmitted: (_) => _submit(),
            decoration: authFieldDecoration(label: '비밀번호 확인'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: AppColors.onSurface, fontSize: 13, height: 1.4),
            ),
          ],
          const SizedBox(height: AppSpacing.blockGap),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('가입하고 시작하기'),
          ),
          const SizedBox(height: 16),
          SocialLoginButtons(enabled: !_busy, onProvider: _social),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: _busy ? null : () => context.go(AppRoutes.login),
            child: const Text('이미 계정이 있나요? 로그인'),
          ),
          TextButton(
            onPressed: _busy ? null : () => context.go(AppRoutes.home),
            child: const Text('나중에 · 홈으로'),
          ),
        ],
      ),
    );
  }
}
