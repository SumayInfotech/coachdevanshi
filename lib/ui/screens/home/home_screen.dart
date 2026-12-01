import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/blocs/home/dashboard/dashboard_bloc.dart';
import '../../../core/blocs/home/health_sync/health_sync_bloc.dart';
import '../../../core/blocs/home/home_tour/home_tour_bloc.dart';
import '../../../core/constants/urls.dart';
import '../../../core/constants/utils.dart';
import '../../../core/models/home/dashboard_model.dart';
import '../../../core/services/health_service.dart';
import '../../../core/services/loader_service.dart';
import '../../../core/services/plan_guard_service.dart';
import '../../../main.dart';
import '../../widgets/app_tour_overlay.dart';
import '../../widgets/common_button.dart';
import '../../widgets/common_text.dart';
import '../bottom_bar_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/blood_report_upload_screen.dart';
import '../profile/update_profile_screen.dart';
import '../progress/three_day_food_diary_screen.dart';
import '../progress/track_weekly_progress_screen.dart';
import 'plan_history_screen.dart';
import 'widgets/greeting_banner.dart';
import 'widgets/home_header_bar.dart';
import 'widgets/home_shimmer_loading.dart';
import 'widgets/note_from_coach_card.dart';
import 'widgets/quick_access_grid.dart';
import 'widgets/restorative_quote_card.dart';
import 'widgets/today_actions_row.dart';
import 'widgets/today_overview_grid.dart';
import 'widgets/your_plan_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DashboardModel? dashboardModel;
  // PathwaysModel? _pathwaysModel;

  final AppTourController _tourController = AppTourController();
  bool _hasTriggeredTour = false;

  final GlobalKey _profileKey = GlobalKey();
  final GlobalKey _notificationKey = GlobalKey();
  final GlobalKey _planCardKey = GlobalKey();
  final GlobalKey _coachNoteKey = GlobalKey();
  final GlobalKey _todayOverviewKey = GlobalKey();
  final GlobalKey _todayActionsKey = GlobalKey();
  final GlobalKey _quickAccessKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    callDashboardAPI();
    // callGetPathwaysAPI();
  }

  @override
  void dispose() {
    _tourController.dismiss();
    super.dispose();
  }

  void _maybeStartHomeTour() {
    if (_hasTriggeredTour || _tourController.isShowing) return;
    if (dashboardModel?.data?.isHomeTourCompleted != false) return;

    _hasTriggeredTour = true;
    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      if (userData.value?.isProfileCompleted == false) return;
      if (bottomPageController.hasClients &&
          bottomPageController.page != null &&
          bottomPageController.page!.round() != BottomBarScreenIndex.home) {
        return;
      }

      final steps = <AppTourStep>[
        AppTourStep(
          targetKey: _profileKey,
          title: "Your Profile",
          description: "View and update your profile details, preferences, and connected health apps anytime.",
          icon: Icons.person_outline_rounded,
          isCircle: true,
          padding: const EdgeInsets.all(6),
        ),
        AppTourStep(
          targetKey: _notificationKey,
          title: "Notifications",
          description: "Stay updated with reminders, coach notes, and important plan notifications.",
          icon: Icons.notifications_none_rounded,
          isCircle: true,
          padding: const EdgeInsets.all(6),
        ),
        AppTourStep(
          targetKey: _planCardKey,
          title: "Your Active Plan",
          description: "Track your plan timeline and progress percentage. Tap this card anytime to see your full plan & payment history.",
          icon: Icons.workspace_premium_outlined,
          borderRadius: 24,
        ),
        AppTourStep(
          targetKey: _coachNoteKey,
          title: "Note from Coach",
          description: "Read personalized guidance, tips, and notes shared directly by Coach Devanshi.",
          icon: Icons.format_quote_rounded,
          borderRadius: 20,
        ),
        AppTourStep(
          targetKey: _todayOverviewKey,
          title: "Today's Overview",
          description: "Keep an eye on your daily steps, weight tracking, and daily/weekly check-in status.",
          icon: Icons.insights_rounded,
          borderRadius: 20,
        ),
        AppTourStep(
          targetKey: _todayActionsKey,
          title: "Daily & Weekly Check-ins",
          description: "Log your quick daily micro check-in or fill out your weekly progress check-in in one tap.",
          icon: Icons.check_circle_outline_rounded,
          borderRadius: 24,
        ),
        AppTourStep(
          targetKey: _quickAccessKey,
          title: "Quick Access",
          description: "Jump straight to your 3-Day Food Diary, Progress Photos, or Blood Report uploads.",
          icon: Icons.grid_view_rounded,
          borderRadius: 20,
        ),
      ];

      _tourController.start(
        context: context,
        steps: steps,
        onFinish: () {
          if (!mounted) return;
          BlocProvider.of<HomeTourBloc>(context).add(
            const CompleteHomeTourEvent(url: Urls.homeTourComplete),
          );
        },
      );
    });
  }

  void callDashboardAPI() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      BlocProvider.of<DashboardBloc>(context).add(
        const UserDashboardEvent(url: Urls.dashboard),
      );
    });
  }

  /*void callGetPathwaysAPI() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = BlocProvider.of<PathwaysBloc>(context).state;
      if (state is PathwaysSuccess) {
        _pathwaysModel = state.model;
      } else {
        BlocProvider.of<PathwaysBloc>(context).add(
          const UserGetPathwaysEvent(url: Urls.pathways),
        );
      }
    });
  }*/

  /*PathwayItem? _findPathwayItem(PathwaysModel? pathwaysModel, String targetUuid, String targetTitle) {
    if (pathwaysModel?.data?.groups == null) return null;

    final lowerTitle = targetTitle.toLowerCase().trim();

    // 1. Search dynamically across all groups from API response by UUID
    if (targetUuid.isNotEmpty) {
      for (final group in pathwaysModel!.data!.groups!) {
        final pathways = group.pathways ?? [];
        for (final item in pathways) {
          if (item.uuid != null && item.uuid!.trim().toLowerCase() == targetUuid.toLowerCase()) {
            return item;
          }
        }
      }
    }

    // 2. If not matched by UUID, search by title or slug from API response
    if (lowerTitle.isNotEmpty) {
      for (final group in pathwaysModel!.data!.groups!) {
        final pathways = group.pathways ?? [];
        for (final item in pathways) {
          final itemTitle = (item.title ?? '').toLowerCase().trim();
          final itemSlug = (item.slug ?? '').toLowerCase().trim();
          if (itemTitle == lowerTitle ||
              itemSlug == lowerTitle ||
              (itemTitle.isNotEmpty && lowerTitle.contains(itemTitle)) ||
              (itemTitle.isNotEmpty && itemTitle.contains(lowerTitle))) {
            return item;
          }
        }
      }
    }
    return null;
  }*/

  /*Widget _resolveScreenForPathway({
    required PathwayItem? item,
    required String fallbackUuid,
    required String fallbackTitle,
  }) {
    final String uuid = (item?.uuid ?? fallbackUuid).trim();
    final String slug = (item?.slug ?? '').toLowerCase().trim();
    final String title = (item?.title ?? fallbackTitle).toLowerCase().trim();

    // Dynamically route based on matched pathway slug / title from API
    if (slug == "gut-reset" || title.contains("gut reset")) {
      return GutResetProtocolScreen(pathwayUuid: uuid);
    } else if (slug == "fat-loss-inch-loss" || title.contains("fat loss") || title.contains("inch loss")) {
      return FatLossInchLossScreen(pathwayUuid: uuid);
    } else if (slug == "healthy-weight-gain" || title.contains("weight gain")) {
      return HealthyWeightGainScreen(pathwayUuid: uuid);
    } else if (slug == "rooted-recovery-new-moms" || title.contains("rooted recovery") || title.contains("new moms")) {
      return RootedRecoveryScreen(pathwayUuid: uuid);
    } else if (slug == "maintenance-lifestyle" || title.contains("maintenance")) {
      return MaintenanceLifestyleScreen(pathwayUuid: uuid);
    } else if (slug == "reproductive-life-stage" || title.contains("reproductive")) {
      return ReproductiveLifeStageScreen(pathwayUuid: uuid);
    }

    // If pathway has no protocol or is not applicable
    if (slug == "not-applicable" || (item != null && item.hasProtocol == false)) {
      return const SelectPathwayScreen(isBack: true);
    }

    if (uuid.isEmpty && title.isEmpty) {
      return const SelectPathwayScreen(isBack: true);
    }

    return const SelectPathwayScreen(isBack: true);
  }*/

  /*Future<void> _navigateToPathway(PlanPathway? pathway) async {
    final String targetUuid = (pathway?.uuid ?? "").trim();
    final String targetTitle = (pathway?.title ?? pathway?.value ?? "").trim();

    if (targetUuid.isEmpty && targetTitle.isEmpty) {
      navigation.pushSlideAnimation(context,
        const SelectPathwayScreen(isBack: true),
        onValue: (_) => callDashboardAPI(),
      );
      return;
    }

    PathwaysModel? model = _pathwaysModel;

    // If pathways haven't loaded yet, check current Bloc state or fetch dynamically
    if (model == null) {
      final pathwaysBloc = BlocProvider.of<PathwaysBloc>(context);
      if (pathwaysBloc.state is PathwaysSuccess) {
        model = (pathwaysBloc.state as PathwaysSuccess).model;
        _pathwaysModel = model;
      } else {
        LoaderService.show(context);
        pathwaysBloc.add(const UserGetPathwaysEvent(url: Urls.pathways));
        try {
          final nextState = await pathwaysBloc.stream
              .firstWhere((s) => s is PathwaysSuccess || s is PathwaysFailed)
              .timeout(const Duration(seconds: 10));
          if (nextState is PathwaysSuccess) {
            model = nextState.model;
            _pathwaysModel = model;
          }
        } catch (_) {}
        LoaderService.hide();
      }
    }

    // Find pathway dynamically from API response by matching UUID
    final matchedItem = _findPathwayItem(model, targetUuid, targetTitle);
    final targetScreen = _resolveScreenForPathway(
      item: matchedItem,
      fallbackUuid: targetUuid,
      fallbackTitle: targetTitle,
    );

    if (!mounted) return;
    navigation.pushSlideAnimation(context,
      targetScreen, onValue: (_) => callDashboardAPI(),
    );
  }*/

  Future<void> _handleHealthSync() async {
    if (PlanGuard.blockIfPlanExpired(
      context,
      message: "Your plan has expired. Please renew your plan to sync health data.",
    )) {
      return;
    }

    LoaderService.show(context);
    final payload = await HealthService.getTodayHealthSyncPayload();
    if (!mounted) return;

    if (payload == null) {
      LoaderService.hide();
      showSnackBar(
        context: context,
        isError: true,
        message: "Unable to read health data. Please grant permissions in ${Platform.isAndroid ? 'Health Connect' : 'Apple Health'}.",
      );
      return;
    }

    BlocProvider.of<HealthSyncBloc>(context).add(
      UserHealthSyncEvent(
        url: Urls.healthSync,
        body: payload,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardSuccess) {
              LoaderService.hide();
              setState(() {
                dashboardModel = state.model;
              });
              _maybeStartHomeTour();
            } else if (state is DashboardFailed) {
              LoaderService.hide();
              appLog(state.message);
              if (dashboardModel == null) {
                showSnackBar(
                  context: context,
                  isError: true,
                  message: state.message.isNotEmpty ? state.message : "Failed to load dashboard data.",
                );
              }
            }
          },
        ),
        BlocListener<HomeTourBloc, HomeTourState>(
          listener: (context, state) {
            if (state is HomeTourSuccess) {
              appPrint("Home tour marked completed");
            } else if (state is HomeTourFailed) {
              appLog(name: "HomeTourBloc Failed", state.message);
            }
          },
        ),
        BlocListener<HealthSyncBloc, HealthSyncState>(
          listener: (context, state) {
            if (state is HealthSyncSuccess) {
              LoaderService.hide();
              showSnackBar(
                context: context,
                isError: false,
                message: state.model.message ?? "Health data synced successfully!",
              );
              // Refresh dashboard after successful sync
              callDashboardAPI();
            } else if (state is HealthSyncFailed) {
              LoaderService.hide();
              showSnackBar(
                context: context,
                isError: true,
                message: state.message,
              );
            }
          },
        ),
        /*BlocListener<PathwaysBloc, PathwaysState>(
          listener: (context, state) {
            if (state is PathwaysSuccess) {
              _pathwaysModel = state.model;
            }
          },
        ),*/
      ],
      child: Scaffold(
        backgroundColor: appColors.bgColor,
        body: SafeArea(
          child: Column(
            children: [
              // Top Header Bar
              HomeHeaderBar(
                profileKey: _profileKey,
                notificationKey: _notificationKey,
                hasUnreadNotifications: (dashboardModel?.data?.unreadNotifications ?? 0) > 0,
                onProfileTap: () => navigation.pushSlideAnimation(context, const UpdateProfileScreen()),
                onNotificationTap: () => navigation.push(context, const NotificationsScreen()),
              ),
              // Main Content Area
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    BlocProvider.of<DashboardBloc>(context).add(
                      const UserDashboardEvent(url: Urls.dashboard),
                    );
                    /*BlocProvider.of<PathwaysBloc>(context).add(
                      const UserGetPathwaysEvent(url: Urls.pathways),
                    );*/
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    child: BlocBuilder<DashboardBloc, DashboardState>(
                      builder: (context, state) {
                        if (state is DashboardLoading || (dashboardModel == null && state is! DashboardFailed)) {
                          return const HomeShimmerLoading();
                        } else if (state is DashboardFailed && dashboardModel == null) {
                          return _buildErrorState(state.message);
                        }
                        return _buildContent();
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60.0, horizontal: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: appColors.primary,
            ),
            const SizedBox(height: 16),
            CommonText(
              message.isNotEmpty ? message : "Failed to load dashboard data",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: appColors.neutral,
              ),
            ),
            const SizedBox(height: 20),
            CommonButton(
              name: "Retry",
              width: 120,
              height: 42,
              btnColor: appColors.primary,
              fontColor: appColors.white,
              onTap: callDashboardAPI,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final data = dashboardModel?.data;
    final plan = data?.plan;
    final today = data?.todayOverview;
    final checkins = data?.checkins;

    final String? greetingText = (data != null && data.name != null && data.name!.isNotEmpty)
      ? "${data.greeting ?? "Good morning"}, ${data.name}"
      : null;

    final String stepCount = today?.steps != null
      ? today!.steps.toString() : "--";

    final String weightText = today?.weight != null
      ? "${today!.weight?.current} ${today.weight?.unit ?? 'kg'}"
      : "--";

    final String? microBadgeText = checkins?.micro?.status != null
      ? (checkins!.micro!.status![0].toUpperCase() + checkins.micro!.status!.substring(1))
      : null;
    final String? weeklyBadgeText = checkins?.weekly?.status != null
      ? (checkins!.weekly!.status![0].toUpperCase() + checkins.weekly!.status!.substring(1))
      : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Restorative Quote / Botanical Nudge (hidden if quote is null or empty)
        if (data?.quote != null && data!.quote!.trim().isNotEmpty) ...[
          RestorativeQuoteCard(quote: "“${data.quote!.trim()}”"),
          const SizedBox(height: 16),
        ],

        // Greeting & Profile Banner
        GreetingBanner(
          dateText: data?.dateLabel,
          greetingText: greetingText,
        ),
        const SizedBox(height: 18),

        // Your Plan Card (hidden if plan is null)
        if (plan != null) ...[
          KeyedSubtree(
            key: _planCardKey,
            child: YourPlanCard(
              planTag: "YOUR PLAN",
              planTitle: plan.title ?? "",
              durationSubtitle: "${plan.daysLeft ?? 0} days left • Ends on ${plan.endDateLabel ?? ""}",
              progressPercent: ((plan.progressPercent ?? 0) / 100.0).clamp(0.0, 1.0),
              showPhaseStatus: (plan.pathway?.title != null && plan.pathway!.title!.isNotEmpty) ||
                (plan.pathway?.value != null && plan.pathway!.value!.isNotEmpty),
              phaseTitle: plan.pathway?.title ?? plan.pathway?.value ?? "",
              statusText: plan.status ?? "Active",
              // onTap: () => _navigateToPathway(plan.pathway),
              onTap: () => navigation.pushSlideAnimation(
                context, const PlanHistoryScreen(),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Note from Coach Card (hidden if coach note is null or empty)
        if (data?.coachNote != null && data!.coachNote!.note!.trim().isNotEmpty) ...[
          KeyedSubtree(
            key: _coachNoteKey,
            child: NoteFromCoachCard(
              note: "“${data.coachNote!.note!.trim()}”",
              onTap: () => appLog("Note from coach tapped"),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Today's Overview Grid (hidden if today overview & checkins are null)
        if (today != null || checkins != null) ...[
          KeyedSubtree(
            key: _todayOverviewKey,
            child: TodayOverviewGrid(
              stepCount: stepCount,
              weightText: weightText,
              weight: today?.weight,
              microBadgeText: microBadgeText,
              weeklyBadgeText: weeklyBadgeText,
              isMicroDone: checkins?.micro?.isDone,
              updatedTime: today?.stepsSyncedAt,
              onStepsTap: () => appLog("Daily steps card tapped"),
              onSyncTap: _handleHealthSync,
              onWeightTap: () => appLog("Weight card tapped"),
              onAddWeightTap: () => bottomPageController.jumpToPage(BottomBarScreenIndex.checkIn),
              onMicroCheckinTap: () => bottomPageController.jumpToPage(BottomBarScreenIndex.checkIn),
              onWeeklyCheckinTap: () => bottomPageController.jumpToPage(BottomBarScreenIndex.progress),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Today's Actions (hidden if checkins is null)
        if (checkins != null) ...[
          KeyedSubtree(
            key: _todayActionsKey,
            child: TodayActionsRow(
              onLogMicroCheckIn: () => bottomPageController.jumpToPage(BottomBarScreenIndex.checkIn),
              onFillWeeklyCheckIn: () => bottomPageController.jumpToPage(BottomBarScreenIndex.progress),
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Quick Access Grid (Food Diary, Progress Photos, Upload Reports)
        KeyedSubtree(
          key: _quickAccessKey,
          child: QuickAccessGrid(
            onFoodDiaryTap: () => navigation.push(context,
              const ThreeDayFoodDiaryScreen()
            ),
            onProgressPhotosTap: () => navigation.push(context,
              const TrackWeeklyProgressScreen(isBack: true),
            ),
            onUploadReportsTap: () => navigation.push(context,
              const BloodReportUploadScreen(isBack: true),
            ),
            /*onChatTap: () => navigation.pushSlideAnimation(context,
              const ChatScreen(),
            ),*/
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}
