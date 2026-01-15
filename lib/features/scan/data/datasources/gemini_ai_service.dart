import 'dart:io';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';

/// Gemini AI service for medical report analysis
class GeminiAIService {
  GenerativeModel? _model;
  
  /// Initialize the Gemini model
  GenerativeModel get model {
    if (_model == null) {
      final apiKey = dotenv.env['GEMINI_API_KEY'];
      if (apiKey == null || apiKey.isEmpty || apiKey == 'your_gemini_api_key_here') {
        throw const AIException(
          message: 'Gemini API key is not configured',
          code: 'api-key-missing',
        );
      }
      _model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.4,
          topK: 32,
          topP: 1,
          maxOutputTokens: 4096,
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.medium),
          SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.medium),
        ],
      );
    }
    return _model!;
  }

  /// Analyze medical image/document
  Future<MedicalAnalysisResult> analyzeMedicalImage(Uint8List imageBytes, String mimeType) async {
    try {
      final prompt = AppConstants.medicalAnalysisPrompt;
      
      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart(mimeType, imageBytes),
        ])
      ];

      final response = await model.generateContent(content);
      
      if (response.text == null || response.text!.isEmpty) {
        throw const AIException(
          message: 'No analysis result received from AI',
          code: 'empty-response',
        );
      }

      return MedicalAnalysisResult(
        summary: response.text!,
        rawResponse: response.text!,
      );
    } on GenerativeAIException catch (e) {
      throw AIException(
        message: 'AI analysis failed: ${e.message}',
        code: 'ai-error',
      );
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(
        message: 'Failed to analyze medical image: $e',
        code: 'analysis-error',
      );
    }
  }

  /// Analyze medical image from file
  Future<MedicalAnalysisResult> analyzeMedicalImageFile(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final extension = imageFile.path.split('.').last.toLowerCase();
      
      String mimeType;
      switch (extension) {
        case 'jpg':
        case 'jpeg':
          mimeType = 'image/jpeg';
          break;
        case 'png':
          mimeType = 'image/png';
          break;
        case 'gif':
          mimeType = 'image/gif';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        case 'pdf':
          mimeType = 'application/pdf';
          break;
        default:
          mimeType = 'image/jpeg';
      }

      return analyzeMedicalImage(bytes, mimeType);
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(
        message: 'Failed to read image file: $e',
        code: 'file-error',
      );
    }
  }

  /// Chat with AI about medical topics
  Future<String> chat(String message, {List<ChatMessage>? history}) async {
    try {
      final chat = model.startChat(
        history: history?.map((m) => Content(m.role, [TextPart(m.content)])).toList(),
      );

      final response = await chat.sendMessage(Content.text(message));
      
      if (response.text == null || response.text!.isEmpty) {
        throw const AIException(
          message: 'No response received from AI',
          code: 'empty-response',
        );
      }

      return response.text!;
    } on GenerativeAIException catch (e) {
      throw AIException(
        message: 'Chat failed: ${e.message}',
        code: 'chat-error',
      );
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(
        message: 'Failed to get AI response: $e',
        code: 'chat-error',
      );
    }
  }

  /// Follow-up question about a medical record
  Future<String> askFollowUp(String recordSummary, String question) async {
    try {
      final prompt = '''
Based on the following medical report analysis:

$recordSummary

User's question: $question

Please provide a helpful and accurate response. Remember to:
1. Only provide information based on the report above
2. Recommend consulting a healthcare provider for medical decisions
3. Be clear and easy to understand
''';

      final response = await model.generateContent([Content.text(prompt)]);
      
      if (response.text == null || response.text!.isEmpty) {
        throw const AIException(
          message: 'No response received from AI',
          code: 'empty-response',
        );
      }

      return response.text!;
    } catch (e) {
      if (e is AIException) rethrow;
      throw AIException(
        message: 'Failed to get AI response: $e',
        code: 'followup-error',
      );
    }
  }
}

/// Result of medical analysis
class MedicalAnalysisResult {
  final String summary;
  final String rawResponse;
  final String? documentType;
  final Map<String, dynamic>? extractedData;

  MedicalAnalysisResult({
    required this.summary,
    required this.rawResponse,
    this.documentType,
    this.extractedData,
  });
}

/// Chat message for conversation history
class ChatMessage {
  final String role; // 'user' or 'model'
  final String content;

  ChatMessage({
    required this.role,
    required this.content,
  });
}
