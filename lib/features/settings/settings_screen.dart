import 'package:jasosupporter/app/app_routes.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/data/providers/auth_provider.dart';
import 'package:jasosupporter/features/settings/local_ollama_panel.dart';
import 'package:jasosupporter/features/settings/target_job_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _SettingsTab { account, job, ai, data }

/// S01 설정. 계정 · 직무 · 로컬 AI · 데이터.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    this.experienceCount = 0,
    this.specCount = 0,
    this.interviewAnswerCount = 0,
    this.onExportExperiences,
    required this.targetJobController,
    required this.onSaveTargetJob,
    this.enabled = true,
  });

  final int experienceCount;
  final int specCount;
  final int interviewAnswerCount;
  final VoidCallback? onExportExperiences;
  final TextEditingController targetJobController;
  final Future<void> Function() onSaveTargetJob;
  final bool enabled;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  _SettingsTab _tab = _SettingsTab.account;
  bool _busy = false;
  bool _savingTargetJob = false;
  int _jobSaveRevision = 0;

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

  Future<void> _saveJob() async {
    setState(() => _savingTargetJob = true);
    try {
      await widget.onSaveTargetJob();
      _jobSaveRevision += 1;
    } finally {
      if (mounted) {
        setState(() => _savingTargetJob = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = ref.watch(authProvider);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool sideBySide = constraints.maxWidth >= 760;
        final Widget nav = _SettingsNav(
          selected: _tab,
          onSelect: (_SettingsTab tab) => setState(() => _tab = tab),
        );
        final Widget body = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfileHeader(auth: auth),
            const SizedBox(height: 28),
            _tabBody(auth),
          ],
        );
        if (!sideBySide) {
          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              _ProfileHeader(auth: auth),
              const SizedBox(height: 16),
              nav,
              const SizedBox(height: 20),
              _tabBody(auth),
            ],
          );
        }
        return Padding(
          padding: AppSpacing.pagePadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 200, child: nav),
              const SizedBox(width: 36),
              Expanded(
                child: SingleChildScrollView(child: body),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabBody(AuthState auth) {
    return switch (_tab) {
      _SettingsTab.account => _accountBody(auth),
      _SettingsTab.job => _jobBody(),
      _SettingsTab.ai => const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionLabel(
            title: '로컬 AI',
            subtitle: '이 PC에서 모델을 받아 코칭합니다.',
          ),
          SizedBox(height: 10),
          LocalOllamaPanel(showTitle: false),
        ],
      ),
      _SettingsTab.data => _dataBody(),
    };
  }

  Widget _accountBody(AuthState auth) {
    if (!auth.isLoggedIn) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '로그인하면 경험과 자소서가 이 계정에 남습니다.',
              style: TextStyle(fontSize: 14, height: 1.45, color: AppColors.onSurface),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => context.push(AppRoutes.login),
                    child: const Text('로그인'),
                  ),
                  OutlinedButton(
                    onPressed: () => context.push(AppRoutes.register),
                    child: const Text('회원가입'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final String email = auth.email?.trim().isNotEmpty == true ? auth.email!.trim() : '-';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel(title: '계정'),
        const SizedBox(height: 10),
        _GroupCard(
          children: [
            _SettingRow(label: '이메일', value: email),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: TextButton(
            onPressed: _busy ? null : _logout,
            style: TextButton.styleFrom(foregroundColor: AppColors.onSurfaceVariant),
            child: const Text('로그아웃'),
          ),
        ),
      ],
    );
  }

  Widget _jobBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel(
          title: '지원 희망 직무',
          subtitle: '자소서와 코칭에 함께 쓰입니다.',
        ),
        const SizedBox(height: 10),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TargetJobPicker(
                controller: widget.targetJobController,
                enabled: widget.enabled && !_savingTargetJob,
                savedRevision: _jobSaveRevision,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: !widget.enabled || _savingTargetJob ? null : _saveJob,
                  child: Text(_savingTargetJob ? '저장 중…' : '저장'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dataBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel(
          title: '내 기록',
          subtitle: '저장한 경험과 답변으로 이동합니다.',
        ),
        const SizedBox(height: 10),
        _GroupCard(
          children: [
            _SettingRow(
              label: '경험',
              value: '${widget.experienceCount}개',
              onTap: () => context.go(AppRoutes.experience),
            ),
            _SettingRow(
              label: '스펙',
              value: '${widget.specCount}개',
              onTap: () => context.go(AppRoutes.experienceSpecs),
            ),
            _SettingRow(
              label: '면접 답변',
              value: '${widget.interviewAnswerCount}개',
              onTap: () => context.go(AppRoutes.interview),
            ),
            if (widget.onExportExperiences != null)
              _SettingRow(
                label: '경험·스펙 내보내기',
                onTap: widget.onExportExperiences,
              ),
          ],
        ),
      ],
    );
  }
}

class _SettingsNav extends StatelessWidget {
  const _SettingsNav({
    required this.selected,
    required this.onSelect,
  });

  final _SettingsTab selected;
  final ValueChanged<_SettingsTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final ({_SettingsTab tab, String label}) item in const [
          (tab: _SettingsTab.account, label: '계정'),
          (tab: _SettingsTab.job, label: '직무'),
          (tab: _SettingsTab.ai, label: '로컬 AI'),
          (tab: _SettingsTab.data, label: '데이터'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _NavButton(
              label: item.label,
              selected: selected == item.tab,
              onTap: () => onSelect(item.tab),
            ),
          ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.onPrimaryContainer : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.auth});

  final AuthState auth;

  @override
  Widget build(BuildContext context) {
    final String email = auth.email?.trim() ?? '';
    final bool loggedIn = auth.isLoggedIn && email.isNotEmpty;
    final String title = loggedIn ? _accountHandle(email) : '로그인 필요';
    final String subtitle = loggedIn ? email : '계정을 연결하면 기록이 이 기기에 남습니다.';
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            loggedIn ? _accountInitial(email) : '?',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.outline),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    this.value,
    this.onTap,
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.onSurfaceVariant),
                  ),
                ),
              ],
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _accountHandle(String email) {
  final String local = email.split('@').first.trim();
  return local.isEmpty ? '계정' : local;
}

String _accountInitial(String email) {
  final String local = email.split('@').first.trim();
  if (local.isEmpty) {
    return '?';
  }
  final String chars = local.length >= 2 ? local.substring(0, 2) : local;
  return chars.toUpperCase();
}
