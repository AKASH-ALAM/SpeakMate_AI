import 'package:flutter/material.dart';
import 'package:speakmate_ai/app/router/app_shell.dart';
import 'package:speakmate_ai/app/theme/app_theme.dart';

class SpeakMateApp extends StatelessWidget {
  const SpeakMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpeakMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const AppShell(),
    );
  }
}
