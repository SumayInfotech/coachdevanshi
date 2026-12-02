import 'package:coach_devanshi_doshi/main.dart';
import 'package:flutter/material.dart';

import '../constants/utils.dart';
import '../models/home/dashboard_model.dart';

class PlanGuard {
  PlanGuard._();

  static const String defaultExpiredMessage =
      "Your plan has expired. Please renew your plan to continue.";

  static final ValueNotifier<DashboardModel?> dashboardNotifier =
      ValueNotifier<DashboardModel?>(null);

  static void updateDashboard(DashboardModel? model) {
    dashboardNotifier.value = model;
  }

  static void clear() {
    dashboardNotifier.value = null;
  }

  static DashboardPlan? get currentPlan => dashboardNotifier.value?.data?.plan;

  static bool get isPlanExpired => currentPlan?.isExpired ?? true;

  static bool blockIfPlanExpired(
    BuildContext context, {
    String? message,
  }) {
    if (!isPlanExpired) return false;

    showSnackBar(
      context: context,
      isError: true,
      message: message ?? defaultExpiredMessage,
    );
    return true;
  }
}
