import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// The rounded "pill" shape used by every text field.
///
/// Why not Flutter's OutlineInputBorder? With an outline border, the
/// floating label jumps up onto the border line, which looks broken on a
/// fully rounded field. This border says "I am not an outline"
/// ([isOutline] = false), so the label floats up *inside* the field instead.
///
/// The fill color comes from the theme; this class only gives the shape and,
/// when [borderSide] is set (for example while typing), draws a thin ring.
class PillInputBorder extends InputBorder {
  const PillInputBorder({super.borderSide = BorderSide.none, this.radius = 30});

  /// Corner radius. 30 on a ~60 px tall field = a full pill.
  final double radius;

  RRect _shape(Rect rect) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  bool get isOutline => false;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  PillInputBorder copyWith({BorderSide? borderSide}) => PillInputBorder(
    borderSide: borderSide ?? this.borderSide,
    radius: radius,
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_shape(rect).deflate(borderSide.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_shape(rect));

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none || borderSide.width == 0) return;
    canvas.drawRRect(
      _shape(rect).deflate(borderSide.width / 2),
      borderSide.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) =>
      PillInputBorder(borderSide: borderSide.scale(t), radius: radius * t);

  // lerpFrom / lerpTo: lets the ring fade in smoothly when a field is
  // tapped, instead of appearing all at once.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is PillInputBorder) {
      return PillInputBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        radius: lerpDouble(a.radius, radius, t)!,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is PillInputBorder) {
      return PillInputBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        radius: lerpDouble(radius, b.radius, t)!,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is PillInputBorder &&
      other.borderSide == borderSide &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(borderSide, radius);
}
