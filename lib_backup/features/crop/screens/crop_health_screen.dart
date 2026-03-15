import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/glass_card.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/widgets/tractor_loader.dart';

class CropHealthScreen extends StatefulWidget {
  const CropHealthScreen({super.key});

  @override
  State<CropHealthScreen> createState() => _CropHealthScreenState();
}

class _CropHealthScreenState extends State<CropHealthScreen> {
  File? _imageFile;
  bool _isAnalyzing = false;
  Map<String, String>? _analysisResult;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source, imageQuality: 80);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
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

  Future<void> _analyzeImage() async {
    setState(() => _isAnalyzing = true);
    
    // Simulate AI analysis delay
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      setState(() {
        _isAnalyzing = false;
        // Mock result
        _analysisResult = {
          'status': 'Disease Detected',
          'disease': 'Early Blight',
          'confidence': '94%',
          'recommendation': 'Apply Copper Fungicide or Chlorothalonil. Ensure proper spacing for air circulation.',
          'color': 'danger'
        };
      });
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
          leading: const BackButton(),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Detect Disease & Quality',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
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
                  child: Image.file(
                    _imageFile!,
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
          const Text(
            'Diagnosis',
            style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Colors.white54),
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
          const Text(
            'Recommended Action',
            style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: Colors.white54),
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
