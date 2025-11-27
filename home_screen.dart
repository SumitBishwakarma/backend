import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:velox/theme/theme.dart';
import 'package:velox/widgets/hero_section.dart';
import 'package:velox/widgets/media_card.dart';
import 'package:velox/widgets/gradient_text.dart';
import 'package:velox/services/youtube_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  VideoDetails? _videoDetails;
  bool _isLoading = false;
  final YouTubeService _youtubeService = YouTubeService();
  String? _errorMessage;
  String? _videoUrl;

  Future<void> _handleUrlSubmit(String url) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _videoDetails = null;
      _videoUrl = url;
    });

    final result = await _youtubeService.getVideoDetails(url);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result is VideoDetails) {
          _videoDetails = result;
        } else {
          _errorMessage = result.toString();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background - Aurora Effect
          Positioned.fill(child: Container(color: AppColors.voidColor)),
          Positioned(
            top: -100,
            left: -100,
            child:
                Container(
                      width: 500,
                      height: 500,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.electricIndigo.withOpacity(0.15),
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.2, 1.2),
                      duration: 5.seconds,
                    ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child:
                Container(
                      width: 600,
                      height: 600,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cyanRay.withOpacity(0.1),
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.3, 1.3),
                      duration: 7.seconds,
                    ),
          ),
          // Blur overlay to smooth out the orbs
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Brand
                  const GradientText(
                    'VELOX',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                    gradient: LinearGradient(
                      colors: [AppColors.electricIndigo, AppColors.cyanRay],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Invisible Utility',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.ash,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 64),

                  // Hero Section
                  HeroSection(onUrlSubmitted: _handleUrlSubmit),

                  const SizedBox(height: 48),

                  // Processing State or Result
                  if (_isLoading)
                    const SizedBox(
                      width: 400,
                      child: LinearProgressIndicator(
                        backgroundColor: AppColors.carbon,
                        color: AppColors.electricIndigo,
                        minHeight: 2,
                      ),
                    )
                  else if (_errorMessage != null)
                    Text(
                      _errorMessage!,
                      style: AppTextStyles.body.copyWith(color: AppColors.rose),
                    ).animate().fadeIn()
                  else if (_videoDetails != null)
                    SizedBox(
                      width: double.infinity,
                      child: Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child:
                              MediaCard(
                                    title: _videoDetails!.title,
                                    channel: _videoDetails!.channelTitle,
                                    duration: _videoDetails!.duration,
                                    thumbnailUrl: _videoDetails!.thumbnailUrl,
                                    formats: _videoDetails!.formats,
                                    onDownload: (formatId, quality) async {
                                      if (formatId != null &&
                                          _videoUrl != null) {
                                        final downloadLink = _youtubeService
                                            .getDownloadUrl(
                                              _videoUrl!,
                                              formatId,
                                            );
                                        print('Download Link: $downloadLink');

                                        final Uri url = Uri.parse(downloadLink);
                                        if (await canLaunchUrl(url)) {
                                          await launchUrl(
                                            url,
                                            mode:
                                                LaunchMode.externalApplication,
                                          );
                                        } else {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Could not launch $downloadLink',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    },
                                  )
                                  .animate()
                                  .fadeIn(duration: 500.ms)
                                  .slideY(begin: 0.1, end: 0),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
