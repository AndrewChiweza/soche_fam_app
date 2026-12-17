import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/payment_due.dart';
import 'admin_payment_stats_screen.dart';

class AdminPaymentsDashboard extends StatelessWidget {
  const AdminPaymentsDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_left),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Payments & Contributions",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: !isDesktop,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF00674F),
        foregroundColor: Colors.white,
        onPressed: () => _showCreatePaymentDialog(context, isDesktop),
        icon: const Icon(CupertinoIcons.add),
        label: const Text(
          "New Contribution",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('payment_dues')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text("Error loading dues: ${snapshot.error}"),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting ||
                  !snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00674F)),
                );
              }

              final docs = snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Center(
                  child: Text(
                    "No contributions created yet. Tap 'New Contribution' to create one.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              if (isDesktop) {
                return GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 80),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.7,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final due = PaymentDue.fromMap(
                      docs[index].data() as Map<String, dynamic>,
                      docs[index].id,
                    );
                    return _buildDueCard(context, due);
                  },
                );
              }

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final due = PaymentDue.fromMap(
                    docs[index].data() as Map<String, dynamic>,
                    docs[index].id,
                  );
                  return _buildDueCard(context, due);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDueCard(BuildContext context, PaymentDue due) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('payments_transactions')
          .where('paymentDueId', isEqualTo: due.id)
          .where('status', isEqualTo: 'success')
          .snapshots(),
      builder: (context, txSnapshot) {
        double totalCollected = 0.0;
        int payerCount = 0;
        if (txSnapshot.hasData) {
          payerCount = txSnapshot.data!.docs.length;
          for (var doc in txSnapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>?;
            final amt = data?['amountPaid'];
            if (amt is num) {
              totalCollected += amt.toDouble();
            }
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminPaymentStatsScreen(
                    paymentDue: due,
                    totalCollected: totalCollected,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF00674F,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          CupertinoIcons.creditcard_fill,
                          color: Color(0xFF00674F),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              due.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              due.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: "View Audit Stats",
                        icon: const Icon(
                          CupertinoIcons.graph_square_fill,
                          color: Color(0xFF00674F),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminPaymentStatsScreen(
                                paymentDue: due,
                                totalCollected: totalCollected,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: "Delete Contribution",
                        icon: const Icon(
                          CupertinoIcons.trash,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        onPressed: () async {
                          final confirmRemove = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Remove Contribution?"),
                              content: Text(
                                "Are you sure you want to completely erase '${due.title}'? This action cannot be undone.",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (confirmRemove == true) {
                            await FirebaseFirestore.instance
                                .collection('payment_dues')
                                .doc(due.id)
                                .delete();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Contribution removed successfully.",
                                ),
                                backgroundColor: Color(0xFF00674F),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TOTAL COLLECTED",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            "MWK ${totalCollected.toStringAsFixed(0)} ($payerCount paid)",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF00674F),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "TARGET / MEMBER",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            "MWK ${due.amount.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showCreatePaymentDialog(BuildContext context, bool isDesktop) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    bool isPublishing = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 560 : double.infinity,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(sheetContext).cardColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Create New Required Payment",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            CupertinoIcons.xmark_circle_fill,
                            color: Colors.grey,
                          ),
                          onPressed: () => Navigator.pop(sheetContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: titleCtrl,
                      enabled: !isPublishing,
                      decoration: InputDecoration(
                        labelText: "Payment Title (e.g., Choir Uniforms)",
                        prefixIcon: const Icon(
                          CupertinoIcons.tag,
                          color: Color(0xFF00674F),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: descCtrl,
                      enabled: !isPublishing,
                      decoration: InputDecoration(
                        labelText: "Description / Purpose",
                        prefixIcon: const Icon(
                          CupertinoIcons.doc_text,
                          color: Color(0xFF00674F),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: amountCtrl,
                      enabled: !isPublishing,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Required Amount per Member (MWK)",
                        prefixIcon: const Icon(
                          CupertinoIcons.money_dollar_circle,
                          color: Color(0xFF00674F),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) => double.tryParse(v ?? '') == null
                          ? "Enter a valid amount"
                          : null,
                    ),
                    const SizedBox(height: 24),
                    isPublishing
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Column(
                                children: [
                                  CircularProgressIndicator(
                                    color: Color(0xFF00674F),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Publishing & sending push alerts...",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00674F),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;
                                setSheetState(() => isPublishing = true);
                                final title = titleCtrl.text.trim();
                                final desc = descCtrl.text.trim();
                                final amount = double.parse(
                                  amountCtrl.text.trim(),
                                );
                                // 1. Save required contribution to payment_dues
                                await FirebaseFirestore.instance
                                    .collection('payment_dues')
                                    .add({
                                      'title': title,
                                      'description': desc,
                                      'amount': amount,
                                      'createdAt': Timestamp.now(),
                                      'dueDate': Timestamp.fromDate(
                                        DateTime.now().add(
                                          const Duration(days: 30),
                                        ),
                                      ),
                                    });
                                // 2. Log into announcements feed for live bell badge & Notifications screen
                                await FirebaseFirestore.instance
                                    .collection('announcements')
                                    .add({
                                      'title': 'New Contribution: $title',
                                      'message':
                                          'Amount Required: MWK ${amount.toStringAsFixed(0)}. $desc',
                                      'createdAt': Timestamp.now(),
                                      'type': 'payment_due',
                                    });
                                // 3. Send lock-screen push alert via Render
                                bool pushSent = false;
                                try {
                                  final response = await http
                                      .post(
                                        Uri.parse(
                                          'https://soche-fam-backend.onrender.com/api/notify-members',
                                        ),
                                        headers: {
                                          'Content-Type': 'application/json',
                                        },
                                        body: jsonEncode({
                                          'title': 'New Contribution: $title',
                                          'body':
                                              'MWK ${amount.toStringAsFixed(0)} required — $desc',
                                          'type': 'payment_due',
                                        }),
                                      )
                                      .timeout(const Duration(seconds: 60));
                                  if (response.statusCode == 200) {
                                    pushSent = true;
                                  }
                                } catch (e) {
                                  debugPrint(
                                    'Broadcast notification error: $e',
                                  );
                                }
                                if (!sheetContext.mounted) return;
                                Navigator.pop(sheetContext);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      pushSent
                                          ? 'Contribution published & push notification sent to all members!'
                                          : 'Contribution saved, but push notification timed out.',
                                    ),
                                    backgroundColor: pushSent
                                        ? Colors.green
                                        : Colors.orange,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(CupertinoIcons.paperplane_fill),
                              label: const Text(
                                "Publish Required Payment",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
