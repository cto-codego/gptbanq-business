import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../utils/assets.dart';
import '../../../widgets/custom_image_widget.dart';
import '../../../widgets/main_logo_widget.dart';

class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar(
      {super.key, this.profileImage, required this.hasUnread});

  final String? profileImage;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // ✅ add localization reference

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () => Navigator.pushReplacementNamed(context, 'profileScreen'),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            backgroundImage:
                profileImage != null ? NetworkImage(profileImage!) : null,
          ),
        ),
        MainLogoWidget(height: 50),
        Stack(children: [
          InkWell(
            onTap: () => Navigator.pushNamedAndRemoveUntil(
                context, 'notificationScreen', (r) => true),
            child: Container(
              height: 48,
              width: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Colors.white),
              child: CustomImageWidget(
                  imagePath: StaticAssets.bell,
                  imageType: 'svg',
                  height: 18,
                  width: 18),
            ),
          ),
          if (hasUnread)
            const Positioned(
                top: 10,
                right: 12,
                child: CircleAvatar(radius: 3, backgroundColor: Colors.red)),
        ]),
      ],
    );
  }
}
