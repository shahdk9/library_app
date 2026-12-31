import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:library_app/core/network/api_service.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/services/admin_report_service.dart';
import 'package:library_app/state/admin_store.dart';
import 'package:library_app/views/admin/widgets/common.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() =>
      _ReportsState();
}

class _ReportsState extends State<ReportsScreen> {
  late final AdminReportService _service;

  DateTime from = DateUtils.dateOnly(
    DateTime.now().subtract(
      const Duration(days: 30),
    ),
  );

  DateTime to = DateUtils.dateOnly(DateTime.now());

  bool _loading = false;
  bool _hasError = false;

  Map<String, dynamic>? _borrowedReport;
  Map<String, dynamic>? _ordersReport;

  @override
  void initState() {
    super.initState();

    _service = AdminReportService(
      Get.find<ApiService>(),
    );

    _loadReports();
  }

  // ================= LOAD REPORTS =================

  Future<void> _loadReports() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _hasError = false;
      _borrowedReport = null;
      _ordersReport = null;
    });

    try {
      final result = await Future.wait([
        _service.getBorrowedBooks(
          from: from,
          to: to,
        ),
        _service.getBorrowRequests(
          from: from,
          to: to,
        ),
      ]);

      if (!mounted) return;

      setState(() {
        _borrowedReport = result[0];
        _ordersReport = result[1];
      });
    } catch (e) {
      debugPrint('Reports error: $e');

      if (!mounted) return;

      setState(() => _hasError = true);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  int _intValue(dynamic value) {
    return int.tryParse('$value') ??
        (double.tryParse('$value')?.toInt() ?? 0);
  }

  double _doubleValue(dynamic value) {
    return double.tryParse('$value') ?? 0;
  }

  // ================= DATE PICKER =================

  Future<void> _pickDate(bool isFrom) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isFrom ? from : to,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (!mounted || date == null) return;

    setState(() {
      if (isFrom) {
        from = date;

        if (to.isBefore(from)) {
          to = from;
        }
      } else {
        to = date;

        if (from.isAfter(to)) {
          from = to;
        }
      }

      _borrowedReport = null;
      _ordersReport = null;
      _hasError = false;
    });
  }

  Widget _dateButton({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: _loading ? null : onTap,
      icon: const Icon(
        Icons.calendar_month_outlined,
      ),
      label: Text('$label: ${day(date)}'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
    );
  }

  // ================= MAIN SCREEN =================

  @override
  Widget build(BuildContext context) {
    return page([
      Text(
        tr('تقارير المكتبة', 'Library reports'),
        style: const TextStyle(
          color: AppColors.darkBurgundy,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
      ),

      // ================= DATE FILTER =================

      panel(
        tr('الفترة الزمنية', 'Date range'),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment:
              WrapCrossAlignment.center,
          children: [
            _dateButton(
              label: AppStrings.fromDate,
              date: from,
              onTap: () => _pickDate(true),
            ),

            _dateButton(
              label: AppStrings.toDate,
              date: to,
              onTap: () => _pickDate(false),
            ),

            ElevatedButton.icon(
              onPressed:
                  _loading ? null : _loadReports,
              icon: const Icon(Icons.bar_chart),
              label: Text(
                tr('عرض التقرير', 'Apply'),
              ),
            ),
          ],
        ),
      ),

      if (_loading)
        const Padding(
          padding: EdgeInsets.all(50),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        )

      else if (_hasError)
        panel(
          tr('تعذر التحميل', 'Loading failed'),
          Column(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 44,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'تعذر تحميل بيانات التقارير',
                  'Unable to load report data',
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _loadReports,
                child: Text(
                  tr('إعادة المحاولة', 'Retry'),
                ),
              ),
            ],
          ),
        )

      else if (_borrowedReport == null ||
          _ordersReport == null)
        Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              tr(
                'اضغط عرض التقرير لتحميل البيانات',
                'Press Apply to load the report',
              ),
            ),
          ),
        )

      else ..._buildReportContent(),
    ]);
  }

  // ================= REPORT CONTENT =================

  List<Widget> _buildReportContent() {
    final borrowed = _borrowedReport!;
    final orders = _ordersReport!;

    final totalBorrowed = _intValue(
      borrowed['total_borrowed'],
    );

    final totalRequests = _intValue(
      orders['total_requests'],
    );

    final paidRequests = _intValue(
      orders['paid_requests'],
    );

    final paidAmount = _doubleValue(
      orders['paid_amount'],
    );

    final statusData = Map<String, dynamic>.from(
      orders['by_status'] as Map? ?? {},
    );

    final books = (borrowed['books'] as List? ?? [])
        .whereType<Map>()
        .map(
          (item) => Map<String, dynamic>.from(item),
        )
        .toList()
      ..sort(
        (a, b) => _intValue(b['borrowed_quantity'])
            .compareTo(
          _intValue(a['borrowed_quantity']),
        ),
      );

    final cards = [
      _statCard(
        title: tr('إجمالي الطلبات', 'Total requests'),
        value: '$totalRequests',
        icon: Icons.receipt_long_outlined,
        color: AppColors.primary,
      ),

      _statCard(
        title: tr('النسخ المستعارة', 'Borrowed copies'),
        value: '$totalBorrowed',
        icon: Icons.menu_book_rounded,
        color: AppColors.statusShipped,
      ),

      _statCard(
        title: tr('الطلبات المدفوعة', 'Paid requests'),
        value: '$paidRequests',
        icon: Icons.check_circle_outline,
        color: AppColors.statusReceived,
      ),

      _statCard(
        title: tr('إجمالي المدفوعات', 'Paid amount'),
        value: '\$${paidAmount.toStringAsFixed(2)}',
        icon: Icons.account_balance_wallet_outlined,
        color: AppColors.statusReceived,
      ),
    ];

    return [
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900
              ? 4
              : constraints.maxWidth >= 460
                  ? 2
                  : 1;

          final width =
              (constraints.maxWidth -
                      (columns - 1) * 14) /
                  columns;

          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final card in cards)
                SizedBox(
                  width: width,
                  child: card,
                ),
            ],
          );
        },
      ),

      LayoutBuilder(
        builder: (context, constraints) {
          final chart = panel(
            tr(
              'الطلبات حسب الحالة',
              'Orders by status',
            ),
            _buildStatusChart(statusData),
          );

          final summary = panel(
            tr('ملخص المدفوعات', 'Payment summary'),
            Column(
              children: [
                _summaryRow(
                  tr('إجمالي الطلبات', 'Total requests'),
                  '$totalRequests',
                ),

                _summaryRow(
                  tr('الطلبات المدفوعة', 'Paid requests'),
                  '$paidRequests',
                  color: AppColors.statusReceived,
                ),

                _summaryRow(
                  tr('إجمالي المدفوعات', 'Paid amount'),
                  '\$${paidAmount.toStringAsFixed(2)}',
                  color: AppColors.primary,
                ),
              ],
            ),
          );

          if (constraints.maxWidth < 750) {
            return Column(
              children: [
                chart,
                const SizedBox(height: 16),
                summary,
              ],
            );
          }

          return Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(child: chart),
              const SizedBox(width: 16),
              Expanded(child: summary),
            ],
          );
        },
      ),

      // ================= BORROWED BOOKS =================

      panel(
        tr(
          'الكتب الأكثر استعارة خلال الفترة',
          'Most borrowed books in period',
        ),
        books.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  tr('لا توجد بيانات', 'No data'),
                ),
              )
            : table(
                [
                  AppStrings.bookTitle,
                  AppStrings.author,
                  tr('عدد النسخ المستعارة', 'Borrowed copies'),
                ],
                [
                  for (final item in books)
                    [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (store.findBook(
                                _intValue(item['id']),
                              ) !=
                              null)
                            cover(
                              store.findBook(
                                _intValue(item['id']),
                              )!,
                              35,
                            )
                          else
                            const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.primary,
                              size: 32,
                            ),

                          const SizedBox(width: 12),

                          Text(
                            '${item['name'] ?? '—'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      Text('${item['author'] ?? '—'}'),

                      tag(
                        '${_intValue(item['borrowed_quantity'])}',
                        AppColors.primary,
                      ),
                    ],
                ],
              ),
      ),
    ];
  }

  // ================= SUMMARY ROW =================

  Widget _summaryRow(
    String label,
    String value, {
    Color color = AppColors.textPrimary,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label),
          ),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ================= STAT CARD =================

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBurgundy
                .withValues(alpha: .05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius:
                  BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  // ================= DONUT CHART =================

  Widget _buildStatusChart(
    Map<String, dynamic> data,
  ) {
    final statuses = OrderStatus.values;

    final counts = statuses.map(
      (status) => _intValue(data[status.name]),
    ).toList();

    final colors = statuses.map(
      (status) => statusColor(status),
    ).toList();

    final total = counts.fold<int>(
      0,
      (a, b) => a + b,
    );

    final chart = SizedBox(
      height: 150,
      width: 150,
      child: TweenAnimationBuilder<double>(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ),
        duration: const Duration(
          milliseconds: 800,
        ),
        curve: Curves.easeOutCubic,
        builder: (context, progress, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(150, 150),
                painter: _DonutPainter(
                  counts: counts,
                  colors: colors,
                  progress: progress,
                ),
              ),

              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$total',
                    style: const TextStyle(
                      color: AppColors.darkBurgundy,
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                    ),
                  ),

                  Text(
                    tr('طلب', 'Orders'),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    final legend = Column(
      children: [
        for (int i = 0; i < statuses.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 9,
            ),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colors[i],
                    shape: BoxShape.circle,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    statusName(statuses[i]),
                  ),
                ),

                Text(
                  '${counts[i]}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 330) {
          return Column(
            children: [
              chart,
              const SizedBox(height: 16),
              legend,
            ],
          );
        }

        return Row(
          children: [
            chart,
            const SizedBox(width: 20),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

// ================= CUSTOM DONUT PAINTER =================

class _DonutPainter extends CustomPainter {
  final List<int> counts;
  final List<Color> colors;
  final double progress;

  _DonutPainter({
    required this.counts,
    required this.colors,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    const stroke = 16.0;

    final radius =
        math.min(size.width, size.height) / 2 -
            stroke / 2;

    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.border;

    canvas.drawCircle(center, radius, paint);

    final total = counts.fold<int>(
      0,
      (sum, count) => sum + count,
    );

    if (total == 0) return;

    double start = -math.pi / 2;

    for (int i = 0; i < counts.length; i++) {
      if (counts[i] == 0) continue;

      final sweep =
          (counts[i] / total) *
              2 *
              math.pi *
              progress;

      paint.color = colors[i];

      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        paint,
      );

      start += sweep;
    }
  }

  @override
  bool shouldRepaint(
    covariant _DonutPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.counts != counts ||
        oldDelegate.colors != colors;
  }
}