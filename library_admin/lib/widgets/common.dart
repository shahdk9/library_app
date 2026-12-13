import '../app.dart';

String tr(String ar, String en) => AppStrings.isArabic ? ar : en;
String day(DateTime d) => '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
String statusName(OrderStatus s) => [AppStrings.statusPending, AppStrings.statusShipped, AppStrings.statusReceived][s.index];
Color statusColor(OrderStatus s) => [AppColors.statusPending, AppColors.statusShipped, AppColors.statusReceived][s.index];
String approvalName(Approval a) => [tr('بانتظار الموافقة', 'Awaiting approval'), tr('مقبول', 'Accepted'), tr('مرفوض', 'Rejected')][a.index];

void toast(BuildContext c, String text) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

Widget page(List<Widget> children) => ListView(
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      children: [for (final w in children) Padding(padding: const EdgeInsets.only(bottom: AppSizes.md), child: w)],
    );

Widget panel(String title, Widget child) => Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: AppSizes.md),
          child,
        ]),
      ),
    );

Widget stats(Map<String, num> values) => Wrap(spacing: 16, runSpacing: 16, children: [
      for (final e in values.entries)
        SizedBox(
          width: 190,
          child: panel(e.key, Text('${e.value}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary))),
        ),
    ]);

Widget bars(Map<String, num> data) {
  final top = data.values.fold<num>(1, (a, b) => a > b ? a : b);
  if (data.isEmpty) return Text(tr('لا توجد بيانات', 'No data'));
  return Column(children: [
    for (final e in data.entries)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          SizedBox(width: 130, child: Text(e.key, overflow: TextOverflow.ellipsis)),
          Expanded(child: LinearProgressIndicator(value: e.value / top, minHeight: 14, borderRadius: BorderRadius.circular(7), backgroundColor: AppColors.border)),
          SizedBox(width: 40, child: Text('${e.value}', textAlign: TextAlign.end)),
        ]),
      ),
  ]);
}

Widget table(List<String> columns, List<List<Widget>> rows) => rows.isEmpty
    ? Text(tr('لا توجد بيانات', 'No data'))
    : LayoutBuilder(
        builder: (_, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              columns: [for (final c in columns) DataColumn(label: Text(c))],
              rows: [for (final r in rows) DataRow(cells: [for (final w in r) DataCell(w)])],
            ),
          ),
        ),
      );

Widget tag(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: .15), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );

Widget stockTag(BookModel b) => !b.isAvailable
    ? tag(AppStrings.outOfStock, AppColors.statusUnpaid)
    : b.quantity <= Store.lowStock
        ? tag(tr('مخزون منخفض', 'Low stock'), AppColors.statusPending)
        : tag(tr('متوفر', 'Available'), AppColors.statusReceived);

Widget cover(String? path, [double width = 40]) {
  Widget fallback(_, _, _) => Icon(Icons.menu_book, size: width);
  if (path == null || path.isEmpty) return Icon(Icons.menu_book, size: width);
  return ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: path.startsWith('http')
        ? Image.network(path, width: width, height: width * 1.4, fit: BoxFit.cover, errorBuilder: fallback)
        : Image.asset(path, width: width, height: width * 1.4, fit: BoxFit.cover, errorBuilder: fallback),
  );
}

class Field {
  Field(this.label, this.value, {this.type = String, this.options, this.lines = 1});
  final String label;
  String value;
  final Type type;
  final Map<String, String>? options;
  final int lines;
}

/// Validated form dialog. Returns true when saved; read results from [fields].
Future<bool> editDialog(BuildContext context, String title, List<Field> fields) async {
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
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final f in fields)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: f.options != null
                      ? DropdownButtonFormField<String>(
                          initialValue: f.value,
                          isExpanded: true,
                          decoration: InputDecoration(labelText: f.label),
                          items: [for (final o in f.options!.entries) DropdownMenuItem(value: o.key, child: Text(o.value))],
                          onChanged: (v) => f.value = v!,
                        )
                      : TextFormField(
                          initialValue: f.value,
                          maxLines: f.lines,
                          decoration: InputDecoration(labelText: f.label),
                          onChanged: (v) => f.value = v,
                          validator: (v) {
                            final text = (v ?? '').trim();
                            if (text.isEmpty) return AppStrings.requiredField;
                            final number = f.type == int ? int.tryParse(text) : f.type == double ? double.tryParse(text) : 0;
                            return number == null || number < 0 || !number.isFinite ? tr('رقم غير صالح', 'Invalid number') : null;
                          },
                        ),
                ),
            ]),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppStrings.cancel)),
        ElevatedButton(onPressed: () {
          if (form.currentState!.validate()) Navigator.pop(c, true);
        }, child: Text(AppStrings.save)),
      ],
    ),
  );
  return saved ?? false;
}

Future<bool> confirmDelete(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${AppStrings.delete}: $name'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppStrings.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: Text(AppStrings.delete)),
        ],
      ),
    ) ??
    false;
