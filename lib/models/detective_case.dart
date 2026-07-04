import 'package:flutter/material.dart';

enum GamePhase { briefing, memorize, blackout, detect, result }

enum SceneObjectKind { rug, sofa, table, cup, clock, lamp, plant, bookshelf }

enum ChangeKind { moved, recolored, valueChanged }

class SceneObject {
  const SceneObject({
    required this.id,
    required this.label,
    required this.kind,
    required this.alignment,
    required this.size,
    required this.color,
    this.rotation = 0,
    this.value,
    this.interactive = true,
    this.zIndex = 0,
  });

  final String id;
  final String label;
  final SceneObjectKind kind;
  final Alignment alignment;
  final Size size;
  final Color color;
  final double rotation;
  final String? value;
  final bool interactive;
  final int zIndex;

  SceneObject copyWith({
    Alignment? alignment,
    Size? size,
    Color? color,
    double? rotation,
    String? value,
    bool? interactive,
    int? zIndex,
  }) {
    return SceneObject(
      id: id,
      label: label,
      kind: kind,
      alignment: alignment ?? this.alignment,
      size: size ?? this.size,
      color: color ?? this.color,
      rotation: rotation ?? this.rotation,
      value: value ?? this.value,
      interactive: interactive ?? this.interactive,
      zIndex: zIndex ?? this.zIndex,
    );
  }
}

class SceneChange {
  const SceneChange({
    required this.objectId,
    required this.title,
    required this.kind,
  });

  final String objectId;
  final String title;
  final ChangeKind kind;
}

class FalseClue {
  const FalseClue({
    required this.id,
    required this.label,
    required this.alignment,
    required this.size,
  });

  final String id;
  final String label;
  final Alignment alignment;
  final Size size;
}

class DetectiveCase {
  const DetectiveCase({
    required this.id,
    required this.title,
    required this.location,
    required this.summary,
    required this.focusHint,
    required this.memorizeSeconds,
    required this.detectSeconds,
    required this.initialScene,
    required this.alteredScene,
    required this.changes,
    this.falseClues = const [],
  });

  final String id;
  final String title;
  final String location;
  final String summary;
  final String focusHint;
  final int memorizeSeconds;
  final int detectSeconds;
  final List<SceneObject> initialScene;
  final List<SceneObject> alteredScene;
  final List<SceneChange> changes;
  final List<FalseClue> falseClues;

  Set<String> get changedObjectIds =>
      changes.map((change) => change.objectId).toSet();
}
