import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onTap;
  final bool showDate;
  
  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
    this.showDate = true,
  });
  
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
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderColor, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icon Container
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: transaction.type == 'income'
                      ? AppColors.incomeColor.withValues(alpha: 0.1)
                      : AppColors.expenseColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getCategoryIcon(transaction.category),
                  size: 20,
                  color: transaction.type == 'income'
                      ? AppColors.incomeColor
                      : AppColors.expenseColor,
                ),
              ),
              const SizedBox(width: 12),
              
              // Transaction Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transaction.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (showDate) ...[
                      const SizedBox(height: 2),
                      Text(
                        transaction.formattedDate,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    transaction.type == 'income'
                        ? '+ ${transaction.formattedAmount}'
                        : '- ${transaction.formattedAmount}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: transaction.type == 'income'
                          ? AppColors.incomeColor
                          : AppColors.expenseColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.formattedTime,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}