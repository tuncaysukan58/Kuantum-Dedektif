import 'dart:math';

import 'package:flutter/material.dart';

import '../models/detective_case.dart';

final class DemoCases {
  static final List<DetectiveCase> all = List<DetectiveCase>.generate(
    5,
    generate,
  );

  static DetectiveCase generate(int index) {
    final profile = _profiles[index % _profiles.length];
    final random = Random(17041 + (index * 7919));
    final difficultyStep = index ~/ _profiles.length;
    final memorizeSeconds = max(3, 5 - min(difficultyStep ~/ 3, 2)).toInt();
    final detectSeconds = max(11, 18 - min(difficultyStep, 5)).toInt();

    final sofaX = -0.56 + (random.nextDouble() * 0.18);
    final sofaY = 0.12 + (random.nextDouble() * 0.05);
    final tableX = 0.04 + (random.nextDouble() * 0.34);
    final tableY = 0.22 + (random.nextDouble() * 0.05);
    final cupX = tableX + (random.nextBool() ? -0.06 : 0.07);
    final cupY = tableY - 0.11 + (random.nextDouble() * 0.03);
    final rugX = -0.06 + (random.nextDouble() * 0.12);
    final rugY = 0.73 + (random.nextDouble() * 0.03);
    final plantX = -0.08 + (random.nextDouble() * 0.52);
    final plantY = 0.24 + (random.nextDouble() * 0.05);
    final clockX = 0.58 + (random.nextDouble() * 0.16);
    final clockY = -0.42 + (random.nextDouble() * 0.06);
    final lampX = -0.84 + (random.nextDouble() * 0.06);
    final shelfX = 0.78 + (random.nextDouble() * 0.06);
    final hour = ((index * 3) % 12) + 1;

    final initialScene = <SceneObject>[
      SceneObject(
        id: 'rug',
        label: profile.rugLabel,
        kind: SceneObjectKind.rug,
        alignment: Alignment(rugX, rugY),
        size: const Size(0.62, 0.17),
        color: profile.rugColor,
        rotation: -0.04 + (random.nextDouble() * 0.06),
        zIndex: 0,
      ),
      SceneObject(
        id: 'sofa',
        label: profile.sofaLabel,
        kind: SceneObjectKind.sofa,
        alignment: Alignment(sofaX, sofaY),
        size: const Size(0.31, 0.19),
        color: profile.sofaColor,
        interactive: false,
        zIndex: 2,
      ),
      SceneObject(
        id: 'table',
        label: profile.tableLabel,
        kind: SceneObjectKind.table,
        alignment: Alignment(tableX, tableY),
        size: const Size(0.24, 0.11),
        color: profile.tableColor,
        zIndex: 3,
      ),
      SceneObject(
        id: 'cup',
        label: profile.cupLabel,
        kind: SceneObjectKind.cup,
        alignment: Alignment(cupX, cupY),
        size: const Size(0.08, 0.08),
        color: profile.cupColor,
        zIndex: 5,
      ),
      SceneObject(
        id: 'clock',
        label: profile.clockLabel,
        kind: SceneObjectKind.clock,
        alignment: Alignment(clockX, clockY),
        size: const Size(0.13, 0.13),
        color: profile.clockColor,
        value: hour.toString().padLeft(2, '0'),
        zIndex: 4,
      ),
      SceneObject(
        id: 'lamp',
        label: profile.lampLabel,
        kind: SceneObjectKind.lamp,
        alignment: Alignment(lampX, -0.02),
        size: const Size(0.13, 0.4),
        color: profile.lampColor,
        interactive: false,
        zIndex: 1,
      ),
      SceneObject(
        id: 'bookshelf',
        label: profile.shelfLabel,
        kind: SceneObjectKind.bookshelf,
        alignment: Alignment(shelfX, 0.12),
        size: const Size(0.15, 0.35),
        color: profile.shelfColor,
        interactive: false,
        zIndex: 1,
      ),
      SceneObject(
        id: 'plant',
        label: profile.plantLabel,
        kind: SceneObjectKind.plant,
        alignment: Alignment(plantX, plantY),
        size: const Size(0.12, 0.17),
        color: profile.plantColor,
        zIndex: 4,
      ),
    ];

    final movedCandidates = ['rug', 'cup', 'plant', 'table'];
    final recolorCandidates = ['cup', 'table', 'rug', 'plant'];
    final movedId = movedCandidates[index % movedCandidates.length];
    final recolorId =
        recolorCandidates[(index +
                1 +
                random.nextInt(recolorCandidates.length)) %
            recolorCandidates.length];
    final safeRecolorId = recolorId == movedId ? 'cup' : recolorId;

    final alteredScene = initialScene.map((object) {
      if (object.id == movedId) {
        return object.copyWith(
          alignment: _movedAlignment(object),
          rotation: object.kind == SceneObjectKind.rug
              ? object.rotation + 0.08
              : object.rotation,
        );
      }

      if (object.id == safeRecolorId) {
        return object.copyWith(
          color: _shiftColor(object.color, profile.accentColor),
        );
      }

      if (object.id == 'clock') {
        return object.copyWith(
          value: ((hour % 12) + 1).toString().padLeft(2, '0'),
        );
      }

      return object;
    }).toList();

    final changes = <SceneChange>[
      SceneChange(
        objectId: movedId,
        title: '${_labelFor(initialScene, movedId)} yer değiştirdi.',
        kind: ChangeKind.moved,
      ),
      SceneChange(
        objectId: safeRecolorId,
        title: '${_labelFor(initialScene, safeRecolorId)} tonu değişti.',
        kind: ChangeKind.recolored,
      ),
      SceneChange(
        objectId: 'clock',
        title: '${profile.clockLabel} bir kademe ileri alındı.',
        kind: ChangeKind.valueChanged,
      ),
    ];

    final falseClues = <FalseClue>[
      FalseClue(
        id: 'glare-$index',
        label: 'Parlama',
        alignment: Alignment(0.65 + (random.nextDouble() * 0.18), -0.22),
        size: const Size(0.18, 0.1),
      ),
      FalseClue(
        id: 'shadow-$index',
        label: 'Gölge',
        alignment: Alignment(-0.78 + (random.nextDouble() * 0.12), -0.18),
        size: const Size(0.16, 0.09),
      ),
    ];

    return DetectiveCase(
      id: '${profile.slug}-${index + 1}',
      title: 'Vaka ${index + 1}: ${profile.title}',
      location: profile.locations[index % profile.locations.length],
      summary: profile.summaries[index % profile.summaries.length],
      focusHint: profile.focusHints[index % profile.focusHints.length],
      memorizeSeconds: memorizeSeconds,
      detectSeconds: detectSeconds,
      initialScene: initialScene,
      alteredScene: alteredScene,
      changes: changes,
      falseClues: falseClues,
    );
  }

  static Alignment _movedAlignment(SceneObject object) {
    return switch (object.id) {
      'rug' => Alignment(object.alignment.x + 0.12, object.alignment.y + 0.02),
      'cup' => Alignment(object.alignment.x + 0.12, object.alignment.y + 0.01),
      'plant' => Alignment(
        object.alignment.x + 0.16,
        object.alignment.y + 0.03,
      ),
      'table' => Alignment(
        object.alignment.x + 0.12,
        object.alignment.y + 0.03,
      ),
      _ => object.alignment,
    };
  }

  static String _labelFor(List<SceneObject> objects, String id) {
    return objects.firstWhere((object) => object.id == id).label;
  }

  static Color _shiftColor(Color source, Color accent) {
    return Color.lerp(source, accent, 0.55)!;
  }

  static const List<_ThemeProfile> _profiles = [
    _ThemeProfile(
      slug: 'salon',
      title: 'Sessiz Salon',
      locations: [
        'Eski Şehir / 3. Kat Daire',
        'Batı Blok / Sessiz Oturma Odası',
      ],
      summaries: [
        'Salon kısa süre açık kalacak. Önce ana kütleyi ezberle, sonra küçük kaymaları ayıkla.',
        'Bu salonda sıcak ve soğuk tonlar birlikte. Önce sehpa hattını, sonra üst duvarı tara.',
      ],
      focusHints: [
        'Önce sehpa, sonra saat, en son zemindeki hizalamayı kontrol et.',
        'Bardağın tonu ile halının eksenini birlikte kilitle.',
      ],
      rugLabel: 'Halı',
      sofaLabel: 'Koltuk',
      tableLabel: 'Sehpa',
      cupLabel: 'Bardak',
      clockLabel: 'Duvar saati',
      lampLabel: 'Ayak lambası',
      shelfLabel: 'Kitaplık',
      plantLabel: 'Salon bitkisi',
      rugColor: Color(0xFF416F86),
      sofaColor: Color(0xFF6A7084),
      tableColor: Color(0xFF75533F),
      cupColor: Color(0xFF7ADFFF),
      clockColor: Color(0xFFEAF4FF),
      lampColor: Color(0xFFFFE1A4),
      shelfColor: Color(0xFF324C5F),
      plantColor: Color(0xFF67CC97),
      accentColor: Color(0xFFFF7B95),
    ),
    _ThemeProfile(
      slug: 'gece-ofisi',
      title: 'Gece Ofisi',
      locations: [
        'Merkez Plaza / 11. Kat',
        'Kuzey Ofis Kulesi / Sessiz Toplantı Alanı',
      ],
      summaries: [
        'Ofis daha sert. Masa hattı ile pencere ritmini birlikte tutman gerekiyor.',
        'Soğuk tonlu ofiste en zor kısım küçük nesne yer kaymaları.',
      ],
      focusHints: [
        'Kupayı kilitle, sonra saati tara, en son saksının pozisyonunu kontrol et.',
        'Önce masa üstü, sonra sağ pencere, sonra orta zemin.',
      ],
      rugLabel: 'Zemin pedi',
      sofaLabel: 'Bekleme bankı',
      tableLabel: 'Çalışma masası',
      cupLabel: 'Kupa',
      clockLabel: 'Ofis saati',
      lampLabel: 'Sarkıt ışık',
      shelfLabel: 'Arşiv dolabı',
      plantLabel: 'Saksı',
      rugColor: Color(0xFF355D74),
      sofaColor: Color(0xFF52647A),
      tableColor: Color(0xFF6A4F3D),
      cupColor: Color(0xFF86E4FF),
      clockColor: Color(0xFFE7F0FF),
      lampColor: Color(0xFFFFD991),
      shelfColor: Color(0xFF27465A),
      plantColor: Color(0xFF56C694),
      accentColor: Color(0xFFFF8A68),
    ),
    _ThemeProfile(
      slug: 'arsiv',
      title: 'Arşiv Odası',
      locations: [
        'Kuzey Blok / Kilitli Kayıt Bölümü',
        'Arşiv Kanadı / 2B Deposu',
      ],
      summaries: [
        'Düşük kontrastlı arşiv odasında küçük ton farkları asıl tuzak.',
        'Bu odada zemin ve masa tonları birbirine yakın; hızlı karar baskısı daha yüksek.',
      ],
      focusHints: [
        'Önce masa, sonra bardak tonu, en son alt zemindeki açı kırılmasını ara.',
        'Orta hatta odaklan, köşedeki nesneleri ikinci turda tara.',
      ],
      rugLabel: 'Taban halısı',
      sofaLabel: 'Bekleme koltuğu',
      tableLabel: 'Kanıt masası',
      cupLabel: 'Mühür kabı',
      clockLabel: 'Kayıt saati',
      lampLabel: 'Arşiv ışığı',
      shelfLabel: 'Dosya rafı',
      plantLabel: 'Köşe bitkisi',
      rugColor: Color(0xFF48697B),
      sofaColor: Color(0xFF646879),
      tableColor: Color(0xFF755543),
      cupColor: Color(0xFF82EDC9),
      clockColor: Color(0xFFF4F6FF),
      lampColor: Color(0xFFFFE4AA),
      shelfColor: Color(0xFF334B5F),
      plantColor: Color(0xFF60CA96),
      accentColor: Color(0xFFFF89A3),
    ),
    _ThemeProfile(
      slug: 'otel',
      title: 'Otel Süiti',
      locations: ['Panorama Otel / 18. Kat', 'Şehir Oteli / Köşe Süit'],
      summaries: [
        'Sıcak tonlu odada değişiklikler daha sinsi; ahşap ve kumaş tonlarını ayırt et.',
        'Lüks süitte küçük renk sapmaları bile delil olabilir.',
      ],
      focusHints: [
        'Komodini, saat halkasını ve halı eksenini beraber takip et.',
        'Önce sağ blok, sonra alt zemin, en son merkezdeki küçük obje.',
      ],
      rugLabel: 'Halı',
      sofaLabel: 'Berjer',
      tableLabel: 'Komodin',
      cupLabel: 'Kupa',
      clockLabel: 'Süit saati',
      lampLabel: 'Başucu lambası',
      shelfLabel: 'Valiz rafı',
      plantLabel: 'Palmiye',
      rugColor: Color(0xFF93614B),
      sofaColor: Color(0xFF847267),
      tableColor: Color(0xFFA87552),
      cupColor: Color(0xFFFFD9AB),
      clockColor: Color(0xFFFFF3E6),
      lampColor: Color(0xFFFFD087),
      shelfColor: Color(0xFF554032),
      plantColor: Color(0xFF79C393),
      accentColor: Color(0xFFC97D53),
    ),
    _ThemeProfile(
      slug: 'laboratuvar',
      title: 'Soğuk Laboratuvar',
      locations: ['Araştırma Birimi / Eksi 2', 'Soğuk Hat / Numune Bölümü'],
      summaries: [
        'Kontrast yüksek ama düzen mekanik. Küçük renk sıçramaları ve hizalama kaymaları öne çıkıyor.',
        'Laboratuvar odası net görünür ama hareketler çok küçük olur; acele yanlış yaptırır.',
      ],
      focusHints: [
        'Numune masasını, kabın tonunu ve panel saatini sırayla tara.',
        'Önce sağ üst gösterge, sonra merkez obje, en son zemindeki dengeyi kontrol et.',
      ],
      rugLabel: 'Zemin pedi',
      sofaLabel: 'Bekleme bankı',
      tableLabel: 'Numune masası',
      cupLabel: 'Numune kabı',
      clockLabel: 'Panel saati',
      lampLabel: 'Işık kolonu',
      shelfLabel: 'Soğuk raf',
      plantLabel: 'Yeşil numune',
      rugColor: Color(0xFF2F7074),
      sofaColor: Color(0xFF64788A),
      tableColor: Color(0xFF4D8A95),
      cupColor: Color(0xFF88FFF1),
      clockColor: Color(0xFFE9FFFF),
      lampColor: Color(0xFF94FFF1),
      shelfColor: Color(0xFF2E5057),
      plantColor: Color(0xFF91FFC3),
      accentColor: Color(0xFFFF7FB0),
    ),
  ];
}

class _ThemeProfile {
  const _ThemeProfile({
    required this.slug,
    required this.title,
    required this.locations,
    required this.summaries,
    required this.focusHints,
    required this.rugLabel,
    required this.sofaLabel,
    required this.tableLabel,
    required this.cupLabel,
    required this.clockLabel,
    required this.lampLabel,
    required this.shelfLabel,
    required this.plantLabel,
    required this.rugColor,
    required this.sofaColor,
    required this.tableColor,
    required this.cupColor,
    required this.clockColor,
    required this.lampColor,
    required this.shelfColor,
    required this.plantColor,
    required this.accentColor,
  });

  final String slug;
  final String title;
  final List<String> locations;
  final List<String> summaries;
  final List<String> focusHints;
  final String rugLabel;
  final String sofaLabel;
  final String tableLabel;
  final String cupLabel;
  final String clockLabel;
  final String lampLabel;
  final String shelfLabel;
  final String plantLabel;
  final Color rugColor;
  final Color sofaColor;
  final Color tableColor;
  final Color cupColor;
  final Color clockColor;
  final Color lampColor;
  final Color shelfColor;
  final Color plantColor;
  final Color accentColor;
}
