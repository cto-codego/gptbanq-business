import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

import '../../../utils/assets.dart';
import '../../../utils/input_fields/custom_color.dart';
import '../../../widgets/custom_image_widget.dart';
import '../../../widgets/toast/custom_dialog_widget.dart';

class NotificationCarouselSection extends StatelessWidget {
  final bool showNotification;
  final List<dynamic> notifications; // replace with your model type
  final CarouselSliderController controller;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final void Function(int notifId) onCloseNotification;
  final VoidCallback? btnOkOnPressed;

  const NotificationCarouselSection({
    super.key,
    required this.showNotification,
    required this.notifications,
    required this.controller,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.onCloseNotification,
    required this.btnOkOnPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!showNotification || notifications.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // main card
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 8),
          child: CarouselSlider.builder(
            carouselController: controller,
            options: CarouselOptions(
              pageSnapping: true,
              height: 80,
              initialPage: 0,
              onPageChanged: (index, reason) => onIndexChanged(index),
              autoPlay: false,
              enableInfiniteScroll: false,
              viewportFraction: 1,
              scrollDirection: Axis.horizontal,
            ),
            itemCount: notifications.length,
            itemBuilder: (context, itemIndex, pageViewIndex) {
              final notification = notifications[pageViewIndex];
              final String url = (notification.url ?? '').toString();
              final bool hasUrl = url.isNotEmpty;

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  CustomDialogWidget.showWarningDialog(
                    context: context,
                    title: notification.title ?? 'Notification',
                    subTitle: notification.description ?? '',
                    btnOkText: hasUrl ? 'View' : 'Ok',
                    btnOkOnPress: btnOkOnPressed,
                  );
                },
                child: Container(
                  height: 96,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: CustomColor.primaryColor, // use your main brand color
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // bell icon
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: CustomColor.notificationBellBgColor,
                        ),
                        child: CustomImageWidget(
                          imagePath: StaticAssets.notificationBell,
                          imageType: 'svg',
                          height: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      // text
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification.title ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notification.description ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // optional close icon
                      // InkWell(
                      //   onTap: () => onCloseNotification(notification.id),
                      //   child: const Icon(
                      //     Icons.close,
                      //     size: 18,
                      //     color: Colors.white,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // dots under card
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: notifications.asMap().entries.map((entry) {
            final isActive = currentIndex == entry.key;
            return GestureDetector(
              onTap: () => controller.animateToPage(entry.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isActive ? 10 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isActive
                      ? const Color(0xff009456) // match green dot in screenshot
                      : const Color(0xffC4C4C4),
                ),
              ),
            );
          }).toList(),
        ),
        // const SizedBox(height: 12),
      ],
    );
  }
}
