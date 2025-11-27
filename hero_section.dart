import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:velox/theme/theme.dart';

class HeroSection extends StatefulWidget {
  final Function(String) onUrlSubmitted;

  const HeroSection({super.key, required this.onUrlSubmitted});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _handleAutoPaste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null) {
      _controller.text = data.text!;
      widget.onUrlSubmitted(data.text!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Title or Logo could go here

        // Input Field Container
        AnimatedContainer(
              duration: 300.ms,
              height: 64,
              width: 600, // Max width for desktop
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: _isFocused
                    ? const LinearGradient(
                        colors: [AppColors.electricIndigo, AppColors.cyanRay],
                      )
                    : null,
                boxShadow: _isFocused
                    ? [
                        BoxShadow(
                          color: AppColors.electricIndigo.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              padding: const EdgeInsets.all(2), // Border width
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.carbon, // Inner background
                  borderRadius: BorderRadius.circular(
                    30,
                  ), // Slightly less than outer
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 24),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: 'Paste YouTube URL...',
                          hintStyle: AppTextStyles.body.copyWith(
                            color: AppColors.ash,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: widget.onUrlSubmitted,
                      ),
                    ),
                    // Auto-Paste Button
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: TextButton.icon(
                        onPressed: _handleAutoPaste,
                        icon: const Icon(
                          Icons.content_paste,
                          size: 18,
                          color: AppColors.cyanRay,
                        ),
                        label: Text(
                          'PASTE',
                          style: AppTextStyles.button.copyWith(
                            color: AppColors.cyanRay,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.voidColor.withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .animate(target: _isFocused ? 1 : 0)
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.02, 1.02),
              duration: 200.ms,
            ),
      ],
    );
  }
}
