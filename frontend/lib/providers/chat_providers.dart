import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat_message.dart';
import '../services/abot_api_service.dart';

enum MikoMood { idle, happy, thinking, shy }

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

  MikoMood _mood = MikoMood.idle;
  bool _isTalking = false;
  int _interactionTick = 0;
  String? _reactionHint;
  int _tapIndex = 0;
  Timer? _talkTimer;
  Timer? _moodResetTimer;

  final List<ChatMessage> _messages = [];

  String get baseUrl => _baseUrl;
  String get apiKey => _apiKey;
  bool get showRawJson => _showRawJson;
  bool get saveHistory => _saveHistory;
  bool get isTyping => _isTyping;
  bool get isConnected => _isConnected;
  int get lastHttpStatus => _lastHttpStatus;
  MikoMood get mood => _mood;
  bool get isTalking => _isTalking;
  int get interactionTick => _interactionTick;
  String? get reactionHint => _reactionHint;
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

    _talkTimer?.cancel();
    _moodResetTimer?.cancel();

    _messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: trimmed,
        isUser: true,
        timestamp: _formatTimeNow(),
      ),
    );
    _isTyping = true;
    _isTalking = false;
    _mood = MikoMood.thinking;
    _reactionHint = 'Hmm, sebentar ya...';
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
    _applyReplyAnimation(
      userText: trimmed,
      replyText: res.text,
      success: res.success,
    );
    await _persistHistory();
    notifyListeners();
  }

  void _applyReplyAnimation({
    required String userText,
    required String replyText,
    required bool success,
  }) {
    _talkTimer?.cancel();
    _moodResetTimer?.cancel();

    if (!success) {
      _isTalking = false;
      _mood = MikoMood.thinking;
      _reactionHint = 'Koneksi terputus...';
      _moodResetTimer = Timer(const Duration(seconds: 4), _resetToIdle);
      return;
    }

    final detectedMood = _detectMood(userText, replyText);
    _mood = detectedMood;
    _isTalking = true;
    _reactionHint = null;

    final talkDurationMs = (replyText.length * 32).clamp(1500, 3800);
    _talkTimer = Timer(Duration(milliseconds: talkDurationMs), () {
      _isTalking = false;
      notifyListeners();

      if (_mood != MikoMood.idle) {
        _moodResetTimer = Timer(const Duration(milliseconds: 2400), _resetToIdle);
      }
    });
  }

  MikoMood _detectMood(String userText, String replyText) {
    final combined = '${userText.toLowerCase()} ${replyText.toLowerCase()}';

    const shyKeywords = [
      'terima kasih',
      'makasih',
      'sama-sama',
      'cantik',
      'lucu',
      'imut',
      'malu',
      'suka kamu',
      'sayang',
    ];
    for (final k in shyKeywords) {
      if (combined.contains(k)) return MikoMood.shy;
    }

    const happyKeywords = [
      'ohayou',
      'halo',
      'hai',
      'senang',
      'baik',
      'panen',
      'subur',
      'semangat',
      'favorit',
      'sup jamur',
      'stroberi',
      'tomat',
      'dadah',
      'sampai jumpa',
      'hebat',
    ];
    for (final k in happyKeywords) {
      if (combined.contains(k)) return MikoMood.happy;
    }

    return MikoMood.idle;
  }

  void triggerTapReaction() {
    if (_isTyping) return;
    _talkTimer?.cancel();
    _moodResetTimer?.cancel();

    const reactions = [
      (MikoMood.happy, 'Ohayou! ✨'),
      (MikoMood.happy, 'Yuk bahas kebun! 🌱'),
      (MikoMood.shy, 'Ehh, jangan dicolek~'),
      (MikoMood.happy, 'Jamurnya lagi subur! 🍄'),
    ];
    final picked = reactions[_tapIndex % reactions.length];
    _tapIndex++;

    _isTalking = false;
    _mood = picked.$1;
    _reactionHint = picked.$2;
    _interactionTick++;
    notifyListeners();

    _moodResetTimer = Timer(const Duration(milliseconds: 2400), _resetToIdle);
  }

  void _resetToIdle() {
    _mood = MikoMood.idle;
    _reactionHint = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _talkTimer?.cancel();
    _moodResetTimer?.cancel();
    super.dispose();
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
