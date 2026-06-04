import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/models/ai_document_draft.dart';
import '../../data/models/chat_message.dart';
import '../constants/app_enums.dart';

class OpenAIService {
  const OpenAIService();

  static const _apiKey = String.fromEnvironment('OPENAI_API_KEY');
  static const _aiBaseUrl = String.fromEnvironment('SHAPBILL_AI_BASE_URL');
  static const _chatPath = String.fromEnvironment('SHAPBILL_AI_CHAT_PATH', defaultValue: '/api/ai/chat');
  static const _parsePath = String.fromEnvironment('SHAPBILL_AI_PARSE_PATH', defaultValue: '/api/ai/parse-document');

  bool get usesOfflineSuggestions => _aiBaseUrl.isEmpty;

  String get statusLabel {
    if (_aiBaseUrl.isNotEmpty) {
      return 'Live AI backend connected';
    }
    return _apiKey.isEmpty ? 'Offline suggestions mode' : 'Secure AI config detected';
  }

  String get statusDescription {
    if (_aiBaseUrl.isNotEmpty) {
      return 'ShapBill will send prompts to your secure Vercel backend, which then talks to Hugging Face with server-side credentials.';
    }
    if (_apiKey.isEmpty) {
      return 'This build uses local smart suggestions so the feature stays truthful and usable before live AI credentials are connected.';
    }
    return 'An AI key is configured, but live network routing stays disabled here until production secrets, billing, and review policy are finalized.';
  }

  Future<String> sendPrompt({
    required String prompt,
    required List<ChatMessage> history,
  }) async {
    if (_aiBaseUrl.isNotEmpty) {
      return _sendLivePrompt(prompt: prompt, history: history);
    }

    await Future<void>.delayed(const Duration(milliseconds: 900));

    final normalized = prompt.toLowerCase();
    if (normalized.contains('invoice')) {
      return 'Try Emerald Business for structured service work. Lead with a bold header, keep the note concise, surface the due date near the totals block, and use a clear paid or unpaid badge so the document reads fast.';
    }
    if (normalized.contains('reminder')) {
      return 'Here is a polished reminder: "Hello, just a kind reminder that invoice ${_extractInvoiceReference(prompt)} is due soon. Please let me know if you would like me to resend the invoice or confirm any payment details. Thank you."';
    }
    if (normalized.contains('logo') || normalized.contains('color')) {
      return 'Based on your prompt, I would lean into a deep emerald header, warm off-white sections, and soft gold accents. Keep the logo near the top edge, use plenty of breathing room, and let the totals section carry the strongest contrast.';
    }
    if (normalized.contains('summary') || normalized.contains('month')) {
      return 'For your monthly summary, lead with total revenue, show unpaid exposure clearly, call out pending balances, and mention your top two clients by volume so the dashboard feels actionable, not just decorative.';
    }
    if (normalized.contains('receipt')) {
      return 'For receipts, keep the layout simpler than invoices: compact header, bold amount paid, payment method close to the top, and a short thank-you note near the footer.';
    }
    return 'I can still help in this offline mode: turn plain English into invoice structure, refine notes, recommend layouts, suggest color direction, and draft reminders. When live AI is connected later, the same screen can route through a secure backend.';
  }

  Future<AiDocumentDraft> parseDocumentDraft({
    required String prompt,
    required DocumentType type,
    required String currencyCode,
    required double defaultTaxRate,
    required String paymentMethod,
    required String bankDetails,
  }) async {
    if (_aiBaseUrl.isEmpty) {
      throw const OpenAIServiceException(
        'No live AI backend is configured yet. Add SHAPBILL_AI_BASE_URL with --dart-define to enable AI-powered document parsing.',
      );
    }

    final response = await http.post(
      _uriFor(_parsePath),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'prompt': prompt,
        'type': type.name,
        'defaults': {
          'currencyCode': currencyCode,
          'defaultTaxRate': defaultTaxRate,
          'paymentMethod': paymentMethod,
          'bankDetails': bankDetails,
        },
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OpenAIServiceException(_extractError(response.body, fallback: 'Unable to parse your document brief right now.'));
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return AiDocumentDraft.fromJson(decoded);
  }

  Future<String> _sendLivePrompt({
    required String prompt,
    required List<ChatMessage> history,
  }) async {
    final response = await http.post(
      _uriFor(_chatPath),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'prompt': prompt,
        'history': history
            .map(
              (message) => {
                'role': message.role.wireName,
                'content': message.content,
              },
            )
            .toList(),
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OpenAIServiceException(_extractError(response.body, fallback: 'Unable to contact the live AI backend right now.'));
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return decoded['message'] as String? ?? 'The AI backend responded without a message.';
  }

  Uri _uriFor(String path) {
    final base = _aiBaseUrl.endsWith('/') ? _aiBaseUrl.substring(0, _aiBaseUrl.length - 1) : _aiBaseUrl;
    final route = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$route');
  }

  String _extractError(String responseBody, {required String fallback}) {
    try {
      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      return decoded['error'] as String? ?? fallback;
    } catch (_) {
      return fallback;
    }
  }

  String _extractInvoiceReference(String prompt) {
    final tokens = prompt.split(' ');
    return tokens.firstWhere(
      (value) => value.toUpperCase().startsWith('INV'),
      orElse: () => 'your invoice',
    );
  }
}

class OpenAIServiceException implements Exception {
  const OpenAIServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
