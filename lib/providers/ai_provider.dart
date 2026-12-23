import 'package:flutter/foundation.dart';
import '../models/ai_chat_message.dart';
import '../services/api_service.dart';

class AIProvider extends ChangeNotifier {
  AIProvider({required this._apiService}) {
    _resetWelcome();
  }

  final ApiService _apiService;
  final List<AIChatMessage> _messages = [];
  bool _isSending = false;
  String? _errorMessage;

  List<AIChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  void _resetWelcome() {
    _messages
      ..clear()
      ..add(
        AIChatMessage(
          text:
              'Halo! Aku Asisten Kebun AI RawatKebun. Tanya apa saja soal jadwal siram, pemupukan, pencahayaan, atau gejala daun menguning pada tanamanmu.',
          isUser: false,
          timestamp: DateTime.now(),
          source: 'smart-botanical-engine',
          suggestedPrompts: const [
            'Analisis kondisi kebunku hari ini',
            'Kenapa daun tanaman menguning?',
            'Jadwal pupuk yang tepat untuk indoor & outdoor',
            'Tips merawat tanaman hidroponik',
          ],
        ),
      );
  }

  void clearChat() {
    _errorMessage = null;
    _resetWelcome();
    notifyListeners();
  }

  Future<void> askAssistant(String question, {int? plantId}) async {
    final trimmed = question.trim();
    if (trimmed.isEmpty || _isSending) return;

    _errorMessage = null;
    _messages.add(
      AIChatMessage(
        text: trimmed,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    );
    _isSending = true;
    notifyListeners();

    try {
      final resp = await _apiService.post(
        '/api/ai/care-assistant',
        data: {
          'question': trimmed,
          'plant_id': ?plantId,
        },
      );

      final data = resp['data'] as Map<String, dynamic>?;
      final reply = (data?['reply'] as String?) ??
          'Maaf, belum ada jawaban dari Asisten Kebun.';
      final source = data?['source'] as String?;
      final rawPrompts = data?['suggested_prompts'];
      final prompts = rawPrompts is List
          ? rawPrompts.map((e) => e.toString()).toList()
          : <String>[];

      _messages.add(
        AIChatMessage(
          text: reply,
          isUser: false,
          timestamp: DateTime.now(),
          source: source,
          suggestedPrompts: prompts,
        ),
      );
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _messages.add(
        AIChatMessage(
          text: 'Maaf, gagal terhubung ke Asisten Kebun: ${e.message}',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    } catch (_) {
      _errorMessage = 'Terjadi gangguan jaringan saat menghubungi Asisten AI.';
      _messages.add(
        AIChatMessage(
          text: 'Terjadi gangguan jaringan. Silakan coba lagi sebentar lagi.',
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}
