import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mediai/core/config/app_config.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/theme/app_sizes.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/features/consultation/providers/consultation_provider.dart';
import 'package:mediai/shared/providers/theme_locale_providers.dart';
import 'package:mediai/shared/widgets/glass_card.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.s16),
        children: [
          const _SectionHeader(title: 'Apparence'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              SwitchListTile(
                title: const Text('Mode sombre',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Thème sombre pour l\'interface'),
                secondary: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode_outlined,
                    color: AppColors.primary),
                value: isDark,
                activeThumbColor: AppColors.primary,
                onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
              ),
            ]),
          ),
          const SizedBox(height: AppSizes.s16),
          const _SectionHeader(title: 'Langue'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _LangTile(lang: 'fr', label: 'Français', ref: ref),
              const Divider(height: 1, indent: 56),
              _LangTile(lang: 'en', label: 'English', ref: ref),
              const Divider(height: 1, indent: 56),
              _LangTile(lang: 'ar', label: 'العربية', ref: ref),
            ]),
          ),
          const SizedBox(height: AppSizes.s16),
          const _SectionHeader(title: 'Données'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined,
                    color: AppColors.urgent),
                title: const Text('Effacer tout l\'historique',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.urgent)),
                subtitle: const Text('Supprime toutes les consultations'),
                onTap: () => _clearHistory(context, ref),
              ),
            ]),
          ),
          const SizedBox(height: AppSizes.s16),
          const _SectionHeader(title: 'À propos'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              const ListTile(
                leading:
                    Icon(Icons.info_outlined, color: AppColors.primary),
                title: Text('Version',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                trailing: Text(AppConfig.appVersion,
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined,
                    color: AppColors.primary),
                title: const Text('Politique de confidentialité',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right, size: 16),
                onTap: () => _showPrivacy(context),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.feedback_outlined,
                    color: AppColors.primary),
                title: const Text('Envoyer un retour',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right, size: 16),
                onTap: () => launchUrl(Uri.parse(
                    'mailto:support@mediai.app?subject=Feedback%20MediAI%20Pro')),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading:
                    const Icon(Icons.share_outlined, color: AppColors.primary),
                title: const Text('Partager l\'application',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                onTap: () => Share.share(
                  'Essayez MediAI Pro — votre compagnon santé intelligent !',
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppSizes.s16),
          const _SectionHeader(title: 'Compte'),
          GlassCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading:
                  const Icon(Icons.logout_rounded, color: AppColors.urgent),
              title: const Text('Se déconnecter',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: AppColors.urgent)),
              onTap: () => _logout(context, ref),
            ),
          ),
          const SizedBox(height: AppSizes.s32),
        ],
      ),
    );
  }

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Effacer l\'historique'),
        content: const Text(
            'Toutes vos consultations seront supprimées définitivement. Cette action est irréversible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.urgent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Effacer tout'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await ref.read(databaseProvider).deleteAllConsultations(user.uid);
        ref.invalidate(historyProvider);
        ref.invalidate(recentConsultationsProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Historique effacé.')),
          );
        }
      }
    }
  }

  void _showPrivacy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(controller: ctrl, children: const [
            Text('Politique de confidentialité',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text(
              'MediAI Pro respecte votre vie privée.\n\n'
              '• Toutes vos données sont stockées localement sur votre appareil.\n'
              '• Vos symptômes sont envoyés à l\'API xAI (Grok) de manière sécurisée pour analyse.\n'
              '• Aucune donnée personnelle n\'est partagée avec des tiers.\n'
              '• Vous pouvez supprimer toutes vos données à tout moment depuis les paramètres.\n\n'
              'Cette application est un outil d\'aide à la pré-consultation médicale et ne remplace '
              'pas un avis médical professionnel. Consultez toujours un médecin qualifié.',
              style: TextStyle(height: 1.7),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.urgent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) {
        while (context.canPop()) {
          context.pop(); // Clear any sub-screens
        }
        context.go('/login'); // Force redirect and replace stack
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: AppColors.textSecondary)),
    );
  }
}

class _LangTile extends StatelessWidget {
  final String lang, label;
  final WidgetRef ref;
  const _LangTile({required this.lang, required this.label, required this.ref});

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(localeProvider).languageCode;
    final selected = current == lang;
    return ListTile(
      leading: Icon(Icons.language_rounded,
          color: selected ? AppColors.primary : AppColors.textHint),
      title: Text(label,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.primary : null)),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.primary)
          : null,
      onTap: () => ref.read(localeProvider.notifier).setLocale(lang),
    );
  }
}
