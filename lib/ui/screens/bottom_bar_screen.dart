import 'dart:io';

import 'package:coach_devanshi_doshi/ui/screens/chat/chat_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/blocs/auth/fcm_token/fcm_token_bloc.dart';
import '../../core/blocs/auth/profile/profile_bloc.dart';
import '../../core/blocs/home/dashboard/dashboard_bloc.dart';
import '../../core/blocs/home/health_sync/health_sync_bloc.dart';
import '../../core/constants/urls.dart';
import '../../core/constants/utils.dart';
import '../../core/models/auth/user_model.dart';
import '../../core/services/device_info_service.dart';
import '../../core/services/health_service.dart';
import '../../core/services/loader_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/plan_guard_service.dart';
import '../../core/services/preference_service.dart';
import '../../core/services/pusher_service.dart';
import '../../main.dart';
import '../widgets/common_text.dart';
import 'check-in/daily_wellness_log_screen.dart';
import 'home/home_screen.dart';
import 'profile/client_onboarding_screen.dart';
import 'progress/baseline_progress_screen.dart';

class BottomBarScreenIndex {
  static const int home = 0;
  static const int checkIn = 1;
  static const int progress = 2;
  static const int coach = 3;
  static const int profile = 4;
}

class BottomBarScreen extends StatefulWidget {
  const BottomBarScreen({super.key});

  @override
  State<BottomBarScreen> createState() => _BottomBarScreenState();
}

PageController bottomPageController = PageController();
ValueNotifier<UserData?> userData = ValueNotifier(null);

void callUserAPI({required BuildContext context, bool showLoader = true}) {
  if (showLoader) {
    LoaderService.show(context);
  }
  BlocProvider.of<ProfileBloc>(context).add(UserProfileEvent(url: Urls.profile));
}

class _BottomBarScreenState extends State<BottomBarScreen>
    with WidgetsBindingObserver {
  ValueNotifier<int> selectedBottomIndex = ValueNotifier(0);
  bool _isHealthSyncing = false;

  List<BottomBarItemData> currentMenu = [
    BottomBarItemData(label: "Home", icon: appIcons.home),
    BottomBarItemData(label: "Check-in", icon: appIcons.checkIn),
    BottomBarItemData(label: "Progress", icon: appIcons.progress),
    // BottomBarItemData(label: "Coach", icon: appIcons.coach),
    BottomBarItemData(label: "Chat", icon: appIcons.chat),
    BottomBarItemData(label: "Profile", icon: appIcons.profile),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    askNotification();
    final existingUuid = userData.value?.uuid;
    if (existingUuid != null && existingUuid.isNotEmpty) {
      PusherService.instance.start(existingUuid);
      PusherService.instance.refreshUnreadCount();
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      callUserAPI(context: context);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !PusherService.instance.isChatScreenOpen) {
      PusherService.instance.refreshUnreadCount();
    }
  }

  void askNotification() async {
    await NotificationService.askNotificationPermission();
    final fcmToken = AppPreferences.getString(AppPreferences.fcmToken);
    if (fcmToken.isNotEmpty) {
      if (!mounted) return;
      final deviceName = await DeviceInfoService.getDeviceName();
      if (!mounted) return;
      BlocProvider.of<FcmTokenBloc>(context).add(
        UserFcmTokenEvent(
          url: Urls.fcmToken,
          body: {
            "fcm_token": fcmToken,
            "device_type": DeviceInfoService.deviceType,
            "device_name": deviceName,
          },
        ),
      );
    }
  }

  Future<void> _autoSyncHealthData() async {
    if (_isHealthSyncing || PlanGuard.isPlanExpired) return;
    _isHealthSyncing = true;
    try {
      final payload = await HealthService.getTodayHealthSyncPayload();
      if (!mounted) return;

      if (payload != null) {
        BlocProvider.of<HealthSyncBloc>(context).add(
          UserHealthSyncEvent(
            url: Urls.healthSync,
            body: payload,
          ),
        );
      } else {
        appLog(name: "Auto HealthSync", "Health payload was null or permissions not available");
      }
    } catch (e) {
      appLog(name: "Auto HealthSync Exception", e.toString());
    } finally {
      _isHealthSyncing = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    selectedBottomIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileSuccess) {
              LoaderService.hide();
              final user = state.model.data?.user;
              userData.value = user;
              final userUuid = user?.uuid;
              if (userUuid != null && userUuid.isNotEmpty) {
                PusherService.instance.start(userUuid);
                if (!PusherService.instance.isChatScreenOpen) {
                  PusherService.instance.refreshUnreadCount();
                }
              }
              appPrint("isProfileCompleted :: ${user?.isProfileCompleted}");
              if (!(user?.isProfileCompleted ?? false)) {
                navigation.pushAndRemoveUntilSlideAnimation(
                  context,
                  ClientOnboardingScreen(isLogin: true),
                );
                return;
              }

              // Check if health_source != null from get-profile API
              final dynamic rawHealthSource = user?.healthSource;
              if (rawHealthSource != null) {
                final sourceStr = rawHealthSource.toString().trim();
                if (sourceStr.isNotEmpty && sourceStr.toLowerCase() != "null") {
                  _autoSyncHealthData();
                }
              }
            } else if (state is ProfileFailed) {
              LoaderService.hide();
            }
          },
        ),
        BlocListener<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardSuccess &&
                !PusherService.instance.isChatScreenOpen) {
              final unread = state.model.data?.unreadChatMessages;
              if (unread != null) {
                PusherService.instance.unreadCount.value = unread;
              }
            }
          },
        ),
        BlocListener<HealthSyncBloc, HealthSyncState>(
          listener: (context, state) {
            if (state is HealthSyncSuccess) {
              appPrint("Health data auto-synced successfully in BottomBarScreen");
            } else if (state is HealthSyncFailed) {
              appLog(name: "Health data auto-sync failed in BottomBarScreen", state.message);
            }
          },
        ),
        BlocListener<FcmTokenBloc, FcmTokenState>(
          listener: (context, state) {
            if (state is FcmTokenSuccess) {
              appPrint("FCM token updated successfully: ${state.model.message}");
            } else if (state is FcmTokenFailed) {
              appLog(name: "FCM token update failed in BottomBarScreen", state.message);
            }
          },
        ),
      ],
      child: Scaffold(
        body: PageView(
          controller: bottomPageController,
          physics: const NeverScrollableScrollPhysics(),
          allowImplicitScrolling: false,
          children: [
            HomeScreen(),
            DailyWellnessLogScreen(),
            BaselineProgressScreen(),
            // SelectPathwayScreen(),
            ChatScreen(),
            ClientOnboardingScreen(),
          ],
          onPageChanged: (value) {
            hideKeyboard(context);
            selectedBottomIndex.value = value;
            if (value == BottomBarScreenIndex.profile ||
                value == BottomBarScreenIndex.home) {
              BlocProvider.of<DashboardBloc>(context).add(
                const UserDashboardEvent(url: Urls.dashboard),
              );
            }
            setState(() {});
          },
        ),
        bottomNavigationBar: Container(
          width: MediaQuery.of(context).size.width,
          height: Platform.isIOS ? 80 : 65,
          padding: EdgeInsets.only(
            bottom: Platform.isIOS ? 20 : 0,
          ),
          margin: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          decoration: BoxDecoration(
            color: appColors.white,
            boxShadow: [
              BoxShadow(
                color: appColors.black.withValues(alpha: 0.15),
                blurRadius: 5,
                spreadRadius: 0,
              ),
            ],
          ),
          child: ValueListenableBuilder(
            valueListenable: selectedBottomIndex,
            builder: (context, selectedIndex, _) {
              return ValueListenableBuilder<int>(
                valueListenable: PusherService.instance.unreadCount,
                builder: (context, unreadChatCount, _) {
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: currentMenu.map((e) {
                        int index = currentMenu.indexOf(e);
                        final int badgeCount =
                            index == BottomBarScreenIndex.coach
                                ? unreadChatCount
                                : 0;
                        return HomeMenu(
                          label: e.label,
                          onTap: () {
                            hideKeyboard(context);
                            bottomPageController.jumpToPage(index);
                          },
                          icon: e.icon,
                          isSelected: selectedIndex == index,
                          badgeCount: badgeCount,
                        );
                      }).toList(),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class HomeMenu extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final int badgeCount;
  final GestureTapCallback onTap;

  const HomeMenu({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isSelected,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Image.asset(
                icon,
                height: 24,
                width: 24,
                color: isSelected ? appColors.primary : appColors.unSelected,
              ),
              if (badgeCount > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: BoxDecoration(
                      color: appColors.primary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: appColors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          CommonText(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? appColors.primary : appColors.unSelected,
            ),
          ),
        ],
      ),
    );
  }
}

class BottomBarItemData {
  final String label;
  final String icon;

  BottomBarItemData({required this.label, required this.icon});
}
