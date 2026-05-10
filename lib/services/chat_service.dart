import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiChatService {
  late final GenerativeModel _model;
  GeminiChatService() {
    final apiKey = dotenv.env['GEINI_API_KEY'];

    if(apiKey == null || apiKey.isEmpty){
      throw Exception("ai not available!!");

    }
    _model = GenerativeModel(
      model: 'gemini-1.5-flash', // Free tier model
      apiKey: apiKey,
      systemInstruction: Content.system('''
You are a helpful AI assistant for a Lightning Risk Assessment calculator app.
Your role is to:
- Explain lightning risk assessment concepts
- Help users understand their risk calculations
- Provide safety recommendations based on IEC 62305 standards
- Answer questions about lightning protection systems
- Be concise, technical but approachable
'''),
    );
  }

  Future<String> sendMessage(String userMessage) async {
    try {
      final response = await _model.generateContent([Content.text(userMessage)]);
      return response.text ?? 'Sorry, I could not generate a response.';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  // Stream responses for typing effect
  Stream<String> sendMessageStream(String userMessage) async* {
    try {
      final response = _model.generateContentStream([Content.text(userMessage)]);
      await for (final chunk in response) {
        yield chunk.text ?? '';
      }
    } catch (e) {
      yield 'Error: ${e.toString()}';
    }
  }
}
