class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final String timestamp;
  final Map<String, dynamic>? rawJson;
  final int? statusCode;
  final bool isError;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.rawJson,
    this.statusCode,
    this.isError = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'text' : text,
    'isUser': isUser,
    'timestamp': timestamp,
    'rawJson': rawJson,
    'statusCode': statusCode,
    'isError': isError,
  };

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: map['id'] ?? '',
    text: map['text'] ?? '',
    isUser: map['isUser'] ?? false,
    timestamp: map['timestamp'] ?? '',
    rawJson: map['rawJson'] != null
      ? Map<String, dynamic>.from(map['rawJson']) : null,
    statusCode: map['statusCode'],
    isError: map['isError'] ?? false,
  );
}
