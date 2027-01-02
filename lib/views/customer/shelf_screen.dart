import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';
import '../../models/order_model.dart';
import '../../models/order_item_model.dart';
import '../widgets/book_cover.dart';

class ShelfScreen extends StatefulWidget {
  final Future<List<OrderModel>> Function() loadOrders;
  final Future<void> Function(int orderId) onOpenOrder;

  const ShelfScreen({
    super.key,
    required this.loadOrders,
    required this.onOpenOrder,
  });

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfEntry {
  final OrderModel order;
  final OrderItemModel item;

  const _ShelfEntry(this.order, this.item);
}

class _ShelfScreenState extends State<ShelfScreen> {
  late Future<List<OrderModel>> _ordersFuture;
  late final Timer _timer;

  bool _openingOrder = false;

  bool get ar => AppStrings.isArabic;

  @override
  void initState() {
    super.initState();

    _ordersFuture = widget.loadOrders();

    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (!mounted) return;

    final future = widget.loadOrders();

    setState(() {
      _ordersFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
    );
  }

  int _daysLeft(DateTime dueDate) {
    return _dateOnly(dueDate)
        .difference(_dateOnly(DateTime.now()))
        .inDays;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<_ShelfEntry> _activeBooks(
    List<OrderModel> orders,
  ) {
    final entries = <_ShelfEntry>[];

    for (final order in orders) {
      if (order.status != OrderStatus.received) {
        continue;
      }

      for (final item in order.items) {
        if (item.remainingQuantity > 0) {
          entries.add(_ShelfEntry(order, item));
        }
      }
    }

    entries.sort(
      (a, b) => a.item.dueDate.compareTo(
        b.item.dueDate,
      ),
    );

    return entries;
  }

  Color _deadlineColor(int days) {
    if (days <= 2) {
      return AppColors.statusUnpaid;
    }

    if (days <= 5) {
      return AppColors.statusPending;
    }

    return AppColors.statusReceived;
  }

  String _deadlineMessage(int days) {
    if (days < 0) {
      return ar
          ? 'يرجى إعادة الكتاب إلى المكتبة'
          : 'Please return your book';
    }

    if (days == 0) {
      return ar
          ? 'موعد الإرجاع اليوم'
          : 'Time to return your book';
    }

    if (days <= 2) {
      return ar
          ? 'اقترب موعد الوداع'
          : 'Almost time to say goodbye';
    }

    if (days <= 5) {
      return ar
          ? 'اقترب موعد الإرجاع'
          : 'Your return date is approaching';
    }

    return ar
        ? 'استمتع بقراءتك'
        : 'Plenty of time, enjoy your read';
  }

  double _progress(_ShelfEntry entry) {
    final start = _dateOnly(
      entry.order.orderDate.toLocal(),
    );

    final end = _dateOnly(entry.item.dueDate);
    final today = _dateOnly(DateTime.now());

    final total = end.difference(start).inDays;

    if (total <= 0) {
      return _daysLeft(entry.item.dueDate) <= 0
          ? 1.0
          : 0.0;
    }

    final elapsed = today.difference(start).inDays;

    return (elapsed / total)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  Future<void> _openOrder(int orderId) async {
    if (_openingOrder) return;

    setState(() => _openingOrder = true);

    try {
      await widget.onOpenOrder(orderId);
    } finally {
      if (mounted) {
        setState(() => _openingOrder = false);
        await _refresh();
      }
    }
  }

  Widget _buildHeader(int copies) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
      decoration: const BoxDecoration(
        color: AppColors.darkBurgundy,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ar ? 'على رفّك' : 'On your shelf',
            style: TextStyle(
              color: AppColors.textOnDark,
              fontSize: 34,
              fontWeight: FontWeight.bold,
              fontFamily:
                  KitabiTypography.headingFamily,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            ar
                ? '$copies نسخة مستعارة حالياً'
                : '$copies borrowed ${copies == 1 ? 'copy' : 'copies'}',
            style: const TextStyle(
              color: AppColors.textOnDark,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(_ShelfEntry entry) {
    final item = entry.item;
    final book = item.book;

    final days = _daysLeft(item.dueDate);
    final color = _deadlineColor(days);

    final String countdown;

    if (days < 0) {
      countdown = ar
          ? 'متأخر ${days.abs()} يوم'
          : '${days.abs()} ${days.abs() == 1 ? 'day' : 'days'} overdue';
    } else if (days == 0) {
      countdown = ar ? 'اليوم' : 'Due today';
    } else {
      countdown = ar
          ? '$days يوم متبقٍ'
          : '$days ${days == 1 ? 'day' : 'days'} left';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 82,
                height: 125,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: BookCover(
                    book: book,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.darkBurgundy,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily:
                            KitabiTypography.headingFamily,
                      ),
                    ),

                    Text(
                      book.author,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      countdown,
                      style: TextStyle(
                        color: color,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progress(entry),
                        minHeight: 7,
                        backgroundColor: AppColors.border,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(
                          color,
                        ),
                        semanticsLabel: ar
                            ? 'المدة المنقضية منذ الطلب'
                            : 'Time elapsed since order',
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      ar
                          ? 'الإرجاع في ${_formatDate(item.dueDate)}'
                          : 'Return by ${_formatDate(item.dueDate)}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      _deadlineMessage(days),
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Text(
                  ar
                      ? 'عدد النسخ: ${item.remainingQuantity}'
                      : 'Copies: ${item.remainingQuantity}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),

              TextButton.icon(
                onPressed: entry.order.id == null ||
                        _openingOrder
                    ? null
                    : () => _openOrder(entry.order.id!),
                icon: const Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                ),
                label: Text(
                  ar ? 'عرض الطلب' : 'View order',
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          const SizedBox(height: 55),

          const Icon(
            Icons.menu_book_rounded,
            size: 85,
            color: AppColors.primary,
          ),

          const SizedBox(height: 20),

          Text(
            ar
                ? 'رفّك ينتظر قصة جديدة'
                : 'Your shelf awaits a new story',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkBurgundy,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            ar
                ? 'ستظهر كتبك المستعارة ومواعيد إرجاعها هنا.'
                : 'Your borrowed books and return dates will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: (context) => Directionality(
        textDirection: AppStrings.textDirection,
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.darkBurgundy,
            foregroundColor: AppColors.textOnDark,
            elevation: 0,
            title: Text(
              ar ? 'مواعيد الإرجاع' : 'Return countdown',
            ),
            actions: [
              IconButton(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
                tooltip: ar ? 'تحديث' : 'Refresh',
              ),
            ],
          ),

          body: FutureBuilder<List<OrderModel>>(
            future: _ordersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ar
                            ? 'تعذر تحميل الكتب'
                            : 'Unable to load books',
                      ),
                      TextButton(
                        onPressed: _refresh,
                        child: Text(
                          ar ? 'إعادة المحاولة' : 'Retry',
                        ),
                      ),
                    ],
                  ),
                );
              }

              final entries = _activeBooks(
                snapshot.data ?? [],
              );

              final copies = entries.fold<int>(
                0,
                (sum, entry) =>
                    sum + entry.item.remainingQuantity,
              );

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _refresh,
                child: ListView(
                  physics:
                      const AlwaysScrollableScrollPhysics(),
                  children: [
                    _buildHeader(copies),

                    if (entries.isEmpty)
                      _buildEmptyState()
                    else
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: entries
                              .map(_buildBookCard)
                              .toList(),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}