import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/features/prediction/services/vision_ai_service.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  bool _isAnalyzing = false;
  String? _analysisResult;

  Future<void> _takePicture(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
          _analysisResult = null;
        });
        _analyzeCrop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error taking picture: $e'), backgroundColor: AppColors.danger),
        );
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

  Future<void> _analyzeCrop() async {
    if (_imageFile == null) return;

    final apiKey = await _getApiKey();
    if (apiKey == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API Key is required for analysis.')));
      return;
    }

    setState(() => _isAnalyzing = true);

    try {
      final imageBytes = await _imageFile!.readAsBytes();
      final result = await VisionAIService.analyzeGeneralCrop(imageBytes, customKey: apiKey);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _analysisResult = result;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI Error: $e'), backgroundColor: AppColors.danger));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('AI Crop Analysis'),
          leading: BackButton(onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          }),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Upload Plant Photo',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Take a clear picture of the crop leaves or soil to get an instant AI health assessment.',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                GestureDetector(
                  onTap: () => _pickImage(ImageSource.gallery),
                  child: GlassCard(
                    padding: const EdgeInsets.all(2), // Thinner border
                    child: Container(
                      height: 300,
                      decoration: BoxDecoration(
                        color: AppColors.bgDark2.withOpacity(0.3),
                        borderRadius: AppRadius.cardBR,
                      ),
                      child: _imageFile == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_outlined, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                                const SizedBox(height: 16),
                                Text('Tap to choose a photo', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontFamily: 'Poppins')),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (!kIsWeb)
                                      ElevatedButton.icon(
                                        onPressed: () => _pickImage(ImageSource.camera),
                                        icon: const Icon(Icons.camera_alt_rounded),
                                        label: const Text('Camera'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                    if (!kIsWeb) const SizedBox(width: 16),
                                    ElevatedButton.icon(
                                      onPressed: () => _pickImage(ImageSource.gallery),
                                      icon: const Icon(Icons.photo_library_rounded),
                                      label: const Text('Gallery'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.accent,
                                        foregroundColor: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: AppRadius.cardBR,
                                  child: kIsWeb
                                      ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                                      : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: IconButton(
                                    icon: Icon(Icons.close_rounded, color: Theme.of(context).colorScheme.onSurface),
                                    style: IconButton.styleFrom(backgroundColor: Colors.black54),
                                    onPressed: () => setState(() {
                                      _imageFile = null;
                                      _analysisResult = null;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_imageFile != null && _analysisResult == null)
                  AnimatedGlassButton(
                    label: _isAnalyzing ? 'Analyzing Image...' : 'Run Diagnostics',
                    icon: _isAnalyzing ? Icons.hourglass_top_rounded : Icons.psychology_rounded,
                    onPressed: _isAnalyzing ? () {} : _analyzeCrop,
                  ),
                if (_analysisResult != null)
                  GlassCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    borderColor: AppColors.success,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: AppColors.success),
                            const SizedBox(width: 8),
                            Text('AI Result', style: TextStyle(fontFamily: 'Poppins', fontSize: 18, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _analysisResult!,
                          style: TextStyle(fontFamily: 'Nunito', fontSize: 16, color: Theme.of(context).colorScheme.onSurface, height: 1.5),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
