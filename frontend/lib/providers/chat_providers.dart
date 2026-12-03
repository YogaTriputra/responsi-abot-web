import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat_message.dart';
import '../services/abot_api_service.dart';

class ChatProvider extends ChangeNotifier {
  final AbotApiService _apiService = AbotApiService();

  static String get defaultBaseUrl {
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8000/index.php';
    }
    return 'http://localhost:8000/index.php';
  }

  String _baseUrl = defaultBaseUrl;
  String _apiKey = 'qna-st407';
  bool _showRawJson = false;
  bool _saveHistory = true;
  bool _isTyping = false;
  bool _isConnected = false;
  int _lastHttpStatus = 0;
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  final List<ChatMessage> _messages = [];

  String get baseUrl => _baseUrl;
  String get apiKey => _apiKey;
  bool get showRawJson => _showRawJson;
  bool get saveHistory => _saveHistory;
  bool get isTyping => _isTyping;
  bool get isConnected => _isConnected;
  int get lastHttpStatus => _lastHttpStatus;
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString('base_url') ?? defaultBaseUrl;
    _apiKey = prefs.getString('api_key') ?? 'qna-st407';
    _showRawJson = prefs.getBool('show_raw_json') ?? false;
    _saveHistory = prefs.getBool('save_history') ?? true;
    _isDarkMode = prefs.getBool('dark_mode') ?? false;

    if (_saveHistory) {
      final raw = prefs.getString('chat_history');
      if (raw != null) {
        final List decoded = jsonDecode(raw);
        _messages
          ..clear()
          ..addAll(decoded.map((e) => ChatMessage.fromMap(e)));
      }
    }

    if (_messages.isEmpty) {
      _addWelcomeMessage();
    }
    notifyListeners();
    await testConnection();
  }

  void _addWelcomeMessage() {
    _messages.add(
      ChatMessage(
        id: 'welcome',
        text: 'Ohayou! Aku Miko Chan. Ada yang bisa aku bantu hari ini?',
        isUser: false,
        timestamp: _formatTimeNow(),
      ),
    );
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isTyping) return;

    _messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: trimmed,
        isUser: true,
        timestamp: _formatTimeNow(),
      ),
    );
    _isTyping = true;
    notifyListeners();

    final sw = Stopwatch()..start();
    final res = await _apiService.sendQuery(
      baseUrl: _baseUrl,
      apiKey: _apiKey,
      input: trimmed,
    );

    const minTypingMs = 550;
    final remaining = minTypingMs - sw.elapsedMilliseconds;
    if (remaining > 0) {
      await Future.delayed(Duration(milliseconds: remaining));
    }

    _isConnected = res.success;
    _lastHttpStatus = res.statusCode;

    final shortTime = res.timestamp.length >= 16
        ? res.timestamp.substring(11, 16)
        : _formatTimeNow();

    _messages.add(
      ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_bot',
        text: res.text,
        isUser: false,
        timestamp: shortTime,
        rawJson: res.rawJson,
        statusCode: res.statusCode,
        isError: !res.success,
      ),
    );

    _isTyping = false;
    await _persistHistory();
    notifyListeners();
  }

  Future<bool> testConnection() async {
    final res = await _apiService.sendQuery(
      baseUrl: _baseUrl,
      apiKey: _apiKey,
      input: 'halo',
    );
    _isConnected = res.success;
    _lastHttpStatus = res.statusCode;
    notifyListeners();
    return res.success;
  }

  Future<void> saveSettings({
    required String baseUrl,
    required String apiKey,
    required bool isDarkMode,
    required bool showRawJson,
    required bool saveHistory,
  }) async {
    _baseUrl = baseUrl.trim();
    _apiKey = apiKey.trim();
    _isDarkMode = isDarkMode;
    _showRawJson = showRawJson;
    _saveHistory = saveHistory;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('base_url', _baseUrl);
    await prefs.setString('api_key', _apiKey);
    await prefs.setBool('dark_mode', _isDarkMode);
    await prefs.setBool('show_raw_json', _showRawJson);
    await prefs.setBool('save_history', _saveHistory);

    if (!_saveHistory) {
      await prefs.remove('chat_history');
    } else {
      await _persistHistory();
    }
    notifyListeners();
    await testConnection();
  }

  void toggleRawJson() {
    _showRawJson = !_showRawJson;
    SharedPreferences.getInstance().then(
      (p) => p.setBool('show_raw_json', _showRawJson),
    );
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _messages.clear();
    _addWelcomeMessage();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chat_history');
    notifyListeners();
  }

  Future<void> _persistHistory() async {
    if (!_saveHistory) return;
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_messages.map((m) => m.toMap()).toList());
    await prefs.setString('chat_history', encoded);
  }

  String _formatTimeNow() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void toggleDarkMode([bool? value]) {
    _isDarkMode = value ?? !_isDarkMode;
    SharedPreferences.getInstance().then(
      (p) => p.setBool('dark_mode', _isDarkMode),
    );
    notifyListeners();
  }
}
