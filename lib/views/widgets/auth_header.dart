import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';

class AuthHeader extends StatelessWidget {
  final double height;
  final double logoSize;
  final String? subtitle;
  final bool showBackButton;
  final bool showImage;

  const AuthHeader({
    super.key,
    this.height = 250,
    this.logoSize = 155,
    this.subtitle,
    this.showBackButton = false,
    this.showImage = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: height,
          child: Stack(
            children: [
              // Burgundy curved background
              Positioned.fill(
                child: ClipPath(
                  clipper: AuthHeaderClipper(),
                  child: Container(
                    color: AppColors.primary,
                  ),
                ),
              ),

              // Logo
              Positioned.fill(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: 35,
                    ),
                    child: Center(
                      child: Image.asset(
                        showImage
                            ? 'assets/images/welcome_books.png'
                            : 'assets/images/logo.png',
                        width: logoSize,
                        height: logoSize,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),

              // Back button
              if (showBackButton)
                PositionedDirectional(
                  top: MediaQuery.of(context)
                          .padding.top +
                      8,
                  start: 16,
                  child: IconButton(
                    tooltip: AppStrings.back,
                    onPressed: () {
                      Navigator.maybePop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textOnDark,
                      size: 23,
                    ),
                  ),
                ),
            ],
          ),
        ),

        if (showImage) ...[
          const SizedBox(height: 12),
          Text(
            AppStrings.appName,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],

        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }
}

class AuthHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 42);

    path.quadraticBezierTo(
      size.width / 2,
      size.height + 38,
      size.width,
      size.height - 42,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant AuthHeaderClipper oldClipper,
  ) {
    return false;
  }
}