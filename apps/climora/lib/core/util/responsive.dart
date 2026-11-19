import 'package:flutter/widgets.dart';

/// Breakpoints: compact <600, medium 600-839, expanded 840-1199, large >=1200.
abstract final class Breakpoints {
  static const medium = 600.0;
  static const expanded = 840.0;
  static const large = 1200.0;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isCompact => screenWidth < Breakpoints.medium;
  bool get isWide => screenWidth >= Breakpoints.expanded;
}
