import 'package:flutter/material.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';



class AuthHeader extends StatelessWidget {
  final double height;
  final String? subtitle;
  final bool showBackButton;
  final bool showImage;

  const AuthHeader({
    super.key,
    this.height = 300,
    this.subtitle,
    this.showBackButton = false,
    this.showImage = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipPath(
          clipper: AuthHeaderClipper(),
          child: Container(
            width: double.infinity,
            height: height,
            color: AppColors.primary,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  24, 20, 24, 55,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Image.asset(
                        showImage
                            ? 'assets/images/welcome_books.png'
                            : 'assets/images/logo.png',
                        width: showImage ? 300 : 200,
                        fit: BoxFit.contain,
                      ),
                    ),

                    if (showImage) ...[
                      const SizedBox(height: 8),

                      Text(
                        AppStrings.appName,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textOnDark,
                        ),
                      ),
                    ],

                    if (subtitle != null) ...[
                      const SizedBox(height: 8),

                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textOnDark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        if (showBackButton)
          PositionedDirectional(
            top: MediaQuery.of(context).padding.top + 8,
            start: 12,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back,
                color: AppColors.textOnDark,
              ),
            ),
          ),
      ],
    );
  }
}

class AuthHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 55);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height + 15,
      size.width * 0.55,
      size.height - 25,
    );

    path.quadraticBezierTo(
      size.width * 0.85,
      size.height - 65,
      size.width,
      size.height - 15,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}