import '../models/book_model.dart';
import '../models/category_model.dart';

class MockData {
  static final List<CategoryModel> categories = [
    CategoryModel(
      id: 1,
      name: 'أدب',
    ),
    CategoryModel(
      id: 2,
      name: 'علوم',
    ),
    CategoryModel(
      id: 3,
      name: 'تقنية',
    ),
    CategoryModel(
      id: 4,
      name: 'تطوير الذات',
    ),
  ];

  static final List<BookModel> books = [
    BookModel(
      id: 1,
      name: 'العادات الذرية',
      author: 'جيمس كلير',
      category: categories[3],
      quantity: 8,
      price: 5.0,
      description:
          'يتناول الكتاب كيفية بناء العادات الإيجابية '
          'والتخلص من العادات السلبية من خلال تغييرات '
          'صغيرة ومستمرة في الحياة اليومية.',
      image: 'assets/images/books/atomic_habits.jpg',
    ),

    BookModel(
      id: 2,
      name: 'مكتبة منتصف الليل',
      author: 'مات هيغ',
      category: categories[0],
      quantity: 4,
      price: 6.0,
      description:
          'رواية تستكشف الخيارات المختلفة في الحياة '
          'والفرص التي قد تنتج عن اتخاذ قرارات مختلفة.',
      image: 'assets/images/books/midnight_library.jpg',
    ),

    BookModel(
      id: 3,
      name: 'Grokking Algorithms',
      author: 'Aditya Bhargava',
      category: categories[2],
      quantity: 10,
      price: 8.0,
      description:
          'كتاب يشرح الخوارزميات وهياكل البيانات '
          'باستخدام أمثلة ورسومات توضيحية مبسطة.',
      image: 'assets/images/books/grokking_algorithms.jpg',
    ),

    BookModel(
      id: 4,
      name: 'تاريخ موجز للزمان',
      author: 'ستيفن هوكينغ',
      category: categories[1],
      quantity: 5,
      price: 7.0,
      description:
          'كتاب يتناول نشأة الكون والزمن والثقوب '
          'السوداء ومفاهيم الفيزياء الحديثة.',
      image:
          'assets/images/books/brief_history_of_time.jpg',
    ),
    BookModel(
  id: 5,
  name: 'Clean Code',
  author: 'Robert C. Martin',
  category: categories[2],
  quantity: 7,
  price: 9.0,
  description:
      'A practical guide to writing clean, readable and maintainable code.',
  image: 'assets/images/books/clean_code.jpg',
),

BookModel(
  id: 6,
  name: 'أرض زيكولا',
  author: 'عمرو عبد الحميد',
  category: categories[0],
  quantity: 6,
  price: 5.0,
  description:
      'رواية خيالية تدور أحداثها في أرض غريبة يتعامل سكانها بوحدات الذكاء بدلاً من المال.',
  image: 'assets/images/books/zikola.jpg',
),
  ];
}