import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/util/error_mapper.dart';
import '../../core/theme/colors.dart';
import '../../core/util/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/error_banner.dart';
import '../../l10n/strings.dart';
import '../assistant/assistant_chat.dart';
import '../auth/data/biometric_service.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final patient = ref.watch(myPatientProvider).valueOrNull;
    final name = ((profile?['full_name'] ?? '') as String).trim();
    final email = (profile?['email'] ?? ref.read(authRepositoryProvider).currentUser?.email ?? '') as String;
    final phone = (profile?['phone'] ?? '') as String;
    final whatsapp = (profile?['whatsapp'] ?? '') as String;
    final fileNo = ((patient?['file_number'] ?? '') as String);

    final content = SafeArea(
      bottom: false,
      child: PageFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          children: [
            Center(
              child: Column(
                children: [
                  UserAvatar(name: name, size: 88),
                  const SizedBox(height: 14),
                  Text(name.isEmpty ? '—' : name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: CColors.navy)),
                  const SizedBox(height: 4),
                  Text(email,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 13.5, color: CColors.muted)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: fileNo.isNotEmpty ? CColors.mint : const Color(0xFFEAF0F5),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(fileNo.isNotEmpty ? Icons.verified_rounded : Icons.link_off_rounded,
                            size: 16, color: fileNo.isNotEmpty ? CColors.tealDark : CColors.muted),
                        const SizedBox(width: 6),
                        Text(fileNo.isNotEmpty ? '${S.fileLinked} $fileNo' : S.fileNotLinked,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: fileNo.isNotEmpty ? CColors.tealDark : CColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            _Group(title: S.account, children: [
              _Tile(icon: Icons.phone_iphone_rounded, title: S.phone, value: phone, ltr: true),
              _Tile(icon: Icons.chat_outlined, title: S.whatsappTileTitle, value: whatsapp, ltr: true),
              _Tile(
                icon: Icons.edit_outlined,
                title: S.editProfile,
                onTap: () => _editProfile(context, ref, name, phone, whatsapp),
              ),
            ]),
            const SizedBox(height: 16),
            _Group(title: S.security, children: const [_BiometricTile()]),
            const SizedBox(height: 24),
            AppButton(
              label: S.logout,
              style: AppButtonStyle.secondary,
              icon: const Icon(Icons.logout_rounded, size: 20),
              onPressed: () => _confirmLogout(context, ref),
            ),
          ],
        ),
      ),
    );
    // The assistant button lives on the profile page only.
    return Stack(
      children: [
        content,
        const Positioned(right: 6, bottom: 4, child: _AssistantFab()),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(S.logoutConfirmTitle,
            style: TextStyle(fontWeight: FontWeight.w700, color: CColors.navy, fontSize: 19)),
        content: const Text(S.logoutConfirmBody, style: TextStyle(height: 1.6, color: CColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text(S.stay)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: CColors.danger),
            child: const Text(S.logout),
          ),
        ],
      ),
    );
    if (yes != true) return;
    ref.read(lockProvider.notifier).unlock();
    if (ref.read(biometricServiceProvider).enabled) {
      // Biometrics on: keep the session on the device, show the login screen with the fingerprint.
      await ref.read(softLogoutProvider.notifier).set(true);
    } else {
      await ref.read(authRepositoryProvider).signOut();
    }
    if (context.mounted) context.go('/login');
  }

  Future<void> _editProfile(
      BuildContext context, WidgetRef ref, String name, String phone, String whatsapp) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _EditSheet(initialName: name, initialPhone: phone, initialWhatsapp: whatsapp),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Text(title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: CColors.muted)),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CColors.divider),
            ),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 60, color: CColors.divider),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, this.value, this.onTap, this.ltr = false});
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool ltr;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        minTileHeight: 60,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 21, color: CColors.tealDark),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: (value ?? '').isEmpty
            ? null
            : Text(value!, textDirection: ltr ? TextDirection.ltr : null, style: const TextStyle(fontSize: 13)),
        trailing: onTap == null ? null : const Icon(Icons.chevron_left_rounded, color: CColors.muted),
      );
}

class _BiometricTile extends ConsumerStatefulWidget {
  const _BiometricTile();

  @override
  ConsumerState<_BiometricTile> createState() => _BiometricTileState();
}

class _BiometricTileState extends ConsumerState<_BiometricTile> {
  late bool _on = ref.read(biometricServiceProvider).enabled;
  bool? _available;

  @override
  void initState() {
    super.initState();
    ref.read(biometricServiceProvider).isAvailable.then((v) {
      if (mounted) setState(() => _available = v);
    });
  }

  Future<void> _toggle(bool v) async {
    final bio = ref.read(biometricServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    if (!v) {
      await bio.setEnabled(false);
      if (mounted) setState(() => _on = false);
      return;
    }
    final status = await bio.authenticateDetailed(S.bioReason);
    if (status != BioStatus.ok) {
      final msg = bioMessage(status);
      if (msg != null) messenger.showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    await bio.setEnabled(true);
    await bio.markAsked();
    if (mounted) setState(() => _on = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_available == false) {
      return const ListTile(
        leading: Icon(Icons.fingerprint_rounded, color: CColors.muted),
        title: Text(S.biometricToggle),
        subtitle: Text(S.bioNotAvailable, style: TextStyle(fontSize: 12.5)),
      );
    }
    return SwitchListTile(
      value: _on,
      onChanged: _available == null ? null : _toggle,
      activeColor: CColors.tealDark,
      secondary: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: CColors.mint, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.fingerprint_rounded, size: 22, color: CColors.tealDark),
      ),
      title: const Text(S.biometricToggle, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _EditSheet extends ConsumerStatefulWidget {
  const _EditSheet({required this.initialName, required this.initialPhone, required this.initialWhatsapp});
  final String initialName;
  final String initialPhone;
  final String initialWhatsapp;

  @override
  ConsumerState<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends ConsumerState<_EditSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initialName);
  late final _phone = TextEditingController(text: widget.initialPhone);
  late final _whatsapp = TextEditingController(text: widget.initialWhatsapp);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .ensureMyPatient(
              name: _name.text.trim(),
              phone: normalizeEgyptPhone(_phone.text),
              whatsapp: normalizeEgyptPhone(_whatsapp.text));
      ref.invalidate(profileProvider);
      ref.invalidate(myPatientProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(S.saved)));
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(S.editProfile,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: CColors.navy)),
            const SizedBox(height: 18),
            AppTextField(
              label: S.fullName,
              controller: _name,
              icon: Icons.person_outline_rounded,
              validator: Validators.fullName,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: S.phone,
              controller: _phone,
              icon: Icons.phone_iphone_rounded,
              ltr: true,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: S.whatsapp,
              controller: _whatsapp,
              icon: Icons.chat_outlined,
              ltr: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              validator: Validators.whatsapp,
              onSubmitted: (_) => _save(),
            ),
            ErrorBanner(_error),
            const SizedBox(height: 18),
            AppButton(label: S.save, loading: _busy, onPressed: _save),
          ],
        ),
      ),
    );
  }
}


/// Floating assistant (bot) button on the RIGHT edge: gently floats, pulsing glow, green "online" dot.
/// The animation always runs (it is purely decorative and cheap).
class _AssistantFab extends StatefulWidget {
  const _AssistantFab();

  @override
  State<_AssistantFab> createState() => _AssistantFabState();
}

class _AssistantFabState extends State<_AssistantFab> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final size = (w * 0.18).clamp(60.0, 76.0);
    final box = size + 26;
    return Semantics(
      button: true,
      label: S.assistantSemantics,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showAssistantChat(context),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = _c.value;
              final bob = math.sin(t * 2 * math.pi) * 4; // float up/down
              final pulse = Curves.easeOut.transform(t);
              return Transform.translate(
                offset: Offset(0, bob),
                child: SizedBox(
                  width: box,
                  height: box,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: size + 24 * pulse,
                        height: size + 24 * pulse,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CColors.teal.withValues(alpha: 0.30 * (1 - pulse)),
                        ),
                      ),
                      Container(
                        width: size,
                        height: size,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0x730A7C9B), blurRadius: 20, offset: Offset(0, 7))],
                        ),
                        child: ClipOval(child: Image.asset('assets/images/climora_ai.png', fit: BoxFit.cover)),
                      ),
                      Positioned(
                        right: (box - size) / 2 - 1,
                        top: (box - size) / 2 + 1,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.2),
                            boxShadow: const [BoxShadow(color: Color(0x6622C55E), blurRadius: 6)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
