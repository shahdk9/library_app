import '../models/book_model.dart';
import '../models/category_model.dart';

class MockData {
  static final List<CategoryModel> categories = [
    CategoryModel(
      id: 1,
      nameAr: 'أدب',
      nameEn: 'Literature',
    ),
    CategoryModel(
      id: 2,
      nameAr: 'علوم',
      nameEn: 'Science',
    ),
    CategoryModel(
      id: 3,
      nameAr: 'تقنية',
      nameEn: 'Technology',
    ),
    CategoryModel(
      id: 4,
      nameAr: 'تطوير الذات',
      nameEn: 'Self-Development',
    ),
  ];

  static final List<BookModel> books = [
    BookModel(
      id: 1,
      name: 'العادات الذرية',
      author: 'جيمس كلير',
      category: categories[3],
      quantity: 8,
      pages: 320,
      price: 5.0,
      descriptionAr:
          'يتناول الكتاب كيفية بناء العادات الإيجابية والتخلص من العادات السلبية من خلال تغييرات صغيرة ومستمرة في الحياة اليومية.',
      descriptionEn:
          'The book explains how to build good habits and break bad ones through small, consistent changes in everyday life.',
      image: 'assets/images/books/atomic_habits.jpg',
    ),
    BookModel(
      id: 2,
      name: 'مكتبة منتصف الليل',
      author: 'مات هيغ',
      category: categories[0],
      quantity: 4,
      pages: 304,
      price: 6.0,
      descriptionAr:
          'رواية تستكشف الخيارات المختلفة في الحياة والفرص التي قد تنتج عن اتخاذ قرارات مختلفة.',
      descriptionEn:
          'A novel exploring different choices in life and the possibilities that come from making different decisions.',
      image: 'assets/images/books/midnight_library.jpg',
    ),
    BookModel(
      id: 3,
      name: 'Grokking Algorithms',
      author: 'Aditya Bhargava',
      category: categories[2],
      quantity: 10,
      pages: 256,
      price: 8.0,
      descriptionAr:
          'كتاب يشرح الخوارزميات وهياكل البيانات باستخدام أمثلة ورسومات توضيحية مبسطة.',
      descriptionEn:
          'A book that explains algorithms and data structures using simple examples and illustrations.',
      image: 'assets/images/books/grokking_algorithms.jpg',
    ),
    BookModel(
      id: 4,
      name: 'تاريخ موجز للزمان',
      author: 'ستيفن هوكينغ',
      category: categories[1],
      quantity: 5,
      pages: 212,
      price: 7.0,
      descriptionAr:
          'كتاب يتناول نشأة الكون والزمن والثقوب السوداء ومفاهيم الفيزياء الحديثة.',
      descriptionEn:
          'A book exploring the origin of the universe, time, black holes, and modern physics.',
      image: 'assets/images/books/brief_history_of_time.jpg',
    ),
    BookModel(
      id: 5,
      name: 'Clean Code',
      author: 'Robert C. Martin',
      category: categories[2],
      quantity: 7,
      pages: 464,
      price: 9.0,
      descriptionAr:
          'دليل عملي لكتابة شيفرات برمجية نظيفة وواضحة وسهلة الصيانة.',
      descriptionEn:
          'A practical guide to writing clean, readable, and maintainable code.',
      image: 'assets/images/books/clean_code.jpg',
    ),
    BookModel(
      id: 6,
      name: 'أرض زيكولا',
      author: 'عمرو عبد الحميد',
      category: categories[0],
      quantity: 6,
      pages: 288,
      price: 5.0,
      descriptionAr:
          'رواية خيالية تدور أحداثها في أرض غريبة يتعامل سكانها بوحدات الذكاء بدلاً من المال.',
      descriptionEn:
          'A fantasy novel set in a strange land where people use units of intelligence instead of money.',
      image: 'assets/images/books/zikola.jpg',
    ),
  ];
}