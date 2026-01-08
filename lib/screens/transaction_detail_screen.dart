import 'package:flutter/material.dart';
import 'package:neobudget/models/transaction.dart';
import 'package:neobudget/screens/add_transaction_screen.dart';
import 'package:neobudget/services/transaction_service.dart';
import 'package:neobudget/utils/colors.dart';
import 'package:neobudget/utils/constants.dart';

class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;
  final Function()? onTransactionUpdated;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
    this.onTransactionUpdated,
  });

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  final TransactionService _transactionService = TransactionService.instance;
  late Future<Transaction?> _transactionFuture;

  @override
  void initState() {
    super.initState();
    _loadTransaction();
  }

  void _loadTransaction() {
    _transactionFuture = _transactionService.getTransaction(widget.transactionId);
  }

  void _editTransaction(Transaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddTransactionScreen(
          transactionToEdit: transaction,
          onTransactionAdded: () {
            _loadTransaction();
            if (widget.onTransactionUpdated != null) {
              widget.onTransactionUpdated!();
            }
          },
        ),
      ),
    );
  }

  Future<void> _deleteTransaction() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi'),
        content: const Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _transactionService.deleteTransaction(widget.transactionId);

        if (widget.onTransactionUpdated != null) {
          widget.onTransactionUpdated!();
        }

        if (!mounted) return; 
        Navigator.of(context).pop();

        if (!mounted) return; 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi berhasil dihapus'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (e) {
        if (!mounted) return; 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  IconData _getCategoryIcon(String category) {
    final iconData = AppConstants.transactionIcons.firstWhere(
      (item) => item['category'] == category,
      orElse: () => {'icon': 'category'},
    )['icon'] as String;

    switch (iconData) {
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'movie':
        return Icons.movie;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'receipt':
        return Icons.receipt;
      case 'work':
        return Icons.work;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'trending_up':
        return Icons.trending_up;
      case 'redeem':
        return Icons.redeem;
      case 'computer':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final transaction = await _transactionFuture;
              if (transaction != null) {
                _editTransaction(transaction);
              }
            },
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error),
            onPressed: _deleteTransaction,
            tooltip: 'Hapus',
          ),
        ],
      ),
      body: FutureBuilder<Transaction?>(
        future: _transactionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Transaksi tidak ditemukan',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Kembali'),
                  ),
                ],
              ),
            );
          }

          final transaction = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Transaction Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: transaction.type == 'income'
                                ? AppColors.incomeColor.withValues(alpha: 0.1)
                                : AppColors.expenseColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            _getCategoryIcon(transaction.category),
                            size: 32,
                            color: transaction.type == 'income'
                                ? AppColors.incomeColor
                                : AppColors.expenseColor,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Title
                        Text(
                          transaction.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 8),

                        // Amount
                        Text(
                          transaction.type == 'income'
                              ? '+ ${transaction.formattedAmount}'
                              : '- ${transaction.formattedAmount}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: transaction.type == 'income'
                                ? AppColors.incomeColor
                                : AppColors.expenseColor,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Type Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: transaction.type == 'income'
                                ? AppColors.incomeColor.withValues(alpha: 0.1)
                                : AppColors.expenseColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            transaction.type == 'income' ? 'PEMASUKAN' : 'PENGELUARAN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: transaction.type == 'income'
                                  ? AppColors.incomeColor
                                  : AppColors.expenseColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Details Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Transaksi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildDetailItem(
                          'Kategori',
                          transaction.category,
                          Icons.category,
                        ),

                        const Divider(),

                        _buildDetailItem(
                          'Tanggal',
                          transaction.formattedDate,
                          Icons.calendar_today,
                        ),

                        const Divider(),

                        _buildDetailItem(
                          'Waktu',
                          transaction.formattedTime,
                          Icons.access_time,
                        ),

                        const Divider(),

                        _buildDetailItem(
                          'Dibuat Pada',
                          transaction.formattedDateTime,
                          Icons.schedule,
                        ),
                      ],
                    ),
                  ),
                ),

                // Description Card (if exists)
                if (transaction.description.isNotEmpty) ...[
                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Deskripsi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            transaction.description,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
