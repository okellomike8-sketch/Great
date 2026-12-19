

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'canteen_catalog.dart';

// ==========================================
// 4. NEW TRANSACTION PAGE
// ==========================================
class NewTransactionPage extends StatefulWidget {
  const NewTransactionPage({super.key});

  @override
  State<NewTransactionPage> createState() => _NewTransactionPageState();
}

class _NewTransactionPageState extends State<NewTransactionPage> {
  final inmateIdController = TextEditingController();
  final amountController = TextEditingController();
  final referenceController = TextEditingController();
  String? selectedType = 'Deposit (Trust Fund)';
  bool isLoading = false;

  @override
  void dispose() {
    inmateIdController.dispose();
    amountController.dispose();
    referenceController.dispose();
    super.dispose();
  }

  Future<void> saveTransaction() async {
    final inmateId = inmateIdController.text.trim().toUpperCase();
    if (inmateId.isEmpty || amountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in Inmate ID and Amount')),
      );
      return;
    }

    final double? amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final inmateDoc = await FirebaseFirestore.instance
          .collection('inmates')
          .doc(inmateId)
          .get();

      if (!inmateDoc.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Inmate ID "$inmateId" is not registered.')),
          );
        }
        return;
      }

      final isDeposit = (selectedType ?? '').contains('Deposit');
      if (!isDeposit) {
        final txSnapshot = await FirebaseFirestore.instance
            .collection('inmate_transactions')
            .where('inmateId', isEqualTo: inmateId)
            .get();

        double currentBalance = 0.0;
        for (var doc in txSnapshot.docs) {
          final data = doc.data();
          final txAmt = (data['amount'] ?? 0).toDouble();
          final txType = (data['transactionType'] ?? '').toString();
          currentBalance += txType.contains('Deposit') ? txAmt : -txAmt;
        }

        if (amount > currentBalance) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Insufficient funds! Balance: UGX ${currentBalance.toStringAsFixed(0)}'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      await FirebaseFirestore.instance.collection('inmate_transactions').add({
        'inmateId': inmateId,
        'transactionType': selectedType,
        'amount': amount,
        'reference': referenceController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction saved successfully!')),
        );
        inmateIdController.clear();
        amountController.clear();
        referenceController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Inmate Transaction'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: inmateIdController, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Inmate ID', border: OutlineInputBorder(), prefixIcon: Icon(Icons.badge))),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: const InputDecoration(labelText: 'Transaction Type', border: OutlineInputBorder(), prefixIcon: Icon(Icons.swap_horiz)),
              items: ['Deposit (Trust Fund)', 'Withdrawal (Commissary)', 'Court Fine', 'Restitution', 'Medical Copay']
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (val) => setState(() => selectedType = val),
            ),
            const SizedBox(height: 15),
            TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (UGX)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.money))),
            const SizedBox(height: 15),
            TextField(controller: referenceController, decoration: const InputDecoration(labelText: 'Reference / Depositor Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.receipt_long))),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(onPressed: saveTransaction, icon: const Icon(Icons.save), label: const Text('RECORD TRANSACTION'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 5. INMATE BALANCE PAGE
// ==========================================
class PrisonerBalancePage extends StatefulWidget {
  const PrisonerBalancePage({super.key});

  @override
  State<PrisonerBalancePage> createState() => _PrisonerBalancePageState();
}

class _PrisonerBalancePageState extends State<PrisonerBalancePage> {
  final searchController = TextEditingController();
  String searchedId = "";
  String inmateName = "";
  double currentBalance = 0.0;
  bool isLoading = false;
  bool hasSearched = false;
  List<QueryDocumentSnapshot> foundTransactions = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> searchInmateBalance() async {
    final queryId = searchController.text.trim().toUpperCase();
    if (queryId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an Inmate ID')));
      return;
    }

    setState(() {
      isLoading = true;
      hasSearched = true;
      searchedId = queryId;
      inmateName = "";
      currentBalance = 0.0;
      foundTransactions = [];
    });

    try {
      final inmateDoc = await FirebaseFirestore.instance.collection('inmates').doc(searchedId).get();
      if (inmateDoc.exists) {
        inmateName = inmateDoc.data()?['fullName'] ?? '';
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('inmate_transactions')
          .where('inmateId', isEqualTo: searchedId)
          .orderBy('timestamp', descending: true)
          .get();

      double tempBalance = 0.0;
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final amount = (data['amount'] ?? 0).toDouble();
        final type = (data['transactionType'] ?? '').toString();
        tempBalance += type.contains('Deposit') ? amount : -amount;
      }

      if (mounted) {
        setState(() {
          currentBalance = tempBalance;
          foundTransactions = snapshot.docs;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inmate Balance'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Enter Inmate ID (e.g., P001)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.search)),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: isLoading ? null : searchInmateBalance,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20)),
                  child: const Text('Check'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (isLoading) const CircularProgressIndicator(),
            if (!isLoading && hasSearched) ...[
              Card(
                elevation: 4,
                color: currentBalance >= 0 ? Colors.green.shade50 : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(inmateName.isNotEmpty ? '$searchedId - $inmateName' : 'Inmate ID: $searchedId', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),

Text('Current Balance', style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
Text(
'UGX ${currentBalance.toStringAsFixed(0)}',
style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: currentBalance >= 0 ? Colors.green.shade800 : Colors.red.shade800),
),
],
),
),
),
const SizedBox(height: 20),
const Align(alignment: Alignment.centerLeft, child: Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
const SizedBox(height: 10),
Expanded(
child: foundTransactions.isEmpty
? const Center(child: Text('No transactions found.'))
: ListView.builder(
itemCount: foundTransactions.length,
itemBuilder: (context, index) {
final data = foundTransactions[index].data() as Map<String, dynamic>;
final isDeposit = (data['transactionType'] ?? '').toString().contains('Deposit');
final amt = (data['amount'] ?? 0).toDouble();
return ListTile(
leading: Icon(isDeposit ? Icons.arrow_downward : Icons.arrow_upward, color: isDeposit ? Colors.green : Colors.red),
title: Text(data['transactionType'] ?? 'Unknown'),
subtitle: Text('Ref: ${data['reference'] ?? 'N/A'}'),
trailing: Text('${isDeposit ? '+' : '-'}UGX ${amt.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: isDeposit ? Colors.green : Colors.red)),
);
},
),
),
],
],
),
),
);
}
}
// ==========================================
// 6. PRISON CANTEEN PAGE
// ==========================================
class CommissaryPage extends StatefulWidget {
  const CommissaryPage({super.key});

  @override
  State<CommissaryPage> createState() => _CommissaryPageState();
}

class _CommissaryPageState extends State<CommissaryPage> {
  final inmateIdController = TextEditingController();
  bool isProcessing = false;
  String searchQuery = '';
  String selectedCategory = 'All';

  final Map<String, int> cart = {};

  final List<String> categories = [
    'All',
    'Food & Ingredients',
    'Personal Care',
    'Soaps & Cleaning',
    'Oral Care',
    'Clothing & Footwear',
    'Kitchenware & Household',
    'Stationery & Misc',
  ];

  double get totalAmount {
    double total = 0.0;
    for (var item in PrisonCanteenCatalog) {
      final name = item['name'] as String;
      final qty = cart[name] ?? 0;
      total += (item['price'] as double) * qty;
    }
    return total;
  }

  @override
  void dispose() {
    inmateIdController.dispose();
    super.dispose();
  }

  Future<void> checkoutCommissary() async {
    final inmateId = inmateIdController.text.trim().toUpperCase();
    if (inmateId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an Inmate ID to checkout')),
      );
      return;
    }
    if (totalAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one item to the cart')),
      );
      return;
    }

    setState(() => isProcessing = true);

    try {
      final inmateDoc = await FirebaseFirestore.instance
          .collection('inmates')
          .doc(inmateId)
          .get();

      if (!inmateDoc.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Inmate ID "$inmateId" not found.')),
          );
        }
        return;
      }

      final txSnapshot = await FirebaseFirestore.instance
          .collection('inmate_transactions')
          .where('inmateId', isEqualTo: inmateId)
          .get();

      double balance = 0.0;
      for (var doc in txSnapshot.docs) {
        final data = doc.data();
        final amt = (data['amount'] ?? 0).toDouble();
        final type = (data['transactionType'] ?? '').toString();
        balance += type.contains('Deposit') ? amt : -amt;
      }

      if (totalAmount > balance) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Insufficient balance (UGX ${balance.toStringAsFixed(0)})'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final summary = cart.entries
          .where((e) => e.value > 0)
          .map((e) => '${e.key} x${e.value}')
          .join(', ');

      await FirebaseFirestore.instance.collection('inmate_transactions').add({
        'inmateId': inmateId,
        'transactionType': 'Withdrawal (Prison Canteen)',
        'amount': totalAmount,
        'reference': summary,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prison Canteen purchase completed!')),
        );
        setState(() {
          cart.clear();
          inmateIdController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = PrisonCanteenCatalog.where((item) {
      final matchesCategory =
          selectedCategory == 'All' || item['category'] == selectedCategory;
      final matchesSearch = item['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prison Canteen'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inmateIdController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Inmate ID',
                      prefixIcon: Icon(Icons.badge),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search item...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (val) => setState(() => searchQuery = val.trim()),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: categories.length,
              itemBuilder: (context, idx) {
                final cat = categories[idx];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selectedCategory == cat,
                    onSelected: (_) => setState(() => selectedCategory = cat),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                final name = item['name'] as String;
                final price = item['price'] as double;
                final qty = cart[name] ?? 0;

                return ListTile(
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('UGX ${price.toStringAsFixed(0)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: qty > 0
                            ? () => setState(() => cart[name] = qty - 1)
                            : null,
                      ),
                      Text('$qty', style: const TextStyle(fontSize: 16)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.blue),
                        onPressed: () => setState(() => cart[name] = qty + 1),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blueGrey.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: UGX ${totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: isProcessing ? null : checkoutCommissary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.shopping_cart_checkout),
                  label: Text(isProcessing ? 'Processing...' : 'Checkout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================

// ==========================================
// 7. TRANSACTION HISTORY PAGE
// ==========================================
class TransactionHistoryPage extends StatelessWidget {
  const TransactionHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('inmate_transactions')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No transactions recorded yet.'));

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final isDeposit = (data['transactionType'] ?? '').toString().contains('Deposit');
              final amount = (data['amount'] ?? 0).toDouble();

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isDeposit ? Colors.green.shade100 : Colors.red.shade100,
                  child: Icon(isDeposit ? Icons.arrow_downward : Icons.arrow_upward, color: isDeposit ? Colors.green : Colors.red),
                ),
                title: Text('${data['inmateId']} • ${data['transactionType']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Ref: ${data['reference'] ?? 'N/A'}'),
                trailing: Text(
                  '${isDeposit ? '+' : '-'}UGX ${amount.toStringAsFixed(0)}',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isDeposit ? Colors.green.shade800 : Colors.red.shade800),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// 8. REPORTS PAGE
// ==========================================
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Financial Reports'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('inmate_transactions').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          double totalDeposits = 0.0;
          double totalWithdrawals = 0.0;
          int transactionCount = snapshot.data!.docs.length;

          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final amt = (data['amount'] ?? 0).toDouble();
            final type = (data['transactionType'] ?? '').toString();
            if (type.contains('Deposit')) {
              totalDeposits += amt;

} else {
totalWithdrawals += amt;
}
}
final netTrustBalance = totalDeposits - totalWithdrawals;
return SingleChildScrollView(
padding: const EdgeInsets.all(16.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
_buildReportCard('Total Deposits', totalDeposits, Colors.green),
const SizedBox(height: 12),
_buildReportCard('Total Withdrawals & Fines', totalWithdrawals, Colors.red),
const SizedBox(height: 12),
_buildReportCard('Net Prison Trust Balance', netTrustBalance, Colors.blue),
const SizedBox(height: 20),
Card(
child: ListTile(
leading: const Icon(Icons.receipt, color: Colors.blue),
title: const Text('Total Recorded Transactions'),
trailing: Text('$transactionCount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
),
),
],
),
);
},
),
);
}
Widget _buildReportCard(String title, double amount, MaterialColor color) {
return Card(
color: color.shade50,
elevation: 3,
child: Padding(
padding: const EdgeInsets.all(20.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(title, style: TextStyle(fontSize: 16, color: color.shade900)),
const SizedBox(height: 8),
Text(
'UGX ${amount.toStringAsFixed(0)}',
style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color.shade800),
),
],
),
),
);
}
}
