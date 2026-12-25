import 'package:flutter/material.dart';
import 'package:library_app/core/constants/app_sizes.dart';
import 'package:library_app/core/theme/app_colors.dart';
import 'package:library_app/core/theme/app_strings.dart';
import 'package:library_app/models/book_model.dart';
import 'package:library_app/models/order_model.dart';
import 'package:library_app/state/admin_store.dart';

String tr(String ar, String en) {
  return AppStrings.isArabic ? ar : en;
}

String day(DateTime d) {
  return '${d.year}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

String statusName(OrderStatus s) {
  switch (s) {
    case OrderStatus.preparing:
      return AppStrings.statusPreparing;

    case OrderStatus.sent:
      return AppStrings.statusSent;

    case OrderStatus.received:
      return AppStrings.statusReceived;

    case OrderStatus.cancelled:
      return AppStrings.statusCancelled;
  }
}

Color statusColor(OrderStatus s) {
  switch (s) {
    case OrderStatus.preparing:
      return AppColors.statusPending;

    case OrderStatus.sent:
      return AppColors.statusShipped;

    case OrderStatus.received:
      return AppColors.statusReceived;

    case OrderStatus.cancelled:
      return AppColors.statusUnpaid;
  }
}

void toast(BuildContext c, String text) {
  ScaffoldMessenger.of(c).showSnackBar(
    SnackBar(content: Text(text)),
  );
}

Widget page(List<Widget> children) {
  return ListView(
    padding: const EdgeInsets.all(AppSizes.pagePadding),
    children: [
      for (final w in children)
        Padding(
          padding: const EdgeInsets.only(
            bottom: AppSizes.md,
          ),
          child: w,
        ),
    ],
  );
}

Widget panel(String title, Widget child) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.md),
          child,
        ],
      ),
    ),
  );
}

Widget stats(Map<String, num> values) {
  return Wrap(
    spacing: 16,
    runSpacing: 16,
    children: [
      for (final e in values.entries)
        SizedBox(
          width: 190,
          child: panel(
            e.key,
            Text(
              '${e.value}',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
    ],
  );
}

Widget bars(Map<String, num> data) {
  if (data.isEmpty) {
    return Text(tr('لا توجد بيانات', 'No data'));
  }

  final top = data.values.fold<num>(
    1,
    (a, b) => a > b ? a : b,
  );

  return Column(
    children: [
      for (final e in data.entries)
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 6,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  e.key,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: e.value / top,
                  minHeight: 14,
                  borderRadius: BorderRadius.circular(7),
                  backgroundColor: AppColors.border,
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${e.value}',
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

Widget table(
  List<String> columns,
  List<List<Widget>> rows,
) {
  if (rows.isEmpty) {
    return Text(tr('لا توجد بيانات', 'No data'));
  }

  return LayoutBuilder(
    builder: (_, box) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: box.maxWidth,
        ),
        child: DataTable(
          columns: [
            for (final c in columns)
              DataColumn(label: Text(c)),
          ],
          rows: [
            for (final r in rows)
              DataRow(
                cells: [
                  for (final w in r)
                    DataCell(w),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}

Widget tag(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 3,
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    ),
  );
}

Widget stockTag(BookModel b) {
  if (!b.isAvailable) {
    return tag(
      AppStrings.outOfStock,
      AppColors.statusUnpaid,
    );
  }

  if (b.quantity <= Store.lowStock) {
    return tag(
      tr('مخزون منخفض', 'Low stock'),
      AppColors.statusPending,
    );
  }

  return tag(
    tr('متوفر', 'Available'),
    AppColors.statusReceived,
  );
}

Widget cover(String? path, [double width = 40]) {
  Widget fallback(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return Icon(Icons.menu_book, size: width);
  }

  if (path == null || path.isEmpty) {
    return Icon(Icons.menu_book, size: width);
  }

  return ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: path.startsWith('http')
        ? Image.network(
            path,
            width: width,
            height: width * 1.4,
            fit: BoxFit.cover,
            errorBuilder: fallback,
          )
        : Image.asset(
            path,
            width: width,
            height: width * 1.4,
            fit: BoxFit.cover,
            errorBuilder: fallback,
          ),
  );
}

class Field {
  Field(
    this.label,
    this.value, {
    this.type = String,
    this.options,
    this.lines = 1,
    this.required = true,
    this.min = 0,
  });

  final String label;
  String value;
  final Type type;
  final Map<String, String>? options;
  final int lines;
  final bool required;
  final num min;
}

Future<bool> editDialog(
  BuildContext context,
  String title,
  List<Field> fields,
) async {
  final form = GlobalKey<FormState>();

  final saved = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 440,
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final f in fields)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 12,
                    ),
                    child: f.options != null
                        ? DropdownButtonFormField<String>(
                            initialValue: f.value,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: f.label,
                            ),
                            items: [
                              for (final o
                                  in f.options!.entries)
                                DropdownMenuItem(
                                  value: o.key,
                                  child: Text(o.value),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                f.value = v;
                              }
                            },
                          )
                        : TextFormField(
                            initialValue: f.value,
                            maxLines: f.lines,
                            keyboardType: f.type == int
                                ? TextInputType.number
                                : f.type == double
                                    ? const TextInputType
                                        .numberWithOptions(
                                        decimal: true,
                                      )
                                    : TextInputType.text,
                            decoration: InputDecoration(
                              labelText: f.label,
                            ),
                            onChanged: (v) {
                              f.value = v;
                            },
                            validator: (v) {
                              final text = (v ?? '').trim();

                              if (text.isEmpty) {
                                return f.required
                                    ? AppStrings.requiredField
                                    : null;
                              }

                              if (f.type == int ||
                                  f.type == double) {
                                final num? number =
                                    f.type == int
                                        ? int.tryParse(text)
                                        : double.tryParse(text);

                                if (number == null ||
                                    !number.isFinite ||
                                    number < f.min) {
                                  return tr(
                                    'رقم غير صالح',
                                    'Invalid number',
                                  );
                                }
                              }

                              return null;
                            },
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(AppStrings.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (form.currentState!.validate()) {
              Navigator.pop(c, true);
            }
          },
          child: Text(AppStrings.save),
        ),
      ],
    ),
  );

  return saved ?? false;
}

Future<bool> confirmDelete(
  BuildContext context,
  String name,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('${AppStrings.delete}: $name'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(AppStrings.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(AppStrings.delete),
        ),
      ],
    ),
  );

  return result ?? false;
}