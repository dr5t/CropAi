import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/tractor_loader.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CropHealthScreen extends StatefulWidget {
  const CropHealthScreen({super.key});

  @override
  State<CropHealthScreen> createState() => _CropHealthScreenState();
}

class _CropHealthScreenState extends State<CropHealthScreen> {
  XFile? _imageFile;
  bool _isAnalyzing = false;
  Map<String, String>? _analysisResult;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 80);
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
          _analysisResult = null;
        });
        _analyzeImage();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to pick image: $e')));
      }
    }
  }

  Future<String?> _getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    String? key = prefs.getString('gemini_api_key');
    if (key != null && key.isNotEmpty) return key;

    if (!mounted) return null;

    final TextEditingController keyCtrl = TextEditingController();
    key = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgDark2,
        title: Text('Enter Gemini API Key', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Required for AI Crop Analysis. Get it for free at aistudio.google.com',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 13, fontFamily: 'Nunito'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: keyCtrl,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38)),
                filled: true,
                fillColor: AppColors.bgDark3,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, keyCtrl.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (key != null && key.isNotEmpty) {
      await prefs.setString('gemini_api_key', key);
      return key;
    }
    return null;
  }

  Future<void> _analyzeImage() async {
    if (_imageFile == null) return;

    final apiKey = await _getApiKey();
    if (apiKey == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API Key is required for analysis.')));
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      final model = GenerativeModel(
        model: 'gemini-pro-vision',
        apiKey: apiKey,
      );

      final imageBytes = await _imageFile!.readAsBytes();
      final prompt = TextPart("You are an expert crop pathologist AI. First, look at this image. If it does not contain a real plant, crop, leaf, or agriculture soil, you MUST reply exactly with this phrase and nothing else: 'it is not looking organic please try with natural products'. If it IS a real crop or plant, analyze it for diseases, pests, quality, or nutrient deficiencies. Give me a structured JSON response with NO markdown formatting, just raw JSON text in this format: {\"status\": \"Disease Detected\" OR \"Healthy\", \"disease\": \"[Name of disease or 'Healthy']\", \"confidence\": \"[Percentage]%\", \"recommendation\": \"[1-2 sentences with clear chemical or organic treatment]\", \"color\": \"danger\" OR \"success\"}");
      final imageParts = [
        DataPart('image/jpeg', imageBytes),
      ];

      final response = await model.generateContent([
        Content.multi([prompt, ...imageParts])
      ]);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          final text = response.text ?? "";
          if (text.toLowerCase().contains("not looking organic")) {
             _analysisResult = {
               'status': 'Invalid Image',
               'disease': 'Non-Organic Object Detected',
               'confidence': 'N/A',
               'recommendation': 'it is not looking organic please try with natural products',
               'color': 'danger'
             };
          } else {
            
            try {
              final r = text.replaceAll('```json', '').replaceAll('```', '').trim();
              final status = RegExp(r'"status":\s*"([^"]+)"').firstMatch(r)?.group(1) ?? "Analyzed";
              final disease = RegExp(r'"disease":\s*"([^"]+)"').firstMatch(r)?.group(1) ?? "Unknown";
              final confidence = RegExp(r'"confidence":\s*"([^"]+)"').firstMatch(r)?.group(1) ?? "90%";
              final rec = RegExp(r'"recommendation":\s*"([^"]+)"').firstMatch(r)?.group(1) ?? "No specific action found.";
              final color = RegExp(r'"color":\s*"([^"]+)"').firstMatch(r)?.group(1) ?? "success";
              
              _analysisResult = {
                'status': status,
                'disease': disease,
                'confidence': confidence,
                'recommendation': rec,
                'color': color
              };
            } catch(e) {
              _analysisResult = {
                'status': 'Analysis Warning',
                'disease': 'Format Error',
                'confidence': 'Low',
                'recommendation': text,
                'color': 'danger'
              };
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI Error: $e'), backgroundColor: AppColors.danger));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Crop Health Check'),
          leading: BackButton(onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          }),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Detect Disease & Quality',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Upload a clear photo of your crop\'s leaves or fruits for instant AI analysis.',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  color: textColor.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              
              if (_imageFile == null) ...[
                _buildUploadPlaceholder(textColor),
              ] else ...[
                ClipRRect(
                  borderRadius: AppRadius.cardBR,
                  child: kIsWeb 
                    ? Image.network(
                        _imageFile!.path,
                        height: 300,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Image.file(
                        File(_imageFile!.path),
                        height: 300,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt, color: AppColors.primary),
                      label: const Text('Retake', style: TextStyle(color: AppColors.primary, fontFamily: 'Poppins')),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library, color: AppColors.primary),
                      label: const Text('Reselect', style: TextStyle(color: AppColors.primary, fontFamily: 'Poppins')),
                    ),
                  ],
                ),
              ],
              
              const SizedBox(height: AppSpacing.xl),
              
              if (_isAnalyzing)
                const TractorLoader(message: 'AI is analyzing crop health...')
              else if (_analysisResult != null)
                _buildResultCard(textColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadPlaceholder(Color textColor) {
    return GlassCard(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        alignment: Alignment.center,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_a_photo_rounded, size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AnimatedGlassButton(
                    label: 'Camera',
                    icon: Icons.camera_alt_rounded,
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AnimatedGlassButton(
                    label: 'Gallery',
                    icon: Icons.photo_library_rounded,
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(Color textColor) {
    final isDanger = _analysisResult!['color'] == 'danger';
    final statusColor = isDanger ? AppColors.danger : AppColors.success;
    
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: AppRadius.smallBR,
                ),
                child: Icon(
                  isDanger ? Icons.warning_rounded : Icons.check_circle_rounded,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _analysisResult!['status']!,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: AppRadius.chipBR,
                ),
                child: Text(
                  _analysisResult!['confidence']!,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Diagnosis',
            style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
          ),
          Text(
            _analysisResult!['disease']!,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Recommended Action',
            style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
          ),
          const SizedBox(height: 4),
          Text(
            _analysisResult!['recommendation']!,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: textColor.withOpacity(0.9),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
