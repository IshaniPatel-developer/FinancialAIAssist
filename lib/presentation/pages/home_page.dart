import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../bloc/expense_bloc.dart';
import '../bloc/expense_event.dart';
import '../bloc/expense_state.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/expense_widgets.dart';
import 'add_expense_sheet.dart';
import 'chat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() => _selectedTab = _tabController.index);
    });
    context.read<ExpenseBloc>().add(const LoadExpenses());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    _DashboardTab(),
                    _ExpensesTab(),
                    ChatPage(),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton:
            _selectedTab != 2 ? _buildFAB(context) : null,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                child: Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppColors.primaryGradient.createShader(bounds),
                      child: const Text(
                        AppConstants.appName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const PulsingDot(),
                  ],
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: const Text(
                  'Smart Money Manager',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _buildAvatarButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarButton() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryStart.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(Icons.person_rounded, color: Colors.white, size: 22),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(4),
        borderRadius: 16,
        child: Row(
          children: [
            _TabItem(
              index: 0,
              label: 'Dashboard',
              icon: Icons.dashboard_rounded,
              selected: _selectedTab == 0,
              controller: _tabController,
            ),
            _TabItem(
              index: 1,
              label: 'Expenses',
              icon: Icons.receipt_long_rounded,
              selected: _selectedTab == 1,
              controller: _tabController,
            ),
            _TabItem(
              index: 2,
              label: 'AI Chat',
              icon: Icons.auto_awesome_rounded,
              selected: _selectedTab == 2,
              controller: _tabController,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => BlocProvider.value(
          value: context.read<ExpenseBloc>(),
          child: const AddExpenseSheet(),
        ),
      ),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryStart.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final int index;
  final String label;
  final IconData icon;
  final bool selected;
  final TabController controller;

  const _TabItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.selected,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primaryStart.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? Colors.white : AppColors.textMuted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.textMuted,
                  fontSize: 10,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w400,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Dashboard Tab ─────────────────────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      builder: (context, state) {
        if (state.status == ExpenseStatus.loading) {
          return const _LoadingSkeleton();
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            FadeSlideIn(
              delay: const Duration(milliseconds: 50),
              child: _TotalSpendCard(total: state.totalThisMonth),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 150),
              child: _QuickStats(
                expenses: state.expenses,
                categoryTotals: state.categoryTotals,
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 250),
              child: _InsightCard(state: state),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 300),
              child: _SpendBreakdown(state: state),
            ),
          ],
        );
      },
    );
  }
}

class _TotalSpendCard extends StatelessWidget {
  final double total;
  const _TotalSpendCard({required this.total});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: const LinearGradient(
        colors: [Color(0xFF1A1040), Color(0xFF0F2A3A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentTeal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: AppColors.accentTeal.withOpacity(0.3)),
                ),
                child: const Text(
                  'THIS MONTH',
                  style: TextStyle(
                    color: AppColors.accentTeal,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.trending_up_rounded,
                  color: AppColors.accentGreen, size: 18),
              const SizedBox(width: 4),
              const Text(
                'Total Spend',
                style: TextStyle(
                  color: AppColors.accentGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedCounter(
            value: total,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'April 2026',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (total / 20000).clamp(0, 1),
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                total > 16000
                    ? AppColors.accentRed
                    : total > 12000
                        ? AppColors.accentAmber
                        : AppColors.accentGreen,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${total.toStringAsFixed(0)} of ₹20,000',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              Text(
                '${((total / 20000) * 100).round()}% used',
                style: TextStyle(
                  color: total > 16000
                      ? AppColors.accentRed
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickStats extends StatelessWidget {
  final List expenses;
  final Map<String, double> categoryTotals;

  const _QuickStats({required this.expenses, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    final avgPerDay =
        expenses.isNotEmpty ? (categoryTotals.values.fold(0.0, (a, b) => a + b)) / 30 : 0.0;
    final topCat = categoryTotals.isNotEmpty
        ? categoryTotals.entries
            .reduce((a, b) => a.value > b.value ? a : b)
            .key
        : 'N/A';

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Transactions',
            value: expenses.length.toString(),
            icon: Icons.receipt_rounded,
            color: AppColors.accent,
            suffix: '',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Daily Avg',
            value: '₹${avgPerDay.toStringAsFixed(0)}',
            icon: Icons.calendar_today_rounded,
            color: AppColors.accentAmber,
            suffix: '',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Top Spend',
            value: topCat,
            icon: CategoryBadge.iconFor(topCat),
            color: CategoryBadge.colorFor(topCat),
            suffix: '',
            smallText: true,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String suffix;
  final bool smallText;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.suffix,
    this.smallText = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: smallText ? 13 : 18,
              fontWeight: FontWeight.w700,
              letterSpacing: smallText ? 0 : -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final ExpenseState state;
  const _InsightCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final total = state.totalThisMonth;
    final categoryTotals = state.categoryTotals;

    String insight;
    IconData insightIcon;
    Color insightColor;

    if (total == 0) {
      insight = "No expenses yet this month! Start tracking to get smart insights.";
      insightIcon = Icons.lightbulb_rounded;
      insightColor = AppColors.accentAmber;
    } else if (total > 16000) {
      insight = "⚠️ You've used ${((total / 20000) * 100).round()}% of your budget. Consider cutting non-essential spending.";
      insightIcon = Icons.warning_rounded;
      insightColor = AppColors.accentRed;
    } else {
      final topCat = categoryTotals.isNotEmpty
          ? categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b)
          : null;
      if (topCat != null) {
        insight = "💡 Your biggest spend is ${topCat.key} at ₹${topCat.value.toStringAsFixed(0)}. A 20% cut here saves ₹${(topCat.value * 0.2).toStringAsFixed(0)}/month!";
        insightColor = AppColors.accent;
        insightIcon = Icons.auto_awesome_rounded;
      } else {
        insight = "You're doing great! Keep tracking expenses for better insights.";
        insightColor = AppColors.accentGreen;
        insightIcon = Icons.check_circle_rounded;
      }
    }

    return GlassCard(
      gradient: LinearGradient(
        colors: [
          insightColor.withOpacity(0.15),
          insightColor.withOpacity(0.05),
        ],
      ),
      borderColor: insightColor.withOpacity(0.3),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: insightColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(insightIcon, color: insightColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Insight',
                  style: TextStyle(
                    color: insightColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  insight,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.4,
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

class _SpendBreakdown extends StatelessWidget {
  final ExpenseState state;
  const _SpendBreakdown({required this.state});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Category Breakdown',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Spacer(),
              Icon(Icons.pie_chart_rounded,
                  color: AppColors.textMuted, size: 18),
            ],
          ),
          const SizedBox(height: 20),
          CategoryBreakdownBar(
            categoryTotals: state.categoryTotals,
            total: state.totalThisMonth,
          ),
        ],
      ),
    );
  }
}

// ─── Expenses Tab ───────────────────────────────────────────────────────────
class _ExpensesTab extends StatelessWidget {
  const _ExpensesTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      builder: (context, state) {
        if (state.status == ExpenseStatus.loading) {
          return const _LoadingSkeleton();
        }

        if (state.expenses.isEmpty) {
          return _EmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          itemCount: state.expenses.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${state.expenses.length} Expenses',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Swipe left to delete',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            }
            final expense = state.expenses[index - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ExpenseListItem(
                expense: expense,
                index: index - 1,
                onDelete: () => context
                    .read<ExpenseBloc>()
                    .add(DeleteExpenseEvent(expense.id)),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: FadeSlideIn(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.receipt_long_rounded,
                  color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            const Text(
              'No expenses yet',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap ➕ to add your first expense',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ShimmerLoading(
              width: double.infinity, height: 160, borderRadius: 20),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: ShimmerLoading(
                    width: double.infinity, height: 90, borderRadius: 16)),
            const SizedBox(width: 12),
            Expanded(
                child: ShimmerLoading(
                    width: double.infinity, height: 90, borderRadius: 16)),
            const SizedBox(width: 12),
            Expanded(
                child: ShimmerLoading(
                    width: double.infinity, height: 90, borderRadius: 16)),
          ]),
          const SizedBox(height: 16),
          ShimmerLoading(
              width: double.infinity, height: 80, borderRadius: 20),
        ],
      ),
    );
  }
}
