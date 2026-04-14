import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/features/reminders/data/medication_repository.dart';

class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  Timer? _timer;
  final Set<String> _notifiedIds = {};

  @override
  void initState() {
    super.initState();
    _startMedicationChecker();
  }

  void _startMedicationChecker() {
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (!mounted) return;
      final medications = ref.read(medicationsStreamProvider).valueOrNull ?? [];
      final now = DateTime.now();

      for (var med in medications) {
        if (!med.isActive) continue;
        if (med.hour == now.hour && med.minute == now.minute) {
          final notifyKey = '${med.id}_${now.day}_${now.month}';
          if (!_notifiedIds.contains(notifyKey)) {
            _notifiedIds.add(notifyKey);
            _showMedicationDialog(med.name);
          }
        }
      }
    });
  }

  void _showMedicationDialog(String medName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.alarm_on_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Rappel Médicament!', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text("Prenez votre médicament :\n\n$medName", style: const TextStyle(fontSize: 16)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('C\'est noté !', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: widget.child,
      bottomNavigationBar: const _FloatingNavBar(),
    );
  }
}

class _FloatingNavBar extends ConsumerWidget {
  const _FloatingNavBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;

    int currentIndex = 0;
    if (location.startsWith('/home')) currentIndex = 0;
    if (location.startsWith('/consultation')) currentIndex = 1;
    if (location.startsWith('/chat')) currentIndex = 2;
    if (location.startsWith('/history')) currentIndex = 3;
    if (location.startsWith('/profile')) currentIndex = 4;

    final navItems = [
      _NavItem(Icons.home_outlined, Icons.home_rounded, 'Accueil', 0),
      _NavItem(Icons.medical_services_outlined, Icons.medical_services_rounded, 'Consultation', 1),
      _NavItem(Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Chat', 2),
      _NavItem(Icons.history_outlined, Icons.history_rounded, 'Historique', 3),
      _NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profil', 4),
    ];

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border(top: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.15), width: 1.5)),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: navItems.map((item) {
            final isSelected = currentIndex == item.index;
            return GestureDetector(
              onTap: () {
                if (isSelected) return;
                switch (item.index) {
                  case 0: context.go('/home'); break;
                  case 1: context.go('/consultation'); break;
                  case 2: context.go('/chat'); break;
                  case 3: context.go('/history'); break;
                  case 4: context.go('/profile'); break;
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: isSelected ? 16 : 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? item.activeIcon : item.icon,
                      color: isSelected ? Colors.white : AppColors.textHint,
                      size: 24,
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 6),
                      Text(
                        item.label,
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  _NavItem(this.icon, this.activeIcon, this.label, this.index);
}
