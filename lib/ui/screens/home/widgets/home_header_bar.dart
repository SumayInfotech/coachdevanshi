import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/utils.dart';
import '../../../../main.dart';
import '../../../widgets/show_user_avatar.dart';
import '../../bottom_bar_screen.dart';

class HomeHeaderBar extends StatelessWidget {
  final VoidCallback onProfileTap;
  final VoidCallback onNotificationTap;
  final bool hasUnreadNotifications;
  final Key? profileKey;
  final Key? notificationKey;

  const HomeHeaderBar({
    super.key,
    required this.onProfileTap,
    required this.onNotificationTap,
    this.hasUnreadNotifications = true,
    this.profileKey,
    this.notificationKey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Profile Avatar
          buildInkWell(
            onTap: onProfileTap,
            borderRadius: BorderRadius.circular(50),
            child: Container(
              key: profileKey,
              child: ValueListenableBuilder(
                valueListenable: userData,
                builder: (context, user, _) {
                  return ShowUserAvatar(
                    size: 38,
                    name: user?.name,
                    image: user?.profileImage?.toString(),
                  );
                },
              ),
            ),
          ),
          
          
          // Title
          const Text("Home",
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1D1B1A),
            ),
          ),

          // Notification Icon
          GestureDetector(
            onTap: onNotificationTap,
            child: Stack(
              key: notificationKey,
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38, height: 38,
                  padding: EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFF8F2F0),
                  ),
                  child: Center(
                    child: Image.asset(
                      appIcons.homeNotificationBell,
                      width: 40, height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.notifications_none_rounded,
                          color: Color(0xFF1D1B1A),
                          size: 20,
                        );
                      },
                    ),
                  ),
                ),
                if (hasUnreadNotifications) Positioned(
                  right: 7, top: 7,
                  child: Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: appColors.primary,
                      border: Border.all(
                        color: appColors.bgColor,
                        width: 1.5,
                      ),
                    ),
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
