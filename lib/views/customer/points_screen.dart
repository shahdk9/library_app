import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_strings.dart';
import '../../core/theme/kitabi_typography.dart';

import '../../models/point_transaction_model.dart';
import '../../services/points_service.dart';
import '../widgets/points_balance_card.dart';

class PointsScreen extends StatefulWidget {
  const PointsScreen({super.key});

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
  late final PointsService _pointsService;

  final List<PointTransactionModel> _transactions = [];

  double _pointsBalance = 0;

  int _currentPage = 0;

  bool _hasMore = true;
  bool _isLoading = false;
  bool _hasError = false;
  bool _retryRefresh = true;

  @override
  void initState() {
    super.initState();

    _pointsService = PointsService(
      Get.find<ApiService>(),
    );

    _loadPoints(refresh: true);
  }

  // ================= LOAD POINTS =================

  Future<void> _loadPoints({
    bool refresh = false,
  }) async {
    if (_isLoading) return;

    if (!refresh && !_hasMore) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _pointsService.getPointsPage(
        page: refresh ? 1 : _currentPage + 1,
      );

      if (!mounted) return;

      setState(() {
        if (refresh) {
          _transactions.clear();
        }

        _transactions.addAll(result.transactions);

        _pointsBalance = result.pointsBalance;
        _currentPage = result.currentPage;
        _hasMore = result.hasMore;
      });

    } catch (error) {
      debugPrint('Points load error: $error');

      if (!mounted) return;

      setState(() {
        _hasError = true;
        _retryRefresh = refresh;
      });

    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return KitabiTypography(
      builder: _buildWithKitabiTypography,
    );
  }

  Widget _buildWithKitabiTypography(
    BuildContext context,
  ) {
    return Directionality(
      textDirection: AppStrings.textDirection,

      child: Scaffold(
        backgroundColor: AppColors.background,

       appBar: AppBar(
  backgroundColor: AppColors.darkBurgundy,
  foregroundColor: AppColors.textOnDark,
  surfaceTintColor: Colors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  centerTitle: true,

  leading: const BackButton(
    color: AppColors.textOnDark,
  ),

  iconTheme: const IconThemeData(
    color: AppColors.textOnDark,
  ),

  title: Text(
    AppStrings.myPoints,
    style: TextStyle(
      color: AppColors.textOnDark,
      fontFamily: KitabiTypography.headingFamily,
      fontFamilyFallback:
          KitabiTypography.headingFallback,
      fontSize: 23,
      fontWeight: FontWeight.w600,
    ),
  ),
),

        body: RefreshIndicator(
          onRefresh: () => _loadPoints(refresh: true),

          child: ListView(
            padding: const EdgeInsets.all(20),
            physics: const AlwaysScrollableScrollPhysics(),

            children: [
              // ================= BALANCE =================

              if (_currentPage > 0)
                PointsBalanceCard(
                  pointsBalance: _pointsBalance,
                  isExpanded: true,
                ),

              const SizedBox(height: 20),

              // ================= EXPLANATION =================

              Container(
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            AppStrings.pointsHowToEarn,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      AppStrings.pointsDescription,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ================= HISTORY =================

              Text(
                AppStrings.pointsHistory,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (_transactions.isEmpty &&
                  !_isLoading &&
                  !_hasError)
                Padding(
                  padding: const EdgeInsets.all(24),

                  child: Center(
                    child: Text(
                      AppStrings.emptyPointsHistory,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

              ..._transactions.map(
                (transaction) => _buildTransactionCard(
                  transaction,
                ),
              ),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (_hasError) ...[
                Text(
                  AppStrings.pointsLoadError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.statusUnpaid,
                  ),
                ),

                TextButton(
                  onPressed: () => _loadPoints(
                    refresh: _retryRefresh,
                  ),
                  child: Text(AppStrings.retry),
                ),
              ],

              if (_hasMore &&
                  !_isLoading &&
                  !_hasError &&
                  _currentPage > 0)
                TextButton(
                  onPressed: () => _loadPoints(),
                  child: Text(AppStrings.pointsLoadMore),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= TRANSACTION CARD =================

  Widget _buildTransactionCard(
    PointTransactionModel transaction,
  ) {
    final isEarn =
        transaction.type == PointTransactionType.earn;

    final color = isEarn
        ? AppColors.statusReceived
        : AppColors.statusUnpaid;

    final date = transaction.createdAt.toLocal();

    final points = transaction.points
        .abs()
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');

    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 10),

      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.background,

          child: Icon(
            isEarn
                ? Icons.add_rounded
                : Icons.remove_rounded,
            color: color,
          ),
        ),

        title: Text(
          isEarn
              ? AppStrings.pointsEarned
              : AppStrings.pointsRedeemed,
        ),

        subtitle: Text(
          '${AppStrings.orderNumber}: '
          '#${transaction.borrowRequestId}\n'
          '${date.day}/${date.month}/${date.year}',
        ),

        trailing: Text(
          '${isEarn ? '+' : '-'}$points',
          textDirection: TextDirection.ltr,

          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
    );
  }
}