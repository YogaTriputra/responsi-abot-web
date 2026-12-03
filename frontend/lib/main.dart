import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/chat_providers.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ChatProvider()..init(),
      child: const MikoChanApp(),
    ),
  );
}

class MikoChanApp extends StatelessWidget {
  const MikoChanApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ChatProvider>().isDarkMode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Miko Chan — abot',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const MainShell(),
    );
  }
}
