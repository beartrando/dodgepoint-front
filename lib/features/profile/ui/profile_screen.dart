import 'package:front/infrastructure/app/privacy_policy.dart';
import 'package:front/features/history/ui/widgets/player_stats_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:front/contracts/proto/common/error.pb.dart' as error_proto;
import 'package:front/domain/profile/entities/profile.dart';
import 'package:front/domain/profile/repositories/profile_repository_provider.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';
import 'package:front/domain/profile/value_objects/profile_nickname.dart';
import 'package:front/features/profile/providers/my_profile_provider.dart';
import 'package:front/features/profile/providers/profile_provider.dart';
import 'package:front/features/profile/ui/widgets/profile_avatar_view.dart';
import 'package:front/infrastructure/auth/auth_service_provider.dart';
import 'package:front/infrastructure/localization/generated/l10n.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(myProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).profile)),
      body: profileAsync.when(
        data: (profile) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _ProfileForm(key: ValueKey(profile.id), profile: profile),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text(S.of(context).error(err))),
      ),
    );
  }
}

/// Выбор аватарки: пресет 1..4, Gravatar или «нет».
sealed class _AvatarChoice {
  const _AvatarChoice();

  static _AvatarChoice of(ProfileAvatar avatar) {
    final presetIndex = avatar.presetIndex;
    if (presetIndex != null) return _PresetChoice(presetIndex);
    if (avatar.isGravatar) return const _GravatarChoice();
    return const _NoneChoice();
  }
}

class _NoneChoice extends _AvatarChoice {
  const _NoneChoice();

  @override
  bool operator ==(Object other) => other is _NoneChoice;

  @override
  int get hashCode => 0;
}

class _PresetChoice extends _AvatarChoice {
  final int index;

  const _PresetChoice(this.index);

  @override
  bool operator ==(Object other) =>
      other is _PresetChoice && other.index == index;

  @override
  int get hashCode => index;
}

class _GravatarChoice extends _AvatarChoice {
  const _GravatarChoice();

  @override
  bool operator ==(Object other) => other is _GravatarChoice;

  @override
  int get hashCode => -1;
}

/// Результат окна выбора аватарки.
class _AvatarSelection {
  final _AvatarChoice choice;
  final String email;

  const _AvatarSelection(this.choice, this.email);
}

class _ProfileForm extends ConsumerStatefulWidget {
  final Profile profile;

  const _ProfileForm({required this.profile, super.key});

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;

  late _AvatarChoice _choice;
  String _email = '';
  bool _emailLoaded = false;
  bool _saving = false;
  bool _deleting = false;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(
      text: widget.profile.nickname.value,
    );
    _choice = _AvatarChoice.of(widget.profile.avatar);
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  /// Сохранённый email из auth — подставляется в окно выбора Gravatar.
  Future<void> _ensureEmailLoaded() async {
    if (_emailLoaded) return;
    _emailLoaded = true;
    try {
      _email = await ref.read(profileRepositoryProvider).getMyEmail();
    } catch (_) {
      // email не обязателен: пользователь введёт его сам.
      // Сбрасываем флаг, чтобы следующее сохранение повторило загрузку.
      _emailLoaded = false;
    }
  }

  /// Что уйдёт на сервер: аватар и опциональный email.
  ///
  /// Email из auth грузится только при открытии окна выбора аватарки, поэтому
  /// при сохранении «нетронутой» формы с Gravatar подтягиваем его здесь.
  /// Если email получить не удалось, а профиль уже на Gravatar — оставляем
  /// текущий `gravatar:<hash>` (сервер принимает его и без email).
  Future<(String avatar, String? email)?> _resolveAvatarUpdate() async {
    final choice = _choice;
    if (choice is _NoneChoice) return ('', null);
    if (choice is _PresetChoice) {
      return (ProfileAvatar.preset(choice.index).value, null);
    }

    final email = _email.trim();
    if (email.isNotEmpty) return (ProfileAvatar.gravatarRequest, email);

    await _ensureEmailLoaded();
    final loadedEmail = _email.trim();
    if (loadedEmail.isNotEmpty) {
      return (ProfileAvatar.gravatarRequest, loadedEmail);
    }

    final current = widget.profile.avatar;
    if (current.isGravatar) return (current.value, null);

    return null;
  }

  Future<void> _editAvatar() async {
    await _ensureEmailLoaded();
    if (!mounted) return;

    final selection = await showModalBottomSheet<_AvatarSelection>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AvatarPickerSheet(
        current: _choice,
        currentAvatar: widget.profile.avatar,
        email: _email,
      ),
    );

    if (selection != null && mounted) {
      setState(() {
        _choice = selection.choice;
        _email = selection.email;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _serverError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final resolved = await _resolveAvatarUpdate();
      if (resolved == null) {
        // Gravatar выбран, но email ни в форме, ни в auth нет.
        if (mounted) setState(() => _serverError = S.of(context).emailInvalid);
        return;
      }
      final (avatar, email) = resolved;

      final updated = await ref
          .read(profileRepositoryProvider)
          .update(
            nickname: ProfileNickname(_nicknameController.text),
            avatar: avatar,
            email: email,
          );

      ref.invalidate(myProfileProvider);
      ref.invalidate(profileProvider(updated.id));

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.of(context).profileSaved)));
      Navigator.of(context).popUntil(ModalRoute.withName('/'));
    } on error_proto.ErrorObject catch (error) {
      if (mounted) setState(() => _serverError = error.details);
    } catch (error) {
      if (mounted) setState(() => _serverError = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// ID игрока в буфер обмена (TASK-83).
  Future<void> _copyId() async {
    await Clipboard.setData(ClipboardData(text: widget.profile.id.value));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context).profileIdCopied)));
  }

  /// Удаление аккаунта с подтверждением (TASK-74.15).
  /// Политика на сайте, на языке приложения (TASK-74.2, требование Google Play).
  Future<void> _openPrivacyPolicy() async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uri = privacyPolicyUri(Localizations.localeOf(context).languageCode);

    if (!await ref.read(linkOpenerProvider)(uri)) {
      messenger.showSnackBar(SnackBar(content: Text(s.linkOpenFailed)));
    }
  }

  Future<void> _deleteAccount() async {
    final s = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.accountDeleteTitle),
        content: Text(s.accountDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.accountDeleteCancel),
          ),
          TextButton(
            key: const ValueKey('accountDeleteConfirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            child: Text(s.accountDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _deleting = true;
      _serverError = null;
    });
    try {
      await ref.read(authServiceProvider).deleteAccount();
      ref.invalidate(myProfileProvider);
      ref.invalidate(profileProvider(widget.profile.id));

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil(ModalRoute.withName('/'));
      messenger.showSnackBar(SnackBar(content: Text(s.accountDeleted)));
    } on error_proto.ErrorObject catch (error) {
      if (mounted) setState(() => _serverError = error.details);
    } catch (error) {
      if (mounted) setState(() => _serverError = error.toString());
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final profile = widget.profile;
    final busy = _saving || _deleting;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  s.profileId(profile.id.value),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              IconButton(
                key: const ValueKey('profileIdCopy'),
                icon: const Icon(Icons.copy, size: 16),
                tooltip: s.profileIdCopy,
                visualDensity: VisualDensity.compact,
                onPressed: _copyId,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: _saving ? null : _editAvatar,
              child: Stack(
                children: [
                  _ChoicePreview(
                    choice: _choice,
                    currentAvatar: profile.avatar,
                    size: 96,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(
                        Icons.edit,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nicknameController,
            maxLength: ProfileNickname.maxLength,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              labelText: s.nicknameLabel,
              helperText: s.nicknameHint,
            ),
            validator: (value) => ProfileNickname.validate(value ?? '') == null
                ? null
                : s.nicknameInvalid,
          ),
          const SizedBox(height: 16),
          Text(s.profileLevel(profile.level.value)),
          Text(s.profileRating(profile.rating.value)),
          if (_serverError != null) ...[
            const SizedBox(height: 12),
            Text(
              _serverError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          // TASK-59: статистика по боям
          const PlayerStatsCard(),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: busy ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(s.save),
          ),
          const SizedBox(height: 32),
          TextButton(
            key: const ValueKey('privacyPolicy'),
            onPressed: _openPrivacyPolicy,
            child: Text(s.privacyPolicy),
          ),
          TextButton(
            key: const ValueKey('accountDelete'),
            onPressed: busy ? null : _deleteAccount,
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: _deleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(s.accountDelete),
          ),
        ],
      ),
    );
  }
}

/// Превью выбранной аватарки. Для Gravatar показывает текущую картинку, если
/// профиль уже на Gravatar, иначе — иконку «@» (хеш посчитает сервер).
class _ChoicePreview extends StatelessWidget {
  final _AvatarChoice choice;
  final ProfileAvatar currentAvatar;
  final double size;

  const _ChoicePreview({
    required this.choice,
    required this.currentAvatar,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return switch (choice) {
      _NoneChoice() => ProfileAvatarView(
        avatar: ProfileAvatar.none(),
        size: size,
      ),
      _PresetChoice(:final index) => ProfileAvatarView(
        avatar: ProfileAvatar.preset(index),
        size: size,
      ),
      _GravatarChoice() =>
        currentAvatar.isGravatar
            ? ProfileAvatarView(avatar: currentAvatar, size: size)
            : CircleAvatar(
                radius: size / 2,
                child: Icon(Icons.alternate_email, size: size * 0.5),
              ),
    };
  }
}

/// Окно выбора аватарки. При выборе Gravatar показывает поле email;
/// при выборе иконки поле скрывается (email в auth остаётся).
class _AvatarPickerSheet extends StatefulWidget {
  final _AvatarChoice current;
  final ProfileAvatar currentAvatar;
  final String email;

  const _AvatarPickerSheet({
    required this.current,
    required this.currentAvatar,
    required this.email,
  });

  @override
  State<_AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<_AvatarPickerSheet> {
  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late _AvatarChoice _choice;

  @override
  void initState() {
    super.initState();
    _choice = widget.current;
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _done() {
    if (_choice is _GravatarChoice && !_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(
      context,
    ).pop(_AvatarSelection(_choice, _emailController.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.avatarLabel,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                _option(const _NoneChoice(), s.avatarNone),
                for (var i = 1; i <= ProfileAvatar.presetCount; i++)
                  _option(_PresetChoice(i), null),
                _option(const _GravatarChoice(), s.avatarGravatar),
              ],
            ),
            if (_choice is _GravatarChoice) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(labelText: s.emailLabel),
                validator: (value) =>
                    _emailPattern.hasMatch((value ?? '').trim())
                    ? null
                    : s.emailInvalid,
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _done,
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(_AvatarChoice choice, String? label) {
    final selected = _choice == choice;

    return GestureDetector(
      onTap: () => setState(() => _choice = choice),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: _ChoicePreview(
              choice: choice,
              currentAvatar: widget.currentAvatar,
              size: 48,
            ),
          ),
          if (label != null) Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
