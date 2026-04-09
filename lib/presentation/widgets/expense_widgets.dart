import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/expense.dart';
import 'animated_widgets.dart';

class CategoryBadge extends StatelessWidget {
  final String category;
  final double? size;

  const CategoryBadge({super.key, required this.category, this.size});

  static Color colorFor(String category) {
    switch (category) {
      case 'Food':
        return AppColors.food;
      case 'Transport':
        return AppColors.transport;
      case 'Shopping':
        return AppColors.shopping;
      case 'Entertainment':
        return AppColors.entertainment;
      case 'Health':
        return AppColors.health;
      case 'Utilities':
        return AppColors.utilities;
      default:
        return AppColors.other;
    }
  }

  static IconData iconFor(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Entertainment':
        return Icons.movie_rounded;
      case 'Health':
        return Icons.favorite_rounded;
      case 'Utilities':
        return Icons.bolt_rounded;
      default:
        return Icons.more_horiz_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(category);
    final icon = iconFor(category);
    final s = size ?? 44;

    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        gradient: AppColors.glowGradient(color),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: s * 0.45),
    );
  }
}

class ExpenseListItem extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onDelete;
  final int index;

  const ExpenseListItem({
    super.key,
    required this.expense,
    this.onDelete,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      delay: Duration(milliseconds: index * 60),
      child: Dismissible(
        key: Key(expense.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete?.call(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.accentRed.withOpacity(0.1),
                AppColors.accentRed.withOpacity(0.4),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.accentRed,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.delete_rounded, color: AppColors.accentRed, size: 20),
            ],
          ),
        ),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 20,
          child: Row(
            children: [
              CategoryBadge(category: expense.category),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: CategoryBadge.colorFor(expense.category)
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            expense.category,
                            style: TextStyle(
                              color: CategoryBadge.colorFor(expense.category),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(expense.date),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    if (expense.note != null && expense.note!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        expense.note!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '₹${expense.amount.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month) return 'Today';
    if (date.day == now.day - 1 && date.month == now.month) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class CategoryBreakdownBar extends StatelessWidget {
  final Map<String, double> categoryTotals;
  final double total;

  const CategoryBreakdownBar({
    super.key,
    required this.categoryTotals,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();
    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stacked bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 10,
            child: Row(
              children: entries.map((e) {
                final fraction = e.value / total;
                return Expanded(
                  flex: (fraction * 1000).round(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    color: CategoryBadge.colorFor(e.key),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Legend
        ...entries.take(5).map((e) {
          final pct = (e.value / total * 100).round();
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                CategoryBadge(category: e.key, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(e.key,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              )),
                          Text('₹${e.value.toStringAsFixed(0)} ($pct%)',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              )),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: e.value / total,
                          backgroundColor:
                              CategoryBadge.colorFor(e.key).withOpacity(0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                              CategoryBadge.colorFor(e.key)),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
