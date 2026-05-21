import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spend_arc/app.dart';
import 'package:spend_arc/core/di/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize all dependencies
  await initDependencies();

  runApp(const SpendArcApp());
}
