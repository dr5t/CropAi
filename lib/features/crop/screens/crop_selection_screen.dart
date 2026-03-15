import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:cropai/core/theme/app_theme.dart';
import 'package:cropai/core/widgets/app_background.dart';
import 'package:cropai/core/widgets/animated_button.dart';
import 'package:cropai/core/constants/app_constants.dart';

class CropSelectionScreen extends StatefulWidget {
  final String farmId;
  const CropSelectionScreen({super.key, required this.farmId});
  @override
  State<CropSelectionScreen> createState() => _CropSelectionScreenState();
}

class _CropSelectionScreenState extends State<CropSelectionScreen> {
  String? _selectedCropId;
  String? _selectedSeason;
  String _search = '';
  final TextEditingController _searchCtrl = TextEditingController();
  late stt.SpeechToText _speech;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }
  
  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done') setState(() => _isListening = false);
        },
        onError: (val) => debugPrint('onError: $val'),
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) => setState(() {
            _searchCtrl.text = val.recognizedWords;
            _search = val.recognizedWords;
          }),
        );
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Voice input denied or not available')));
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final crops = AppConstants.crops
        .where((c) =>
            _search.isEmpty ||
            c['name']!
                .toString()
                .toLowerCase()
                .contains(_search.toLowerCase()))
        .toList();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Select Crop'),
          leading: BackButton(
              onPressed: () => context.go('/home')),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: () {},
            )
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search
                TextFormField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search crops... or tap mic to speak',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: Icon(_isListening ? Icons.mic_rounded : Icons.mic_none_rounded, color: _isListening ? AppColors.danger : AppColors.primary),
                      onPressed: _listen,
                    ),
                    filled: true,
                    fillColor: AppColors.glassWhite,
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.mediumBR,
                      borderSide:
                          const BorderSide(color: AppColors.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.mediumBR,
                      borderSide:
                          const BorderSide(color: AppColors.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.mediumBR,
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Select Season',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: AppConstants.seasons.map((s) {
                      final sel = _selectedSeason == s;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedSeason = sel ? null : s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.primary.withOpacity(0.2)
                                  : AppColors.glassWhite,
                              borderRadius: AppRadius.chipBR,
                              border: Border.all(
                                  color: sel
                                      ? AppColors.primary
                                      : AppColors.glassBorder),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: sel
                                    ? AppColors.primary
                                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                fontWeight: sel
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Choose Your Crop',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: crops.map((crop) {
                        final isSelected = _selectedCropId == crop['id'];
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCropId = crop['id'] as String),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 80,
                            height: 90,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withOpacity(0.2)
                                  : AppColors.glassWhite,
                              borderRadius: AppRadius.cardBR,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.glassBorder,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(crop['icon'] as String, style: const TextStyle(fontSize: 28)),
                                const SizedBox(height: 6),
                                Text(
                                  crop['name'] as String,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AnimatedGlassButton(
                  label: _selectedCropId == null
                      ? 'Select a Crop'
                      : 'Continue to Soil Data',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: _selectedCropId == null
                      ? null
                      : () => context.go(
                            '/soil-input',
                            extra: {'farmId': widget.farmId},
                          ),
                  gradient: _selectedCropId == null
                      ? const LinearGradient(
                          colors: [Colors.grey, Colors.grey])
                      : AppColors.primaryGradient,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
