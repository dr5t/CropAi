import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cropai/core/theme/app_theme.dart';

class TractorLoader extends StatefulWidget {
  final String message;
  final bool showPercentage;

  const TractorLoader({
    super.key,
    this.message = 'Loading...',
    this.showPercentage = true,
  });

  @override
  State<TractorLoader> createState() => _TractorLoaderState();
}

class _TractorLoaderState extends State<TractorLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _percentage = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5), // Slower, more realistic
    )..repeat();

    _controller.addListener(() {
      setState(() {
        _percentage = min(100, (_controller.value * 100).toInt());
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 100,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    // Moving Tractor
                    Positioned(
                      left: -50.0 + (_controller.value * (MediaQuery.of(context).size.width + 100)),
                      child: const Text('🚜', style: TextStyle(fontSize: 48)),
                    ),
                    // Stationary Crop Sprout waiting to be harvested
                    Positioned(
                      left: MediaQuery.of(context).size.width * 0.7,
                      child: Transform.rotate(
                        angle: sin(_controller.value * pi * 8) * 0.1, // very slight wind wiggle
                        child: const Text('🌱', style: TextStyle(fontSize: 24)),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.showPercentage ? '${widget.message} $_percentage%' : widget.message,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
