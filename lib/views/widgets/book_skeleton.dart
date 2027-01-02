import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class BookSkeleton extends StatefulWidget {
  const BookSkeleton({super.key});

  @override
  State<BookSkeleton> createState() =>
      _BookSkeletonState();
}

class _BookSkeletonState extends State<BookSkeleton>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _placeholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildBookCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Row(
        children: [
          _placeholder(68, 100),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _placeholder(double.infinity, 15),

                const SizedBox(height: 10),

                _placeholder(90, 12),

                const SizedBox(height: 14),

                _placeholder(60, 20),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Column(
            children: [
              _placeholder(20, 20),

              const SizedBox(height: 10),

              _placeholder(38, 15),

              const SizedBox(height: 10),

              _placeholder(48, 24),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MaterialLocalizations.of(context)
          .modalBarrierDismissLabel == 'Dismiss'
          ? 'Loading books'
          : 'جارٍ تحميل الكتب',
      child: AnimatedBuilder(
        animation: _controller,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              4,
              (_) => _buildBookCard(),
            ),
          ),
        ),
        builder: (context, child) {
          return Opacity(
            opacity: MediaQuery.of(context)
                    .disableAnimations
                ? 1.0
                : 0.55 + (_controller.value * 0.45),
            child: child,
          );
        },
      ),
    );
  }
}