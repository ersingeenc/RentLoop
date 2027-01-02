import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/auth_user.dart';
import '../../providers/account_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/session_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/brand/rentloop_brand.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool leaving = false;

  Future<void> _logout() async {
    final yes = await confirm(
      context,
      'Çıkış yapılsın mı?',
      'Başka bir hesapla giriş yapabilirsin.',
      'Çıkış yap',
    );
    if (!mounted || !yes || leaving) return;
    setState(() => leaving = true);
    final session = ref.read(sessionProvider.notifier);
    try {
      await ref.read(authRepositoryProvider).logout();
    } catch (_) {
      if (mounted) toast(context, 'Cihazdaki oturum bilgileri temizlenemedi.');
    } finally {
      session.clear();
    }
  }

  Widget _link(String label, IconData icon, String route) => ListTile(
    leading: Icon(icon, color: forest),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: leaving ? null : () => context.pushNamed(route),
  );

  @override
  Widget build(BuildContext context) {
    ref.listen(profileProvider, (_, next) {
      next.whenData(
        (user) => ref.read(sessionProvider.notifier).updateProfile(user),
      );
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilim'),
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            onPressed: leaving ? null : _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MainNav('profile'),
      body: LoadView<AuthUser>(
        ref.watch(profileProvider),
        reload: () => ref.invalidate(profileProvider),
        data: (user) => RefreshIndicator(
          onRefresh: () => refreshView(ref.refresh(profileProvider.future)),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: contentPadding,
            children: [
              const PageIntro(
                eyebrow: 'Kişisel alanın',
                title: 'Profilim',
                caption: 'Hesabını ve RentLoop tercihlerini yönet.',
                icon: Icons.person_pin_circle_outlined,
              ),
              Container(
                clipBehavior: Clip.antiAlias,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF254E40), Color(0xFF102D26)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Color(0x24182D23), blurRadius: 18, offset: Offset(0, 8))],
                ),
                child: Stack(children: [
                  const Positioned(right: -19, bottom: -23, child: Opacity(opacity: .13, child: RentLoopMark(size: 124, onDark: true))),
                  Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundColor: sage,
                      child: Icon(
                        Icons.person_outline_rounded,
                        color: forest,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      user.email,
                      style: const TextStyle(color: Color(0xFFD7E4D8), fontWeight: FontWeight.w600),
                    ),
                    if ((user.phone ?? '').isNotEmpty)
                      Text(
                        user.phone!,
                        style: const TextStyle(color: Color(0xFFD7E4D8)),
                      ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final code in user.roles)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              const {
                                    'KIRACI': 'Kiracı',
                                    'URUN_SAHIBI': 'Ürün sahibi',
                                    'ADMIN': 'Yönetici',
                                    'MODERATOR': 'Moderatör',
                                  }[code] ??
                                  code,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                )]),
              ),
              const SizedBox(height: 16),
              const SectionHeading('Hesap ayarları'),
              const SizedBox(height: 9),
              Card(
                child: Column(
                  children: [
                    _link(
                      'Profili düzenle',
                      Icons.edit_outlined,
                      'edit-profile',
                    ),
                    if (user.can('ADDRESS_SELF'))
                      _link('Adreslerim', Icons.place_outlined, 'addresses'),
                    if (user.can('NOTIFICATION_SELF'))
                      _link(
                        'Bildirimler',
                        Icons.notifications_outlined,
                        'notifications',
                      ),
                  ],
                ),
              ),
              if (user.managesCategories || user.managesUsers) ...[
                const Padding(padding: EdgeInsets.fromLTRB(2, 20, 2, 9), child: SectionHeading('Yönetim alanı')),
                Card(
                  child: Column(
                    children: [
                      if (user.managesCategories)
                        _link(
                          'Kategoriler',
                          Icons.category_outlined,
                          'admin-categories',
                        ),
                      if (user.managesUsers)
                        _link(
                          'Kullanıcı rolleri',
                          Icons.people_outline,
                          'admin-users',
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: leaving ? null : _logout,
                icon: const Icon(Icons.logout),
                label: Text(leaving ? 'Çıkış yapılıyor…' : 'Çıkış yap'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Profili düzenle')),
    body: LoadView<AuthUser>(
      ref.watch(profileProvider),
      reload: () => ref.invalidate(profileProvider),
      data: (user) => _ProfileForm(user),
    ),
  );
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm(this.user);
  final AuthUser user;
  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final form = GlobalKey<FormState>();
  String name = '', phone = '';
  bool busy = false;

  Future<void> _save() async {
    if (busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() => busy = true);
    try {
      final user = await ref.read(accountProvider).update(name, phone);
      if (!mounted) return;
      ref.read(sessionProvider.notifier).updateProfile(user);
      ref.invalidate(profileProvider);
      toast(context, 'Profilin güncellendi.');
      context.pop();
    } catch (e) {
      if (mounted) toast(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: form,
    child: SingleChildScrollView(
      padding: contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Giriş e-postası'),
              subtitle: Text(widget.user.email),
            ),
          ),
          const SizedBox(height: 20),
          EntryField(
            'Ad soyad',
            widget.user.fullName,
            100,
            (text) => name = text,
          ),
          EntryField(
            'Telefon (isteğe bağlı)',
            widget.user.phone ?? '',
            25,
            (text) => phone = text,
            optional: true,
            keyboard: TextInputType.phone,
          ),
          FilledButton(
            onPressed: busy ? null : _save,
            child: Text(busy ? 'Kaydediliyor…' : 'Kaydet'),
          ),
        ],
      ),
    ),
  );
}
