import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// عربي أولًا (قرار المنتج). يُحفظ اختيار المستخدم لاحقًا مع الإعدادات.
final localeProvider = StateProvider<Locale>((ref) => const Locale('ar'));
