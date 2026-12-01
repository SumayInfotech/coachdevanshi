import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/blocs/home/plans/plans_bloc.dart';
import '../../../core/constants/urls.dart';
import '../../../core/constants/utils.dart';
import '../../../core/models/home/plans_model.dart';
import '../../../main.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/common_button.dart';
import '../../widgets/common_text.dart';

class PlanHistoryScreen extends StatefulWidget {
  const PlanHistoryScreen({super.key});

  @override
  State<PlanHistoryScreen> createState() => _PlanHistoryScreenState();
}

class _PlanHistoryScreenState extends State<PlanHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<PlanItem> _plans = [];

  bool _isLoadingInitial = true;
  bool _isLoadingMore = false;
  bool _hasLoadMoreError = false;
  int _currentPage = 1;
  int _lastPage = 1;
  int _totalPlans = 0;
  String? _errorMessage;

  static const int _perPage = 10;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _fetchPlans(page: 1, isLoadMore: false);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore &&
          !_isLoadingInitial &&
          !_hasLoadMoreError &&
          _currentPage < _lastPage) {
        _loadMore();
      }
    }
  }

  void _loadMore() {
    if (_isLoadingMore || _currentPage >= _lastPage) return;
    setState(() {
      _isLoadingMore = true;
      _hasLoadMoreError = false;
    });
    _fetchPlans(page: _currentPage + 1, isLoadMore: true);
  }

  void _fetchPlans({int page = 1, bool isLoadMore = false}) {
    BlocProvider.of<PlansBloc>(context).add(
      FetchPlansEvent(
        url: Urls.plans,
        queryParameters: {
          "page": page,
          "per_page": _perPage,
        },
        isLoadMore: isLoadMore,
      ),
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return "--";
    final formats = [
      DateFormat('yyyy-MM-dd'),
      DateFormat('dd-MM-yyyy'),
      DateFormat('yyyy-MM-ddTHH:mm:ss'),
    ];
    for (final f in formats) {
      try {
        final parsed = f.parse(raw.trim());
        return DateFormat('dd MMM yyyy').format(parsed);
      } catch (_) {}
    }
    final iso = DateTime.tryParse(raw.trim());
    if (iso != null) {
      return DateFormat('dd MMM yyyy').format(iso);
    }
    return raw;
  }

  String _formatPaymentStatus(String? status) {
    if (status == null || status.trim().isEmpty) return "Not Set";
    return status
        .trim()
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }

  Color _statusBgColor(String? status) {
    switch ((status ?? '').toLowerCase().trim()) {
      case 'active':
        return const Color(0xFFE7F5EC);
      case 'completed':
        return const Color(0xFFEAEFF8);
      case 'upcoming':
        return const Color(0xFFFFF5E5);
      case 'expired':
      case 'cancelled':
      case 'inactive':
        return const Color(0xFFFBEAEA);
      default:
        return appColors.primary.withValues(alpha: 0.1);
    }
  }

  Color _statusTextColor(String? status) {
    switch ((status ?? '').toLowerCase().trim()) {
      case 'active':
        return const Color(0xFF1E7E45);
      case 'completed':
        return const Color(0xFF2B59A2);
      case 'upcoming':
        return const Color(0xFFB26A00);
      case 'expired':
      case 'cancelled':
      case 'inactive':
        return const Color(0xFFB33A3A);
      default:
        return appColors.primary;
    }
  }

  Color _paymentStatusBgColor(String? paymentStatus) {
    switch ((paymentStatus ?? '').toLowerCase().trim()) {
      case 'paid':
      case 'completed':
        return const Color(0xFFE7F5EC);
      case 'partial':
      case 'partially_paid':
        return const Color(0xFFFFF5E5);
      case 'pending':
      case 'unpaid':
      case 'overdue':
        return const Color(0xFFFBEAEA);
      default:
        return const Color(0xFFF1ECE9);
    }
  }

  Color _paymentStatusTextColor(String? paymentStatus) {
    switch ((paymentStatus ?? '').toLowerCase().trim()) {
      case 'paid':
      case 'completed':
        return const Color(0xFF1E7E45);
      case 'partial':
      case 'partially_paid':
        return const Color(0xFFB26A00);
      case 'pending':
      case 'unpaid':
      case 'overdue':
        return const Color(0xFFB33A3A);
      default:
        return const Color(0xFF6B5E5B);
    }
  }

  String _formatAmount({
    required String? label,
    required num? amount,
    required String? symbol,
  }) {
    if (label != null && label.trim().isNotEmpty) {
      return label.trim();
    }
    if (amount != null) {
      final sym = (symbol ?? '').trim();
      return "$sym${amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2)}";
    }
    return "--";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appColors.bgColor,
      appBar: CommonAppBar(
        title: CommonText(
          "Plan History",
          fontFamily: fontPlayfairDisplay,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: appColors.neutral,
          ),
        ),
        actions: [
          if (_totalPlans > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: appColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: CommonText(
                    "$_totalPlans ${_totalPlans == 1 ? 'Plan' : 'Plans'}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: appColors.primary,
                    ),
                    fontFamily: fontFamilyPlusJakartaSans,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: BlocListener<PlansBloc, PlansState>(
        listener: (context, state) {
          if (state is PlansLoading) {
            setState(() {
              _isLoadingInitial = true;
              _errorMessage = null;
              _hasLoadMoreError = false;
            });
          } else if (state is PlansSuccess) {
            setState(() {
              _isLoadingInitial = false;
              _isLoadingMore = false;
              _hasLoadMoreError = false;
              _errorMessage = null;

              final meta = state.model.data?.meta;
              if (meta != null) {
                _currentPage = meta.currentPage ?? (state.isLoadMore ? _currentPage + 1 : 1);
                _lastPage = meta.lastPage ?? 1;
                _totalPlans = meta.total ?? state.model.data?.plans?.length ?? 0;
              } else {
                _currentPage = state.isLoadMore ? _currentPage + 1 : 1;
              }

              final incoming = state.model.data?.plans ?? [];
              if (state.isLoadMore) {
                final existingUuids = _plans.map((e) => e.uuid).toSet();
                for (final item in incoming) {
                  if (item.uuid == null || !existingUuids.contains(item.uuid)) {
                    _plans.add(item);
                  }
                }
              } else {
                _plans
                  ..clear()
                  ..addAll(incoming);
                if (meta == null) {
                  _totalPlans = _plans.length;
                }
              }
            });
          } else if (state is PlansFailed) {
            setState(() {
              _isLoadingInitial = false;
              _isLoadingMore = false;
              if (state.isLoadMore) {
                _hasLoadMoreError = true;
              } else {
                _errorMessage = state.message;
              }
            });
            if (state.isLoadMore) {
              showSnackBar(
                context: context,
                isError: true,
                message: state.message.isNotEmpty
                    ? state.message
                    : "Failed to load more plans",
              );
            }
          }
        },
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoadingInitial) {
      return _buildShimmerLoading();
    }

    if (_errorMessage != null && _plans.isEmpty) {
      return errorTextWidget(
        title: _errorMessage!.isNotEmpty ? _errorMessage! : somethingWentWrong,
        tryAgain: () {
          _currentPage = 1;
          _fetchPlans(page: 1, isLoadMore: false);
        },
      );
    }

    if (_plans.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      color: appColors.primary,
      onRefresh: () async {
        _currentPage = 1;
        _fetchPlans(page: 1, isLoadMore: false);
      },
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding(context)),
        itemCount: _plans.length + (_isLoadingMore || _hasLoadMoreError ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index == _plans.length) {
            if (_hasLoadMoreError) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: CommonButton(
                    name: "Load More",
                    width: 140,
                    height: 40,
                    fontSize: 13,
                    onTap: _loadMore,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: appColors.primary,
                  ),
                ),
              ),
            );
          }

          return _buildPlanCard(_plans[index]);
        },
      ),
    );
  }

  Widget _buildPlanCard(PlanItem plan) {
    final double progress = ((plan.progressPercent ?? 0) / 100.0).clamp(0.0, 1.0);
    final String status = (plan.status ?? "Active").trim();
    final String durationLabel = [
      if (plan.planType != null && plan.planType!.trim().isNotEmpty) plan.planType!.trim(),
      if (plan.durationMonths != null)
        "${plan.durationMonths} ${plan.durationMonths == 1 ? 'Month' : 'Months'}",
    ].join(" • ");

    final String totalAmountText = _formatAmount(
      label: plan.totalAmountLabel,
      amount: plan.totalAmount,
      symbol: plan.currencySymbol,
    );
    final String amountPaidText = _formatAmount(
      label: plan.amountPaidLabel,
      amount: plan.amountPaid,
      symbol: plan.currencySymbol,
    );
    final String balanceDueText = _formatAmount(
      label: plan.balanceDueLabel,
      amount: plan.balanceDue,
      symbol: plan.currencySymbol,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: appColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Title & Status Pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (durationLabel.isNotEmpty) ...[
                      CommonText(
                        durationLabel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: appColors.primary,
                          letterSpacing: 0.9,
                        ),
                        fontFamily: fontFamilyPlusJakartaSans,
                      ),
                      const SizedBox(height: 6),
                    ],
                    CommonText(
                      plan.title?.isNotEmpty == true ? plan.title! : "Wellness Plan",
                      fontFamily: fontPlayfairDisplay,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1D1B1A),
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusBgColor(status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CommonText(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _statusTextColor(status),
                  ),
                  fontFamily: fontFamilyPlusJakartaSans,
                ),
              ),
            ],
          ),

          // Pathway Chip (if available)
          if (plan.pathway?.title != null && plan.pathway!.title!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: appColors.textFieldBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(appIcons.checkShield, height: 15),
                  const SizedBox(width: 8),
                  Flexible(
                    child: CommonText(
                      plan.pathway!.title!.trim(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1D1B1A),
                      ),
                      fontFamily: fontFamilyPlusJakartaSans,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Dates & Days Remaining
          Row(
            children: [
              Expanded(
                child: _buildDateTile(
                  label: "Start Date",
                  value: _formatDate(plan.startDate),
                  icon: Icons.calendar_today_outlined,
                ),
              ),
              Container(
                height: 28,
                width: 1,
                color: const Color(0xFFECE4E1),
                margin: const EdgeInsets.symmetric(horizontal: 10),
              ),
              Expanded(
                child: _buildDateTile(
                  label: "End Date",
                  value: plan.endDateLabel?.isNotEmpty == true
                      ? plan.endDateLabel!
                      : _formatDate(plan.endDate),
                  icon: Icons.event_available_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress Bar + Days Left
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonText(
                plan.daysLeft != null
                    ? "${plan.daysLeft} days left${plan.totalDays != null ? ' • ${plan.totalDays} days total' : ''}"
                    : "Plan Progress",
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF534343),
                ),
                fontFamily: fontFamilyPlusJakartaSans,
              ),
              CommonText(
                "${(plan.progressPercent ?? 0).toInt()}%",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: appColors.primary,
                ),
                fontFamily: fontFamilyPlusJakartaSans,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFEDE7E5),
              valueColor: AlwaysStoppedAnimation<Color>(appColors.primary),
            ),
          ),

          const SizedBox(height: 16),

          // Payment Summary Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF6F4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEEE6E2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CommonText(
                      "Payment Details",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF32302F),
                      ),
                      fontFamily: fontFamilyPlusJakartaSans,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _paymentStatusBgColor(plan.paymentStatus),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: CommonText(
                        _formatPaymentStatus(plan.paymentStatus),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: _paymentStatusTextColor(plan.paymentStatus),
                        ),
                        fontFamily: fontFamilyPlusJakartaSans,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildPaymentColumn(
                        label: "Total",
                        value: totalAmountText,
                      ),
                    ),
                    Expanded(
                      child: _buildPaymentColumn(
                        label: "Paid",
                        value: amountPaidText,
                        valueColor: const Color(0xFF1E7E45),
                      ),
                    ),
                    Expanded(
                      child: _buildPaymentColumn(
                        label: "Balance Due",
                        value: balanceDueText,
                        valueColor: (plan.balanceDue ?? 0) > 0
                            ? const Color(0xFFB33A3A)
                            : const Color(0xFF32302F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: appColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonText(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF7A6D6A),
                ),
                fontFamily: fontFamilyPlusJakartaSans,
              ),
              const SizedBox(height: 2),
              CommonText(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1D1B1A),
                ),
                fontFamily: fontFamilyPlusJakartaSans,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentColumn({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: Color(0xFF7A6D6A),
          ),
          fontFamily: fontFamilyPlusJakartaSans,
        ),
        const SizedBox(height: 3),
        CommonText(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? const Color(0xFF32302F),
          ),
          fontFamily: fontFamilyPlusJakartaSans,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: appColors.primary,
      onRefresh: () async {
        _currentPage = 1;
        _fetchPlans(page: 1, isLoadMore: false);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: appColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.assignment_outlined,
                      size: 40,
                      color: appColors.primary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  CommonText(
                    "No Plans Found",
                    fontFamily: fontPlayfairDisplay,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1D1B1A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const CommonText(
                    "Your assigned wellness plans and payment history will appear here once active.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B5E5B),
                      height: 1.5,
                    ),
                    fontFamily: fontFamilyPlusJakartaSans,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: 3,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: appColors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _shimmerBox(height: 12, width: 90),
                        const SizedBox(height: 8),
                        _shimmerBox(height: 22, width: 160),
                      ],
                    ),
                    _shimmerBox(height: 26, width: 64, radius: 14),
                  ],
                ),
                const SizedBox(height: 16),
                _shimmerBox(height: 32, width: 180, radius: 12),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _shimmerBox(height: 36, width: double.infinity)),
                    const SizedBox(width: 16),
                    Expanded(child: _shimmerBox(height: 36, width: double.infinity)),
                  ],
                ),
                const SizedBox(height: 16),
                _shimmerBox(height: 8, width: double.infinity, radius: 4),
                const SizedBox(height: 16),
                _shimmerBox(height: 76, width: double.infinity, radius: 14),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _shimmerBox({
    required double height,
    required double width,
    double radius = 6,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
