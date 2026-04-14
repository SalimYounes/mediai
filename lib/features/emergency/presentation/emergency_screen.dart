import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mediai/core/theme/app_colors.dart';
import 'package:mediai/core/theme/app_sizes.dart';
import 'package:mediai/shared/widgets/glass_card.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _makeCall(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Urgences (Tunisie)'),
        backgroundColor: AppColors.urgent,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.s16),
        children: [
          const Text(
            'En cas d\'urgence médicale grave, appelez immédiatement les secours.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.urgent,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.s24),
          
          const Text(
            'Numéros Rapides',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSizes.s12),
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _EmergencyButton(
                title: 'SAMU',
                number: '190',
                color: const Color(0xFFD32F2F),
                onTap: () => _makeCall('190'),
              ),
              _EmergencyButton(
                title: 'Police',
                number: '197',
                color: const Color(0xFF1976D2),
                onTap: () => _makeCall('197'),
              ),
              _EmergencyButton(
                title: 'Pompiers',
                number: '198',
                color: const Color(0xFFE64A19),
                onTap: () => _makeCall('198'),
              ),
              _EmergencyButton(
                title: 'Protection Civile',
                number: '1009',
                color: const Color(0xFFC2185B),
                onTap: () => _makeCall('1009'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s32),
          
          const Text(
            'Guide de Premiers Secours',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSizes.s12),
          
          const _FirstAidCard(
            title: 'Crise cardiaque',
            icon: Icons.favorite_border,
            color: AppColors.urgent,
            steps: [
              '1. Appelez immédiatement le SAMU (190).',
              '2. Asseyez la personne et tentez de la rassurer.',
              '3. Desserrez ses vêtements (col, cravate, ceinture).',
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          
          const _FirstAidCard(
            title: 'Étouffement',
            icon: Icons.personal_injury_outlined,
            color: Colors.orange,
            steps: [
              '1. Donnez jusqu\'à 5 claques vigoureuses dans le dos.',
              '2. Si échec : effectuez 5 compressions abdominales (Heimlich).',
              '3. Appelez les secours si l\'objet n\'est pas expulsé.',
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          
          const _FirstAidCard(
            title: 'Évanouissement',
            icon: Icons.airline_seat_flat_outlined,
            color: Colors.blue,
            steps: [
              '1. Allongez la personne sur le dos.',
              '2. Surélevez ses jambes (environ 30 cm).',
              '3. Si elle ne réagit pas, mettez-la en Position Latérale de Sécurité (PLS) et appelez le 190.',
            ],
          ),
        ],
      ),
    );
  }
}

class _EmergencyButton extends StatelessWidget {
  final String title;
  final String number;
  final Color color;
  final VoidCallback onTap;

  const _EmergencyButton({
    required this.title,
    required this.number,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.r12),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone, size: 16),
              const SizedBox(width: 6),
              Text(
                number,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FirstAidCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> steps;

  const _FirstAidCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: AppSizes.s12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.s12),
          ...steps.map((step) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  step,
                  style: const TextStyle(height: 1.4, fontSize: 14),
                ),
              )),
        ],
      ),
    );
  }
}
