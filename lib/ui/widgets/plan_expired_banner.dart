import 'package:material_ui/material_ui.dart';

import '../../core/constants/utils.dart';
import '../../core/models/home/dashboard_model.dart';
import '../../core/services/plan_guard_service.dart';
import '../../main.dart';
import '../screens/home/plan_history_screen.dart';
import 'common_text.dart';

class PlanExpiredBanner extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const PlanExpiredBanner({
    super.key,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DashboardModel?>(
      valueListenable: PlanGuard.dashboardNotifier,
      builder: (context, _, _) {
        if (!PlanGuard.isPlanExpired) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          margin: margin,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFBEAEA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFB33A3A).withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFB33A3A).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.event_busy_rounded,
                  size: 18,
                  color: Color(0xFFB33A3A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CommonText(
                      "Your plan has expired",
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7D2222),
                      ),
                      fontFamily: fontFamilyPlusJakartaSans,
                    ),
                    const SizedBox(height: 3),
                    const CommonText(
                      "Submitting check-ins, food diaries, progress photos, and reports is disabled until your plan is renewed.",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B3232),
                        height: 1.4,
                      ),
                      fontFamily: fontFamilyPlusJakartaSans,
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () => navigation.pushSlideAnimation(
                        context,
                        const PlanHistoryScreen(),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB33A3A),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: CommonText(
                          "View Plan",
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: appColors.white,
                          ),
                          fontFamily: fontFamilyPlusJakartaSans,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
