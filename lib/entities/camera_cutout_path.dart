import 'dart:ui';

import 'serialization.dart';

enum CameraCutoutPathOperation {
  moveTo,
  lineTo,
  quadraticBezierTo,
  cubicTo,
  close,
}

class CameraCutoutPathCommand {
  CameraCutoutPathCommand({
    required this.operation,
    Iterable<Offset> points = const <Offset>[],
  }) : points = List<Offset>.unmodifiable(points) {
    if (this.points.length != operation.pointCount) {
      throw ArgumentError.value(
        this.points,
        'points',
        '${operation.name} requires ${operation.pointCount} points.',
      );
    }
  }

  factory CameraCutoutPathCommand.fromMap(Object? value) {
    final Map<String, Object?> map = readMap(value);
    final CameraCutoutPathOperation operation = CameraCutoutPathOperation.values
        .firstWhere(
          (CameraCutoutPathOperation item) => item.name == map['operation'],
          orElse: () => throw FormatException(
            'Unknown path operation: ${map['operation']}',
          ),
        );
    final List<Object?> coordinates = readList(
      map['points'] ?? const <Object?>[],
    );
    if (coordinates.length.isOdd) {
      throw const FormatException('Path coordinates must contain x/y pairs.');
    }
    final List<Offset> points = <Offset>[
      for (int index = 0; index < coordinates.length; index += 2)
        Offset(
          readDouble(coordinates[index]),
          readDouble(coordinates[index + 1]),
        ),
    ];
    return CameraCutoutPathCommand(operation: operation, points: points);
  }

  final CameraCutoutPathOperation operation;
  final List<Offset> points;

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'operation': operation.name,
      'points': <double>[
        for (final Offset point in points) ...<double>[point.dx, point.dy],
      ],
    };
  }

  void addTo(Path path) {
    switch (operation) {
      case CameraCutoutPathOperation.moveTo:
        path.moveTo(points[0].dx, points[0].dy);
      case CameraCutoutPathOperation.lineTo:
        path.lineTo(points[0].dx, points[0].dy);
      case CameraCutoutPathOperation.quadraticBezierTo:
        path.quadraticBezierTo(
          points[0].dx,
          points[0].dy,
          points[1].dx,
          points[1].dy,
        );
      case CameraCutoutPathOperation.cubicTo:
        path.cubicTo(
          points[0].dx,
          points[0].dy,
          points[1].dx,
          points[1].dy,
          points[2].dx,
          points[2].dy,
        );
      case CameraCutoutPathOperation.close:
        path.close();
    }
  }
}

extension on CameraCutoutPathOperation {
  int get pointCount {
    switch (this) {
      case CameraCutoutPathOperation.moveTo:
      case CameraCutoutPathOperation.lineTo:
        return 1;
      case CameraCutoutPathOperation.quadraticBezierTo:
        return 2;
      case CameraCutoutPathOperation.cubicTo:
        return 3;
      case CameraCutoutPathOperation.close:
        return 0;
    }
  }
}

/// The outline of a camera cutout as a list of drawing commands.
class CameraCutoutPath {
  CameraCutoutPath(Iterable<CameraCutoutPathCommand> commands)
    : commands = List<CameraCutoutPathCommand>.unmodifiable(commands);

  factory CameraCutoutPath.fromMap(Object? value) {
    return CameraCutoutPath(
      readList(value).map(CameraCutoutPathCommand.fromMap),
    );
  }

  /// The drawing commands in order. The list is unmodifiable.
  final List<CameraCutoutPathCommand> commands;

  bool get isEmpty => commands.isEmpty;

  /// Converts the commands to a `dart:ui` [Path] in logical pixels, relative to
  /// the application window.
  Path toPath() {
    final Path path = Path();
    for (final CameraCutoutPathCommand command in commands) {
      command.addTo(path);
    }
    return path;
  }

  List<Map<String, Object?>> toMap() {
    return commands
        .map((CameraCutoutPathCommand item) => item.toMap())
        .toList();
  }
}
