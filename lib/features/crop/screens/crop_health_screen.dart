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

import 'package:cropai/features/prediction/services/vision_ai_service.dart';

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
    final existingKey = await VisionAIService.getApiKey();
    if (existingKey != null && existingKey.isNotEmpty) return existingKey;

    if (!mounted) return null;

    final TextEditingController keyCtrl = TextEditingController();
    final key = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgDark2,
        title: Text('AI API Key (OpenAI / Gemini)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontFamily: 'Poppins')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Supports OpenAI (sk-...) or Google Gemini (AIzaSy...) keys for crop diagnosis.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 13, fontFamily: 'Nunito'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: keyCtrl,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'sk-... or AIzaSy...',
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
      await VisionAIService.saveApiKey(key);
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
      final imageBytes = await _imageFile!.readAsBytes();
      final result = await VisionAIService.analyzeCropHealth(imageBytes, customKey: apiKey);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _analysisResult = result;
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
