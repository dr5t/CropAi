import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cropai/core/constants/app_constants.dart';

class VisionAIService {
  static const String keyAiApiKey = 'ai_api_key';
  static const String keyOpenAi = 'openai_api_key';
  static const String keyGemini = 'gemini_api_key';

  static Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getString(keyAiApiKey) ??
        prefs.getString(keyOpenAi) ??
        prefs.getString(keyGemini);
    if (key != null && key.trim().isNotEmpty) {
      return key.trim();
    }
    if (AppConstants.openAiApiKey.isNotEmpty &&
        !AppConstants.openAiApiKey.contains('YOUR_')) {
      return AppConstants.openAiApiKey;
    }
    return null;
  }

  static Future<void> saveApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = key.trim();
    await prefs.setString(keyAiApiKey, trimmed);
    if (trimmed.startsWith('sk-')) {
      await prefs.setString(keyOpenAi, trimmed);
    } else {
      await prefs.setString(keyGemini, trimmed);
    }
  }

  static bool isOpenAiKey(String key) {
    return key.trim().startsWith('sk-');
  }

  static Future<Map<String, String>> analyzeCropHealth(
    Uint8List imageBytes, {
    String? customKey,
  }) async {
    final apiKey = customKey ?? await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key is missing. Please configure an OpenAI or Gemini API key.');
    }

    if (isOpenAiKey(apiKey)) {
      return _analyzeCropHealthOpenAI(imageBytes, apiKey);
    } else {
      return _analyzeCropHealthGemini(imageBytes, apiKey);
    }
  }

  static Future<Map<String, String>> _analyzeCropHealthOpenAI(
    Uint8List imageBytes,
    String apiKey,
  ) async {
    final base64Image = base64Encode(imageBytes);
    final prompt =
        "You are an expert crop pathologist AI. First, look at this image. If it does not contain a real plant, crop, leaf, or agriculture soil, you MUST reply exactly with this phrase and nothing else: 'it is not looking organic please try with natural products'. If it IS a real crop or plant, analyze it for diseases, pests, quality, or nutrient deficiencies. Give me a structured JSON response with NO markdown formatting, just raw JSON text in this format: {\"status\": \"Disease Detected\" OR \"Healthy\", \"disease\": \"[Name of disease or 'Healthy']\", \"confidence\": \"[Percentage]%\", \"recommendation\": \"[1-2 sentences with clear chemical or organic treatment]\", \"color\": \"danger\" OR \"success\"}";

    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o-mini',
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {
                  'url': 'data:image/jpeg;base64,$base64Image',
                },
              },
            ],
          },
        ],
        'max_tokens': 300,
        'temperature': 0.2,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('OpenAI API Error (${response.statusCode}): ${response.body}');
    }

    final data = jsonDecode(response.body);
    final text = (data['choices']?[0]?['message']?['content'] as String?)?.trim() ?? '';
    return _parseCropHealthResponse(text);
  }

  static Future<Map<String, String>> _analyzeCropHealthGemini(
    Uint8List imageBytes,
    String apiKey,
  ) async {
    final model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );

    final prompt = TextPart(
        "You are an expert crop pathologist AI. First, look at this image. If it does not contain a real plant, crop, leaf, or agriculture soil, you MUST reply exactly with this phrase and nothing else: 'it is not looking organic please try with natural products'. If it IS a real crop or plant, analyze it for diseases, pests, quality, or nutrient deficiencies. Give me a structured JSON response with NO markdown formatting, just raw JSON text in this format: {\"status\": \"Disease Detected\" OR \"Healthy\", \"disease\": \"[Name of disease or 'Healthy']\", \"confidence\": \"[Percentage]%\", \"recommendation\": \"[1-2 sentences with clear chemical or organic treatment]\", \"color\": \"danger\" OR \"success\"}");
    final imageParts = [DataPart('image/jpeg', imageBytes)];

    final response = await model.generateContent([
      Content.multi([prompt, ...imageParts])
    ]);

    final text = response.text?.trim() ?? '';
    return _parseCropHealthResponse(text);
  }

  static Map<String, String> _parseCropHealthResponse(String text) {
    if (text.toLowerCase().contains("not looking organic")) {
      return {
        'status': 'Invalid Image',
        'disease': 'Non-Organic Object Detected',
        'confidence': 'N/A',
        'recommendation': 'it is not looking organic please try with natural products',
        'color': 'danger',
      };
    }

    try {
      final clean = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final status = RegExp(r'"status":\s*"([^"]+)"').firstMatch(clean)?.group(1) ?? "Analyzed";
      final disease = RegExp(r'"disease":\s*"([^"]+)"').firstMatch(clean)?.group(1) ?? "Unknown";
      final confidence = RegExp(r'"confidence":\s*"([^"]+)"').firstMatch(clean)?.group(1) ?? "90%";
      final rec = RegExp(r'"recommendation":\s*"([^"]+)"').firstMatch(clean)?.group(1) ?? "No specific action found.";
      final color = RegExp(r'"color":\s*"([^"]+)"').firstMatch(clean)?.group(1) ?? "success";

      return {
        'status': status,
        'disease': disease,
        'confidence': confidence,
        'recommendation': rec,
        'color': color,
      };
    } catch (_) {
      return {
        'status': 'Analysis Complete',
        'disease': 'Observation',
        'confidence': 'Moderate',
        'recommendation': text,
        'color': 'info',
      };
    }
  }

  static Future<String> analyzeGeneralCrop(
    Uint8List imageBytes, {
    String? customKey,
  }) async {
    final apiKey = customKey ?? await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API Key is missing. Please configure an OpenAI or Gemini API key.');
    }

    final promptText =
        "You are an expert agronomist AI. First, analyze the image to confirm if it contains a real plant, crop, leaf, or agricultural soil. If the image does NOT contain a real plant or organic agricultural matter, you MUST stop and reply EXACTLY with this phrase and nothing else: 'it is not looking organic please try with natural products'. If it IS a real plant or soil, identify the plant if possible. Tell me if it looks healthy or if there are any signs of diseases, nutrient deficiencies, or pests. Provide 2-3 specific, actionable care or treatment recommendations. Keep it concise, formatted clearly with bullet points.";

    if (isOpenAiKey(apiKey)) {
      final base64Image = base64Encode(imageBytes);
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'user',
              'content': [
                {'type': 'text', 'text': promptText},
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  },
                },
              ],
            },
          ],
          'max_tokens': 450,
          'temperature': 0.2,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('OpenAI API Error (${response.statusCode}): ${response.body}');
      }

      final data = jsonDecode(response.body);
      return (data['choices']?[0]?['message']?['content'] as String?)?.trim() ??
          "Analysis complete: No details returned.";
    } else {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );
      final response = await model.generateContent([
        Content.multi([
          TextPart(promptText),
          DataPart('image/jpeg', imageBytes),
        ])
      ]);
      return response.text?.trim() ??
          "Analysis complete: No details returned.";
    }
  }
}
