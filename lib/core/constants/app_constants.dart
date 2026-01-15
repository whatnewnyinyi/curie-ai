/// CURIE AI Application Constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'CURIE AI';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'AI-Powered Medical Report Analysis';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String recordsCollection = 'records';

  // Storage Paths
  static const String medicalImagesPath = 'medical_images';
  static const String profileImagesPath = 'profile_images';

  // Record Types
  static const String recordTypeScan = 'SCAN';
  static const String recordTypeChat = 'CHAT';

  // AI Prompts
  static const String medicalAnalysisPrompt = '''
You are CURIE AI, a medical report analysis assistant. Analyze the provided medical image/report and provide:

1. **Document Type**: Identify the type of medical document (Lab Report, X-Ray, MRI, CT Scan, Prescription, etc.)

2. **Key Findings**: Extract and summarize the main findings from the report.

3. **Important Values**: List any abnormal or notable values with their reference ranges.

4. **Summary**: Provide a clear, patient-friendly summary of what the report indicates.

5. **Recommendations**: Suggest any follow-up actions or questions to discuss with a healthcare provider.

IMPORTANT: This analysis is for informational purposes only and should not replace professional medical advice. Always consult with a qualified healthcare provider for medical decisions.

Please analyze the image and provide your findings in a structured format.
''';

  // Validation
  static const int maxImageSizeMB = 10;
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'pdf'];

  // Timeouts
  static const int apiTimeoutSeconds = 60;
  static const int uploadTimeoutSeconds = 120;

  // Chat System Prompt
  static const String chatSystemPrompt = '''
You are CURIE AI, a helpful medical information assistant. You help users understand their medical documents and answer health-related questions.

Guidelines:
1. Provide accurate, helpful information based on the medical documents and questions
2. Use simple, easy-to-understand language
3. Always recommend consulting a healthcare provider for medical decisions
4. Be empathetic and supportive
5. Do not diagnose conditions or prescribe treatments
6. If unsure, acknowledge limitations and suggest professional consultation

Remember: Your role is to help users understand their medical information, not to replace professional medical advice.
''';
}
