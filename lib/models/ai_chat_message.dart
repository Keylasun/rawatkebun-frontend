class AIChatMessage {
  const AIChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.source,
    this.suggestedPrompts = const [],
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? source;
  final List<String> suggestedPrompts;
}
