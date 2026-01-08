import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:neobudget/services/auth_service.dart';
import 'package:neobudget/services/transaction_service.dart';
import 'package:neobudget/utils/colors.dart';
import 'package:neobudget/utils/constants.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final TransactionService _transactionService = TransactionService.instance;
  final AuthService _authService = AuthService.instance;

  late Future<Map<String, dynamic>> _summaryFuture;

  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _summaryFuture = _getFinancialSummary();
  }

  Future<Map<String, dynamic>> _getFinancialSummary() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user == null) return {};

      return await _transactionService.getFinancialSummary(
        user.id!,
        startDate: _dateRange.start,
        endDate: _dateRange.end,
      );
    } catch (e) {
      throw Exception('Failed to get financial summary: $e');
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: _dateRange,
    );

    if (picked != null && picked != _dateRange) {
      setState(() {
        _dateRange = picked;
        _summaryFuture = _getFinancialSummary();
      });
    }
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      )),
                  const SizedBox(height: 4),
                  Text(value,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(Map<String, double> categoryExpenses, double totalExpense) {
    final entries = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart,
              size: 64,
              color: AppColors.textTertiary,
            ),
            SizedBox(height: 16),
            Text(
              'Tidak ada data pengeluaran',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    // Cari kategori dengan pengeluaran terbesar
    final maxExpense = entries.first.value;

    return PieChart(
      PieChartData(
        sections: entries.asMap().entries.map((entry) {
          final idx = entry.key;
          final categoryEntry = entry.value;
          final amount = categoryEntry.value;
          final percentage = totalExpense > 0
              ? (amount / totalExpense * 100).toStringAsFixed(1)
              : '0';

          // Jika kategori terbesar, beri radius lebih besar
          final isMax = amount == maxExpense;
          final radius = isMax ? 70.0 : 60.0;

          return PieChartSectionData(
            color: Color(
                AppConstants.chartColors[idx % AppConstants.chartColors.length]['color']),
            value: amount,
            title: '$percentage%',
            radius: radius,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
        centerSpaceRadius: 40,
        sectionsSpace: 2,
      ),
    );
  }

  Widget _buildCategoryList(Map<String, double> categoryExpenses, double totalExpense) {
    final entries = categoryExpenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (entries.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada data pengeluaran',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return Column(
      children: entries.map((entry) {
        final category = entry.key;
        final amount = entry.value;
        final percentage = totalExpense > 0 ? (amount / totalExpense * 100) : 0;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Color(AppConstants.chartColors[
                      entries.indexOf(entry) % AppConstants.chartColors.length]['color']),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rp ${NumberFormat('#,##0', 'id_ID').format(amount)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analisis Pengeluaran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDateRange,
            tooltip: 'Pilih Rentang Waktu',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _summaryFuture = _getFinancialSummary();
          });
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Card
                Card(
                  child: InkWell(
                    onTap: _selectDateRange,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Rentang Waktu',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${DateFormat('dd MMM yyyy').format(_dateRange.start)} - '
                                  '${DateFormat('dd MMM yyyy').format(_dateRange.end)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Financial Summary
                FutureBuilder<Map<String, dynamic>>(
                  future: _summaryFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(
                                Icons.error,
                                color: AppColors.error,
                                size: 40,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Gagal memuat data analisis',
                                style: TextStyle(color: AppColors.error),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final data = snapshot.data ?? {};
                    final totalExpense = data['totalExpense'] ?? 0.0;
                    final categoryExpenses = Map<String, double>.from(data['categoryExpenses'] ?? {});

                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                'Total Pengeluaran',
                                'Rp ${NumberFormat('#,##0', 'id_ID').format(totalExpense)}',
                                AppColors.expenseColor,
                                Icons.arrow_downward,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                'Kategori',
                                '${categoryExpenses.length}',
                                AppColors.accent,
                                Icons.category,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Category Analysis
                        if (categoryExpenses.isNotEmpty) ...[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Distribusi Pengeluaran',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Berdasarkan kategori',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    height: 200,
                                    child: _buildCategoryChart(categoryExpenses, totalExpense),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Detail Kategori',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildCategoryList(categoryExpenses, totalExpense),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.bar_chart,
                                    size: 64,
                                    color: AppColors.textTertiary,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Belum ada data pengeluaran',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Mulai tambahkan transaksi pengeluaran untuk melihat analisis',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
