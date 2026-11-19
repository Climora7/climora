import 'package:data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ClimoraClient.initialize();
  runApp(const ProviderScope(child: StaffApp()));
}
