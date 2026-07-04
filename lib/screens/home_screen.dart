import 'package:flutter/material.dart';

import '../models/detective_case.dart';
import '../theme/app_theme.dart';
import 'gameplay_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.detectiveCases});

  final List<DetectiveCase> detectiveCases;

  @override
  Widget build(BuildContext context) {
    final previewCase = detectiveCases.first;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0A1522),
              AppTheme.background,
              const Color(0xFF091B28),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: const Text('Kısa süreli bellek antrenmanı'),
                      ),
                      const SizedBox(height: 56),
                      Text(
                        'Kuantum\nDedektif',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontSize: 42, height: 0.95),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Gözlemle, hatırla ve sadece gerçek kaymaları ayıkla.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 28),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                previewCase.title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                previewCase.location,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                previewCase.summary,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _MetaPill(
                                    icon: Icons.timer_outlined,
                                    text:
                                        '${previewCase.memorizeSeconds} sn hafıza',
                                  ),
                                  _MetaPill(
                                    icon: Icons.search_rounded,
                                    text:
                                        '${previewCase.changes.length} değişiklik',
                                  ),
                                  _MetaPill(
                                    icon: Icons.psychology_alt_outlined,
                                    text: 'Sürekli yeni vaka',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => GameplayScreen(
                                  detectiveCases: detectiveCases,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Vakaya Başla'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        child: Text(
                          'MVP sürüm: tek vaka, tam oyun döngüsü',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                        ),
                      ),
                      const SizedBox(height: 8),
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }
}
