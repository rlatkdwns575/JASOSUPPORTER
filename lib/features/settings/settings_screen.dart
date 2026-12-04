import 'package:chatgptmini/core/config/app_config.dart';
import 'package:chatgptmini/core/theme/app_colors.dart';
import 'package:chatgptmini/core/utils/api_error_message.dart';
import 'package:chatgptmini/core/utils/auth_form_validator.dart';
import 'package:chatgptmini/core/utils/string_extensions.dart';
import 'package:chatgptmini/core/widgets/app_components.dart';
import 'package:chatgptmini/data/providers/auth_provider.dart';
import 'package:chatgptmini/data/providers/backend_health_provider.dart';
import 'package:chatgptmini/domain/models/backend_health.dart';
import 'package:chatgptmini/features/home/backend_health_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// S01 설정. 계정 · 최소 연결 상태 · 내보내기만 노출.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    this.experienceCount = 0,
    this.specCount = 0,
    this.interviewAnswerCount = 0,
    this.onExportExperiences,
  });

  final int experienceCount;
  final int specCount;
  final int interviewAnswerCount;
  final VoidCallback? onExportExperiences;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  bool _obscurePassword = true;
  String? _authError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _runAuth(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    setState(() {
      _busy = true;
      _authError = null;
    });
    try {
      await action();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage)),
        );
      }
    } catch (e) {
      setState(() => _authError = apiErrorMessage(e));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _logout() async {
    setState(() => _busy = true);
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('로그아웃되었습니다.')),
      );
      setState(() => _busy = false);
    }
  }

  bool _validateCredentials() {
    final String? error = AuthFormValidator.credentials(
      emailValue: _email.text,
      passwordValue: _password.text,
    );
    if (error != null) {
      setState(() => _authError = error);
      return false;
    }
    return true;
  }

  void _submitLogin() {
    if (_busy || !_validateCredentials()) {
      return;
    }
    _runAuth(
      () => ref.read(authProvider.notifier).login(
            _email.text,
            _password.text,
          ),
      successMessage: '로그인되었습니다.',
    );
  }

  void _submitRegister() {
    if (_busy || !_validateCredentials()) {
      return;
    }
    _runAuth(
      () => ref.read(authProvider.notifier).register(
            _email.text,
            _password.text,
          ),
      successMessage: '회원가입 및 로그인되었습니다.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authProvider);
    final AsyncValue<BackendHealth> health = ref.watch(backendHealthProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '설정',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              const BackendHealthBanner(),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: '계정',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 12),
                    if (auth.isLoggedIn) ...[
                      _InfoRow(label: '이메일', value: auth.email ?? '-'),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _logout,
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('로그아웃'),
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: _email,
                        enabled: !_busy,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.email],
                        decoration: const InputDecoration(
                          labelText: '이메일',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _password,
                        enabled: !_busy,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[AutofillHints.password],
                        onSubmitted: (_) => _submitLogin(),
                        decoration: InputDecoration(
                          labelText: '비밀번호 (8자 이상)',
                          border: const OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? '비밀번호 보기' : '비밀번호 숨기기',
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      if (_authError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _authError!,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: _busy ? null : _submitLogin,
                            child: const Text('로그인'),
                          ),
                          OutlinedButton(
                            onPressed: _busy ? null : _submitRegister,
                            child: const Text('회원가입'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AuthFormValidator.loginHint(
                          authRequired: health.maybeWhen(
                            data: (BackendHealth data) => data.authRequired,
                            orElse: () => false,
                          ),
                        ).softWrapWords(),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: '연결',
                      icon: Icons.cloud_outlined,
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(label: 'API', value: AppConfig.apiBaseUrl),
                    const Divider(height: 22, color: AppColors.outlineVariant),
                    _InfoRow(
                      label: 'API 출처',
                      value: AppConfig.apiBaseUrlSourceLabel,
                    ),
                    if (AppConfig.releaseApiConfigHint != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        AppConfig.releaseApiConfigHint!.softWrapWords(),
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const Divider(height: 22, color: AppColors.outlineVariant),
                    health.when(
                      loading: () => const _InfoRow(
                        label: '서버',
                        value: '확인 중...',
                      ),
                      error: (Object error, StackTrace _) => _InfoRow(
                        label: '서버',
                        value: '연결 실패 · ${apiErrorMessage(error)}',
                      ),
                      data: (BackendHealth data) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _InfoRow(label: '서버', value: data.statusLabel),
                          const Divider(
                            height: 22,
                            color: AppColors.outlineVariant,
                          ),
                          _InfoRow(
                            label: 'CORS',
                            value: data.corsLabel,
                          ),
                          const Divider(
                            height: 22,
                            color: AppColors.outlineVariant,
                          ),
                          _InfoRow(
                            label: 'AI 엔진',
                            value: data.llmProviderLabel,
                          ),
                          const Divider(
                            height: 22,
                            color: AppColors.outlineVariant,
                          ),
                          _InfoRow(
                            label: 'AI 연결',
                            value: data.ollamaReachableLabel,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            ref.invalidate(backendHealthProvider),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('상태 새로고침'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: 'AI · RunPod 가이드',
                      icon: Icons.memory_outlined,
                      accent: AppColors.coaching,
                    ),
                    const SizedBox(height: 10),
                    health.when(
                      loading: () => const Text(
                        '서버 상태를 확인하는 중…',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      error: (_, __) => Text(
                        'API에 연결되지 않아 AI 상태를 확인할 수 없습니다.'
                            .softWrapWords(),
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.error,
                        ),
                      ),
                      data: (BackendHealth data) => Text(
                        data.runPodGuideStatusLine.softWrapWords(),
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: data.ollamaReachable == false
                              ? AppColors.warning
                              : AppColors.onSurfaceVariant,
                          fontWeight: data.ollamaReachable == false
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _GuideStep(
                      index: '1',
                      title: '쓰기 전 · Start',
                      body:
                          'RunPod 콘솔에서 Pod를 Start/Resume 하고 1~3분 기다린 뒤 '
                          '위에서 «상태 새로고침»을 눌러 AI 연결이 «가능»인지 확인합니다.',
                    ),
                    const SizedBox(height: 10),
                    const _GuideStep(
                      index: '2',
                      title: '사용',
                      body:
                          '경험·자소서·면접 화면의 챗봇으로 코칭을 받습니다. '
                          'AI는 선택한 경험 사실만 근거로 답합니다.',
                    ),
                    const SizedBox(height: 10),
                    const _GuideStep(
                      index: '3',
                      title: '끝나면 · Stop',
                      body:
                          'RunPod 콘솔에서 Pod를 Stop 합니다. '
                          'Stop하지 않으면 GPU 요금이 계속 청구됩니다. '
                          'Railway API는 그대로 두어도 됩니다.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionHeader(
                      title: '데이터',
                      icon: Icons.storage_outlined,
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      label: '경험',
                      value: '${widget.experienceCount}개',
                    ),
                    const Divider(height: 22, color: AppColors.outlineVariant),
                    _InfoRow(label: '스펙', value: '${widget.specCount}개'),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: widget.onExportExperiences,
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: const Text('경험·스펙 합본 내보내기'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.index,
    required this.title,
    required this.body,
  });

  final String index;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.coachingTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            index,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.coaching,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body.softWrapWords(),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
