import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/demo_case.dart';
import '../models/detective_case.dart';
import '../theme/app_theme.dart';
import '../widgets/scene_canvas.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.detectiveCases,
    this.initialCaseIndex = 0,
  });

  final List<DetectiveCase> detectiveCases;
  final int initialCaseIndex;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  Timer? _memorizeTimer;
  Timer? _detectTimer;
  Timer? _autoAdvanceTimer;

  late int _currentCaseIndex;
  late final List<DetectiveCase> _caseQueue;
  GamePhase _phase = GamePhase.briefing;
  int _memorizeRemaining = 0;
  int _detectRemaining = 0;
  int _wrongObjectHits = 0;
  int _backgroundMisses = 0;
  int _falseClueHits = 0;
  bool _mistakeFlash = false;
  DateTime? _detectStartedAt;
  String? _failureReason;
  final Set<String> _foundObjectIds = <String>{};

  DetectiveCase get _currentCase => _caseQueue[_currentCaseIndex];
  int get _nextCaseIndex => _currentCaseIndex + 1;
  DetectiveCase get _nextCase => _caseQueue[_nextCaseIndex];
  int get _totalMistakes =>
      _wrongObjectHits + _backgroundMisses + _falseClueHits;
  bool get _solvedCase => _foundObjectIds.length == _currentCase.changes.length;
  bool get _perfectClear => _solvedCase && _totalMistakes == 0;

  @override
  void initState() {
    super.initState();
    _caseQueue = [...widget.detectiveCases];
    if (_caseQueue.isEmpty) {
      _caseQueue.addAll(DemoCases.all);
    }
    _currentCaseIndex = widget.initialCaseIndex.clamp(0, _caseQueue.length - 1);
    _ensureCasesAvailable(_currentCaseIndex + 2);
    _prepareBriefing(notify: false);
  }

  void _ensureCasesAvailable(int targetIndex) {
    while (_caseQueue.length <= targetIndex) {
      _caseQueue.add(DemoCases.generate(_caseQueue.length));
    }
  }

  @override
  void dispose() {
    _memorizeTimer?.cancel();
    _detectTimer?.cancel();
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _prepareBriefing({bool notify = true}) {
    _memorizeTimer?.cancel();
    _detectTimer?.cancel();
    _autoAdvanceTimer?.cancel();

    void applyValues() {
      _phase = GamePhase.briefing;
      _memorizeRemaining = _currentCase.memorizeSeconds;
      _detectRemaining = _currentCase.detectSeconds;
      _wrongObjectHits = 0;
      _backgroundMisses = 0;
      _falseClueHits = 0;
      _mistakeFlash = false;
      _detectStartedAt = null;
      _failureReason = null;
      _foundObjectIds.clear();
    }

    if (notify) {
      setState(applyValues);
    } else {
      applyValues();
    }
  }

  void _startMemorizePhase() {
    _memorizeTimer?.cancel();
    _detectTimer?.cancel();
    _autoAdvanceTimer?.cancel();

    setState(() {
      _phase = GamePhase.memorize;
      _memorizeRemaining = _currentCase.memorizeSeconds;
      _detectRemaining = _currentCase.detectSeconds;
      _wrongObjectHits = 0;
      _backgroundMisses = 0;
      _falseClueHits = 0;
      _mistakeFlash = false;
      _detectStartedAt = null;
      _failureReason = null;
      _foundObjectIds.clear();
    });

    _memorizeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_memorizeRemaining <= 1) {
        timer.cancel();
        _startBlackoutPhase();
        return;
      }

      setState(() {
        _memorizeRemaining -= 1;
      });
    });
  }

  void _startBlackoutPhase() {
    setState(() {
      _phase = GamePhase.blackout;
    });

    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) {
        return;
      }

      _startDetectPhase();
    });
  }

  void _startDetectPhase() {
    _detectTimer?.cancel();

    setState(() {
      _phase = GamePhase.detect;
      _detectRemaining = _currentCase.detectSeconds;
      _detectStartedAt = DateTime.now();
    });

    _detectTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_detectRemaining <= 1) {
        timer.cancel();
        _finishCase(
          failureReason: 'Süre bitti. Aynı vakayı temiz bir turla tekrar et.',
        );
        return;
      }

      setState(() {
        _detectRemaining -= 1;
      });
    });
  }

  void _handleObjectTap(String objectId) {
    if (_phase != GamePhase.detect) {
      return;
    }

    if (_currentCase.changedObjectIds.contains(objectId)) {
      if (_foundObjectIds.add(objectId)) {
        setState(() {});
      }

      if (_solvedCase) {
        _finishCase();
      }

      return;
    }

    setState(() {
      _wrongObjectHits += 1;
    });
    _triggerMistakeFlash();
    _finishCase(
      failureReason: 'Yanlış nesneye dokundun. Vaka sıfır hatayla geçilmeli.',
    );
  }

  void _handleBackgroundTap() {
    if (_phase != GamePhase.detect) {
      return;
    }

    setState(() {
      _backgroundMisses += 1;
    });
    _triggerMistakeFlash();
    _finishCase(failureReason: 'Boş alana dokundun. Bu vaka tekrar oynanacak.');
  }

  void _handleFalseClueTap(String clueId) {
    if (_phase != GamePhase.detect) {
      return;
    }

    setState(() {
      _falseClueHits += 1;
    });
    _triggerMistakeFlash();
    _finishCase(
      failureReason:
          'Sahte ipucuna kandın. Aynı vakayı baştan çözmen gerekiyor.',
    );
  }

  void _triggerMistakeFlash() {
    setState(() {
      _mistakeFlash = true;
    });

    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (!mounted) {
        return;
      }

      setState(() {
        _mistakeFlash = false;
      });
    });
  }

  void _finishCase({String? failureReason}) {
    _memorizeTimer?.cancel();
    _detectTimer?.cancel();
    _autoAdvanceTimer?.cancel();

    if (_perfectClear) {
      _ensureCasesAvailable(_currentCaseIndex + 1);
    }

    setState(() {
      _phase = GamePhase.result;
      _failureReason = failureReason;
    });

    if (_perfectClear) {
      _autoAdvanceTimer = Timer(const Duration(seconds: 2), _goToNextCase);
    }
  }

  void _replayCurrentCase() {
    _prepareBriefing();
    _startMemorizePhase();
  }

  void _goToNextCase() {
    _ensureCasesAvailable(_currentCaseIndex + 1);
    _currentCaseIndex = _nextCaseIndex;
    _ensureCasesAvailable(_currentCaseIndex + 2);
    _prepareBriefing();
    _startMemorizePhase();
  }

  int get _score {
    final correctScore = _foundObjectIds.length * 120;
    final speedBonus = _detectRemaining * 8;
    final clearBonus = _perfectClear ? 240 : 0;
    final penalty =
        (_wrongObjectHits * 35) +
        (_backgroundMisses * 15) +
        (_falseClueHits * 45);

    return math.max(0, correctScore + speedBonus + clearBonus - penalty);
  }

  int _metricScore({
    required int base,
    required int bonus,
    required int penalty,
  }) {
    return math.max(0, math.min(100, base + bonus - penalty));
  }

  int get _observationScore => _metricScore(
    base: 32,
    bonus: _foundObjectIds.length * 20,
    penalty: _backgroundMisses * 6,
  );

  int get _memoryScore => _metricScore(
    base: 28,
    bonus: _foundObjectIds.length * 22,
    penalty: _wrongObjectHits * 10,
  );

  int get _focusScore => _metricScore(
    base: 36,
    bonus: _currentCase.changes.length * 8,
    penalty: _falseClueHits * 14,
  );

  int get _speedScore {
    final solvedEarly = _detectStartedAt == null
        ? 0
        : _currentCase.detectSeconds - _detectRemaining;

    return _metricScore(
      base: 30,
      bonus: _detectRemaining * 3,
      penalty: solvedEarly,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF08101A),
              AppTheme.background,
              const Color(0xFF0B1A27),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Header(
                      phase: _phase,
                      detectiveCase: _currentCase,
                      countdown: _phase == GamePhase.memorize
                          ? _memorizeRemaining
                          : _detectRemaining,
                      foundCount: _foundObjectIds.length,
                      caseProgress: '${_currentCaseIndex + 1}. vaka',
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: switch (_phase) {
                          GamePhase.briefing => _BriefingPanel(
                            detectiveCase: _currentCase,
                            onStart: _startMemorizePhase,
                          ),
                          GamePhase.result => _ResultPanel(
                            detectiveCase: _currentCase,
                            foundObjectIds: _foundObjectIds,
                            score: _score,
                            observationScore: _observationScore,
                            memoryScore: _memoryScore,
                            focusScore: _focusScore,
                            speedScore: _speedScore,
                            totalMistakes: _totalMistakes,
                            success: _perfectClear,
                            failureReason: _failureReason,
                            nextCaseTitle: _nextCase.title,
                            onPrimaryAction: _perfectClear
                                ? _goToNextCase
                                : _replayCurrentCase,
                          ),
                          _ => _GameplayPanel(
                            detectiveCase: _currentCase,
                            phase: _phase,
                            foundObjectIds: _foundObjectIds,
                            onObjectTap: _handleObjectTap,
                            onBackgroundTap: _handleBackgroundTap,
                            onFalseClueTap: _handleFalseClueTap,
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
              IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _mistakeFlash ? 1 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: Container(
                    color: AppTheme.danger.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.phase,
    required this.detectiveCase,
    required this.countdown,
    required this.foundCount,
    required this.caseProgress,
  });

  final GamePhase phase;
  final DetectiveCase detectiveCase;
  final int countdown;
  final int foundCount;
  final String caseProgress;

  @override
  Widget build(BuildContext context) {
    final phaseLabel = switch (phase) {
      GamePhase.briefing => 'Hazırlık',
      GamePhase.memorize => 'İnceleme',
      GamePhase.blackout => 'Kararma',
      GamePhase.detect => 'Tespit',
      GamePhase.result => 'Analiz',
    };

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detectiveCase.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                detectiveCase.location,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Vaka serisi $caseProgress',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.primary.withValues(alpha: 0.86),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                phaseLabel,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppTheme.primary),
              ),
              const SizedBox(height: 2),
              Text(
                phase == GamePhase.detect || phase == GamePhase.memorize
                    ? '00:${countdown.toString().padLeft(2, '0')}'
                    : '$foundCount/${detectiveCase.changes.length}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BriefingPanel extends StatelessWidget {
  const _BriefingPanel({required this.detectiveCase, required this.onStart});

  final DetectiveCase detectiveCase;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey<String>('briefing'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Chip(
                  label: Text(
                    '${detectiveCase.changes.length} gerçek değişiklik',
                  ),
                ),
                Chip(
                  label: Text('${detectiveCase.falseClues.length} sahte ipucu'),
                ),
                Chip(
                  label: Text('${detectiveCase.detectSeconds} saniye tespit'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Sahne sadece kısa bir süre görünecek. Her şeyi ezberlemeye çalışma; önce sehpa hattını, sonra duvarı, en son zemini tara.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                detectiveCase.focusHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStart,
                child: const Text('İncelemeyi Başlat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameplayPanel extends StatelessWidget {
  const _GameplayPanel({
    required this.detectiveCase,
    required this.phase,
    required this.foundObjectIds,
    required this.onObjectTap,
    required this.onBackgroundTap,
    required this.onFalseClueTap,
  });

  final DetectiveCase detectiveCase;
  final GamePhase phase;
  final Set<String> foundObjectIds;
  final ValueChanged<String> onObjectTap;
  final VoidCallback onBackgroundTap;
  final ValueChanged<String> onFalseClueTap;

  @override
  Widget build(BuildContext context) {
    final isDetect = phase == GamePhase.detect;
    final isBlackout = phase == GamePhase.blackout;

    return Column(
      key: ValueKey<String>('play-${phase.name}'),
      children: [
        Expanded(
          child: Stack(
            children: [
              SceneCanvas(
                sceneId: detectiveCase.id,
                objects: isDetect
                    ? detectiveCase.alteredScene
                    : detectiveCase.initialScene,
                selectedObjectIds: foundObjectIds,
                falseClues: isDetect ? detectiveCase.falseClues : const [],
                interactive: isDetect,
                showReferenceLabels: !isDetect,
                onObjectTap: onObjectTap,
                onBackgroundTap: onBackgroundTap,
                onFalseClueTap: onFalseClueTap,
              ),
              if (isBlackout)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.84),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.blur_on_rounded,
                            color: AppTheme.primary,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gerçeklik kaydı güncelleniyor',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: _HudMetric(
                    label: isDetect ? 'Bulunan' : 'Hedef',
                    value: isDetect
                        ? '${foundObjectIds.length}/${detectiveCase.changes.length}'
                        : '${detectiveCase.changes.length} fark',
                  ),
                ),
                Expanded(
                  child: _HudMetric(
                    label: 'Odak',
                    value: isDetect
                        ? 'Sahte ipuçlarını ele'
                        : detectiveCase.focusHint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HudMetric extends StatelessWidget {
  const _HudMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.54),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.detectiveCase,
    required this.foundObjectIds,
    required this.score,
    required this.observationScore,
    required this.memoryScore,
    required this.focusScore,
    required this.speedScore,
    required this.totalMistakes,
    required this.success,
    required this.failureReason,
    required this.nextCaseTitle,
    required this.onPrimaryAction,
  });

  final DetectiveCase detectiveCase;
  final Set<String> foundObjectIds;
  final int score;
  final int observationScore;
  final int memoryScore;
  final int focusScore;
  final int speedScore;
  final int totalMistakes;
  final bool success;
  final String? failureReason;
  final String nextCaseTitle;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey<String>('result'),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$score puan',
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontSize: 34),
            ),
            const SizedBox(height: 6),
            Text(
              '${foundObjectIds.length}/${detectiveCase.changes.length} değişiklik ayıklandı • $totalMistakes hata',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: success
                    ? AppTheme.success.withValues(alpha: 0.12)
                    : AppTheme.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: success
                      ? AppTheme.success.withValues(alpha: 0.26)
                      : AppTheme.danger.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                success
                    ? 'Temiz tur tamam. 3/3 hatasiz. Simdi $nextCaseTitle aciliyor.'
                    : (failureReason ??
                          'Vaka geçilemedi. Aynı sahneyi yeniden çöz.'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ScoreBadge(label: 'Gözlem', value: observationScore),
                _ScoreBadge(label: 'Bellek', value: memoryScore),
                _ScoreBadge(label: 'Odak', value: focusScore),
                _ScoreBadge(label: 'Hız', value: speedScore),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Vaka Analizi',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: detectiveCase.changes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final change = detectiveCase.changes[index];
                  final found = foundObjectIds.contains(change.objectId);

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceMuted,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: found
                            ? AppTheme.success.withValues(alpha: 0.28)
                            : Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          found
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked,
                          color: found ? AppTheme.success : AppTheme.warning,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            change.title,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPrimaryAction,
                icon: Icon(
                  success ? Icons.arrow_forward_rounded : Icons.replay_rounded,
                ),
                label: Text(
                  success ? 'Sıradaki Vakaya Geç' : 'Vakayı Tekrar Oyna',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.58),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
