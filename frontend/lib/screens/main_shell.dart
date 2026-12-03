import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_providers.dart';
import '../widgets/floating_nav_bar.dart';
import 'chat_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _openChatWithPrompt(String prompt) {
    setState(() => _index = 1);
    context.read<ChatProvider>().sendMessage(prompt);
  }

  @override
  Widget build(BuildContext context) {
    if (_index == 1) {
      return ChatScreen(onBack: () => setState(() => _index = 0));
    }

    final pages = [
      HomeScreen(
        onOpenChat: () => setState(() => _index = 1),
        onQuickPrompt: _openChatWithPrompt,
      ),
      const SizedBox.shrink(),
      HistoryScreen(onOpenChat: () => setState(() => _index = 1)),
      const SettingsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: SafeArea(bottom: false, child: pages[_index]),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
