// lib/widgets/gradient_scaffold.dart

import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class GradientScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget body;
  final bool showBackButton;
  final double headerHeight;

  const GradientScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.showBackButton = false,
    this.headerHeight = 260,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double screenWidth = constraints.maxWidth;

            return SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Stack(
                children: [
                  // ── Full-width gradient header ───────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: headerHeight,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Decorative blobs
                          Positioned(
                            top: -80,
                            right: screenWidth > 600 ? -20 : -60,
                            child: Container(
                              width: screenWidth > 600 ? 320 : 220,
                              height: screenWidth > 600 ? 320 : 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.accent.withOpacity(0.25),
                              ),
                            ),
                          ),

                          Positioned(
                            bottom: -20,
                            left: screenWidth > 600 ? -40 : -50,
                            child: Container(
                              width: screenWidth > 600 ? 230 : 160,
                              height: screenWidth > 600 ? 230 : 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.highlight.withOpacity(0.2),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 45,
                            left: screenWidth > 600
                                ? screenWidth * 0.42
                                : 120,
                            child: Container(
                              width: screenWidth > 600 ? 120 : 80,
                              height: screenWidth > 600 ? 120 : 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.teal.withOpacity(0.15),
                              ),
                            ),
                          ),

                          // Header content
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth > 600 ? 64 : 28,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 560,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (showBackButton) ...[
                                      GestureDetector(
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                        child: Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.white.withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(13),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withOpacity(0.2),
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.arrow_back_ios_new,
                                            color: Colors.white,
                                            size: 17,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],

                                    // Glowing icon
                                    Container(
                                      width: screenWidth > 600 ? 68 : 52,
                                      height: screenWidth > 600 ? 68 : 52,
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.highlightGradient,
                                        borderRadius: BorderRadius.circular(
                                          screenWidth > 600 ? 20 : 16,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.highlight
                                                .withOpacity(0.5),
                                            blurRadius: 20,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.school_rounded,
                                        color: Colors.white,
                                        size: screenWidth > 600 ? 36 : 28,
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    Text(
                                      title,
                                      style: AppTheme.headingLarge.copyWith(
                                        fontSize: screenWidth > 600 ? 38 : 32,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Text(
                                      subtitle,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.65),
                                        fontSize: screenWidth > 600 ? 16 : 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Full-width rounded body background ──────────────────────
                  Positioned(
                    top: headerHeight - 30,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(32),
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: screenWidth > 600 ? 520 : screenWidth,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: body,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}