import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DotsWaveLoadingText extends StatefulWidget {
  final Color? color;
  final String text;
  final double? progress; // Add progress parameter (0.0 to 1.0)
  final bool showProgress; // Whether to show progress bar and percentage

  const DotsWaveLoadingText({
    super.key,
    this.color,
    this.text = 'Fetching Data',
    this.progress, // Optional progress value
    this.showProgress = false, // Default to not showing progress
  });

  @override
  State<DotsWaveLoadingText> createState() => _DotsWaveLoadingTextState();
}

class _DotsWaveLoadingTextState extends State<DotsWaveLoadingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildDot(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final double value = sin((_controller.value * 2 * pi) + delay);
        return Transform.translate(
          offset: Offset(0, -8 * value.abs()),
          child: Text(
            '.',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: widget.color,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).primaryColor;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${widget.text} ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            _buildDot(0.0),
            _buildDot(0.5),
            _buildDot(1.0),
          ],
        ),
        
        // Progress display (only shown when showProgress is true and progress is provided)
        if (widget.showProgress && widget.progress != null) ...[
          const SizedBox(height: 16),
          
          // Progress percentage text
          Text(
            '${(widget.progress! * 100).toInt()}%',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          
          // Progress bar
          Container(
            width: 200,
            height: 6,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Stack(
              children: [
                // Progress fill
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 200 * widget.progress!,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          
          // Progress text description
          Text(
            _getProgressDescription(widget.progress!),
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
          ),
        ],
      ],
    );
  }

  String _getProgressDescription(double progress) {
    if (progress < 0.3) return 'Initializing...';
    if (progress < 0.6) return 'Loading data...';
    if (progress < 0.8) return 'Processing...';
    if (progress < 1.0) return 'Finalizing...';
    return 'Complete!';
  }
}

class ProgressLoadingWidget extends StatelessWidget {
  final double progress;
  final String message;
  final Color? color;

  const ProgressLoadingWidget({
    Key? key,
    required this.progress,
    required this.message,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primaryColor = color ?? Theme.of(context).primaryColor;
    final surfaceVariantColor = Theme.of(context).colorScheme.surfaceVariant;
    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              children: [
                Center(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: surfaceVariantColor,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    '${(progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: onSurfaceColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: onSurfaceColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: surfaceVariantColor,
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
        ],
      ),
    );
  }
}