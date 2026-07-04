import 'dart:ui';
import 'package:uuid/uuid.dart';

class Layer {
  final String id;
  String imagePath;
  Offset position;
  double scale;
  double rotation;
  int zIndex;

  // 裁剪相关
  Rect? cropRect;
  bool hasCrop = false;

  // 文字相关（如果是文字图层）
  String? text;
  Color? textColor;
  double? textSize;
  bool get isTextLayer => text != null;

  Layer({
    String? id,
    required this.imagePath,
    Offset? position,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.zIndex = 0,
    this.cropRect,
    this.hasCrop = false,
    this.text,
    this.textColor,
    this.textSize,
  })  : id = id ?? const Uuid().v4(),
        position = position ?? const Offset(200, 300);
}