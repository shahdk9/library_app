import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/book_model.dart';

class BookCover extends StatelessWidget {
  final BookModel book;
  final BoxFit fit;
  final Widget? placeholder;

  const BookCover({
    super.key,
    required this.book,
    this.fit = BoxFit.contain,
    this.placeholder,
  });

  static const Map<String, String> localCovers = {
    'atomic habits': 'atomic_habits.jpg',
    'العادات الذرية': 'atomic_habits.jpg',

    'the midnight library': 'midnight_library.jpg',
    'مكتبة منتصف الليل': 'midnight_library.jpg',

    'clean code': 'clean_code.jpg',

    'grokking algorithms': 'grokking_algorithms.jpg',

    'a brief history of time': 'brief_history_of_time.jpg',
    'تاريخ موجز للزمان': 'brief_history_of_time.jpg',

    'zikola land': 'zikola.jpg',
    'land of zikola': 'zikola.jpg',
    'أرض زيكولا': 'zikola.jpg',
  };

 Widget _placeholder() {
  if (placeholder != null) {
    return placeholder!;
  }

  return const Center(
    child: Icon(
      Icons.auto_stories_rounded,
      size: 52,
      color: AppColors.primary,
    ),
  );
}

  Widget _localCover() {
    final filename =
        localCovers[book.name.trim().toLowerCase()];

    if (filename == null) {
      return _placeholder();
    }

    return Image.asset(
      'assets/images/books/$filename',
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = book.image?.trim();

    if (image == null || image.isEmpty) {
      return _localCover();
    }

    if (image.startsWith('http://') ||
        image.startsWith('https://')) {
      return Image.network(
  image,
  fit: fit,
  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
  errorBuilder: (context, error, stackTrace) {
    debugPrint('Cover error: $error');
    return _localCover();
  },
);
    }

    return Image.asset(
      image,
      fit: fit,

      errorBuilder: (_, __, ___) => _localCover(),
    );
  }
}