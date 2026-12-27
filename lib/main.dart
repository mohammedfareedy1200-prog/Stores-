import 'package:flutter/material.dart';

void main() => runApp(const AccountingApp());

class AccountingApp extends StatelessWidget {
  const AccountingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'دفتر الحسابات',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: LedgerScreen(),
      ),
    );
  }
}

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final List<dynamic> _entries = [];
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isIncome = true;

  double get _balance => _entries.fold<double>(0.0, (sum, item) {
        final amount = (item['amount'] as num).toDouble();
        return sum + (item['isIncome'] == true ? amount : -amount);
      });

  void _addEntry() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (title.isEmpty || amount <= 0) return;

    setState(() {
      _entries.insert(0, {'title': title, 'amount': amount, 'isIncome': _isIncome});
    });
    _titleController.clear();
    _amountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دفتر الحسابات السريع')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الرصيد الحالي:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      _balance.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _balance >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'البيان / اسم العميل', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'المبلغ', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('مقبوضات (+)'),
                  selected: _isIncome,
                  onSelected: (_) => setState(() => _isIncome = true),
                ),
                const SizedBox(width: 4),
                ChoiceChip(
                  label: const Text('مدفوعات (-)'),
                  selected: !_isIncome,
                  onSelected: (_) => setState(() => _isIncome = false),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addEntry,
                icon: const Icon(Icons.add),
                label: const Text('تسجيل القيد'),
              ),
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: _entries.length,
                itemBuilder: (context, index) {
                  final item = _entries[index];
                  final isIncome = item['isIncome'] == true;
                  return ListTile(
                    leading: Icon(
                      isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                    title: Text(item['title'].toString()),
                    trailing: Text(
                      '${isIncome ? '+' : '-'}${item['amount']}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isIncome ? Colors.green : Colors.red,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
