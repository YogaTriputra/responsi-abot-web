import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_providers.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlCtrl;
  late TextEditingController _keyCtrl;
  late bool _isDarkMode;
  late bool _showRawJson;
  late bool _saveHistory;
  bool _obscureApiKey = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<ChatProvider>();
    _urlCtrl = TextEditingController(text: p.baseUrl);
    _keyCtrl = TextEditingController(text: p.apiKey);
    _isDarkMode = p.isDarkMode;
    _showRawJson = p.showRawJson;
    _saveHistory = p.saveHistory;
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await context.read<ChatProvider>().saveSettings(
      baseUrl: _urlCtrl.text,
      apiKey: _keyCtrl.text,
      isDarkMode: _isDarkMode,
      showRawJson: _showRawJson,
      saveHistory: _saveHistory,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Settings saved')));
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 110),
      children: [
        Text(
          'Miko Chan',
          style: AppTheme.bodySm(color: AppTheme.textSecondary(context)),
        ),
        Text(
          'Settings',
          style: AppTheme.headlineLg(color: AppTheme.textPrimary(context)),
        ),
        const SizedBox(height: 20),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: chat.testConnection,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.card(context),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Server Status',
                      style: AppTheme.titleSm(
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                    Text(
                      'abot PHP Endpoint (tap to test)',
                      style: AppTheme.bodySm(
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: chat.isConnected
                        ? AppColors.iceCyan
                        : const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    chat.isConnected ? '● Connected' : '● Disconnected',
                    style: AppTheme.labelSm(
                      color: chat.isConnected
                          ? AppColors.midnightNavy
                          : AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: TextField(
                  controller: _urlCtrl,
                  style: AppTheme.monoSm(color: AppTheme.textPrimary(context)),
                  decoration: InputDecoration(
                    labelText: 'Endpoint URL',
                    labelStyle: AppTheme.labelSm(
                      color: AppTheme.textSecondary(context),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Divider(height: 1, color: AppTheme.divider(context)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                child: TextField(
                  controller: _keyCtrl,
                  obscureText: _obscureApiKey,
                  style: AppTheme.monoSm(color: AppTheme.textPrimary(context)),
                  decoration: InputDecoration(
                    labelText: 'API Key',
                    labelStyle: AppTheme.labelSm(
                      color: AppTheme.textSecondary(context),
                    ),
                    border: InputBorder.none,
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureApiKey = !_obscureApiKey),
                      icon: Icon(
                        _obscureApiKey
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 20,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.card(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: Text(
                  'Dark Mode',
                  style: AppTheme.titleSm(color: AppTheme.textPrimary(context)),
                ),
                subtitle: Text(
                  'Gunakan tema gelap Midnight Navy',
                  style: AppTheme.bodySm(
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                value: _isDarkMode,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
                onChanged: (v) => setState(() => _isDarkMode = v),
              ),
              Divider(height: 1, color: AppTheme.divider(context)),
              SwitchListTile(
                title: Text(
                  'Raw JSON',
                  style: AppTheme.titleSm(color: AppTheme.textPrimary(context)),
                ),
                subtitle: Text(
                  'Inspect API payload in chat',
                  style: AppTheme.bodySm(
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                value: _showRawJson,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
                onChanged: (v) => setState(() => _showRawJson = v),
              ),
              Divider(height: 1, color: AppTheme.divider(context)),
              SwitchListTile(
                title: Text(
                  'Save History',
                  style: AppTheme.titleSm(color: AppTheme.textPrimary(context)),
                ),
                subtitle: Text(
                  'Keep recent conversations on device',
                  style: AppTheme.bodySm(
                    color: AppTheme.textSecondary(context),
                  ),
                ),
                value: _saveHistory,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primary,
                onChanged: (v) => setState(() => _saveHistory = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Text(
              _isSaving ? 'Saving...' : 'Save',
              style: AppTheme.titleSm(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
