import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:neobudget/models/user.dart';
import 'package:neobudget/models/transaction.dart';
import 'package:neobudget/screens/add_transaction_screen.dart';
import 'package:neobudget/screens/analysis_screen.dart';
import 'package:neobudget/screens/profile_screen.dart';
import 'package:neobudget/screens/transaction_detail_screen.dart';
import 'package:neobudget/services/auth_service.dart';
import 'package:neobudget/services/transaction_service.dart';
import 'package:neobudget/widgets/transaction_card.dart';
import 'package:neobudget/utils/colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TransactionService _transactionService = TransactionService.instance;
  final AuthService _authService = AuthService.instance;

  Future<Map<String, dynamic>>? _summaryFuture;
  Future<List<Transaction>>? _transactionsFuture;
  bool _isLoading = true;
  int _selectedIndex = 0;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    try {
      _currentUser = await _authService.getCurrentUser();

      if (_currentUser != null && _currentUser!.id != null) {
        _summaryFuture =
            _transactionService.getFinancialSummary(_currentUser!.id!);
        _transactionsFuture = _transactionService.getRecentTransactions(
          _currentUser!.id!,
          limit: 5,
        );
      } else {
        _summaryFuture = Future.value({});
        _transactionsFuture = Future.value([]);
      }
    } catch (e) {
      _summaryFuture = Future.value({});
      _transactionsFuture = Future.value([]);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildGreetingHeader() {
    final name = _currentUser?.name ?? 'Pengguna';
    final profileImage = _currentUser?.profileImage;

    return Row(
      children: [
        GestureDetector(
          onTap: _navigateToProfile,
          child: CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            backgroundImage: profileImage != null && profileImage.isNotEmpty
                ? NetworkImage(profileImage) as ImageProvider
                : null,
            child: profileImage == null || profileImage.isEmpty
                ? Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hai 👋',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
        _navigateToAnalysis();
        break;
      case 1:
        _navigateToProfile();
        break;
    }
  }

  void _navigateToAddTransaction() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          onTransactionAdded: _loadData,
        ),
      ),
    )
        .then((_) {
      if (mounted) {
        setState(() => _selectedIndex = 0);
      }
    });
  }

  void _navigateToAnalysis() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(builder: (_) => const AnalysisScreen()),
    )
        .then((_) {
      if (mounted) {
        setState(() => _selectedIndex = 0);
      }
    });
  }

  void _navigateToProfile() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    )
        .then((_) {
      if (mounted) {
        setState(() => _selectedIndex = 0);
        _loadData();
      }
    });
  }

  void _navigateToTransactionDetail(Transaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(
          transactionId: transaction.id!,
          onTransactionUpdated: _loadData,
        ),
      ),
    );
  }

  Widget _buildBalanceCard(double balance, double income, double expense) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Saldo Saat Ini',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${NumberFormat('#,##0', 'id_ID').format(balance)}',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildMiniCard(
                  'Pemasukan',
                  income,
                  AppColors.incomeColor,
                  Icons.arrow_upward,
                ),
                const SizedBox(width: 12),
                _buildMiniCard(
                  'Pengeluaran',
                  expense,
                  AppColors.expenseColor,
                  Icons.arrow_downward,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCard(
    String label,
    double value,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Rp ${NumberFormat('#,##0', 'id_ID').format(value)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Belum ada transaksi',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: transactions
          .map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TransactionCard(
                transaction: t,
                onTap: () => _navigateToTransactionDetail(t),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildGreetingHeader(),
        const SizedBox(height: 20),
        _buildSummarySection(),
        const SizedBox(height: 24),
        _buildTransactionSection(),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildSummarySection() {
    if (_summaryFuture == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: _summaryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Gagal memuat data keuangan',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        final data = snapshot.data ?? {};
        return _buildBalanceCard(
          (data['balance'] ?? 0).toDouble(),
          (data['totalIncome'] ?? 0).toDouble(),
          (data['totalExpense'] ?? 0).toDouble(),
        );
      },
    );
  }

  Widget _buildTransactionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Transaksi Terakhir',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (_transactionsFuture == null)
          const SizedBox.shrink()
        else
          FutureBuilder<List<Transaction>>(
            future: _transactionsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Gagal memuat transaksi',
                    style: TextStyle(color: Colors.red),
                  ),
                );
              }

              return _buildTransactionList(snapshot.data ?? []);
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _buildContent(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTransaction,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            activeIcon: Icon(Icons.analytics),
            label: 'Analisis',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}