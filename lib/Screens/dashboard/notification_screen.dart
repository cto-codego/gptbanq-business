import 'package:gptbanqbusiness/Screens/dashboard/bloc/dashboard_bloc.dart';
import 'package:gptbanqbusiness/constant_string/User.dart';
import 'package:gptbanqbusiness/cutom_weidget/cutom_progress_bar.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/assets.dart';
import '../../utils/webview_screen.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/toast/custom_dialog_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final DashboardBloc _dashboardBloc = DashboardBloc();

  @override
  void initState() {
    super.initState();
    _dashboardBloc.add(NotificationEvent());
    User.Screen = 'Notification Screen';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      body: BlocListener(
          bloc: _dashboardBloc,
          listener: (context, DashboardState state) async {
            if (state.notificationModel?.status == 0) {
              CustomToast.showError(context, "Sorry!",
                  state.notificationModel!.message!); // <-- localized
            }
          },
          child: BlocBuilder(
              bloc: _dashboardBloc,
              builder: (context, DashboardState state) {
                return SafeArea(
                  child: ProgressHUD(
                    inAsyncCall: state.isloading,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        appBarSection(context, state),
                        state.notificationModel!.notifications!.isEmpty
                            ? Container(
                                alignment: Alignment.center,
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Column(
                                  children: [
                                    CustomImageWidget(
                                      imagePath: StaticAssets.noNotification,
                                      imageType: 'svg',
                                      height: 130,
                                    ),
                                    Text(
                                      "No Notification",
                                      style: GoogleFonts.inter(
                                        color:
                                            CustomColor.black.withValues(alpha: 0.6),
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Expanded(
                                child: ListView.builder(
                                  itemCount: state
                                      .notificationModel!.notifications!.length,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  itemBuilder: (context, index) {
                                    var notification = state.notificationModel!
                                        .notifications![index];

                                    return InkWell(
                                      onTap: () {
                                        final url = notification.url ?? "";

                                        CustomDialogWidget.showWarningDialog(
                                          context: context,
                                          title: notification.title!,
                                          subTitle: notification.description!,
                                          btnOkText:
                                              url.isNotEmpty ? "View" : 'Ok',
                                          btnOkOnPress: url.isNotEmpty
                                              ? () {
                                                  _dashboardBloc.add(
                                                    UpdateNotificationEvent(
                                                        notificationId:
                                                            notification.id
                                                                .toString()),
                                                  );
                                                  _dashboardBloc.add(
                                                      DashboarddataEvent());
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          WebViewScreen(
                                                              url: url),
                                                    ),
                                                  );
                                                }
                                              : () {
                                                  _dashboardBloc.add(
                                                    UpdateNotificationEvent(
                                                        notificationId:
                                                            notification.id
                                                                .toString()),
                                                  );
                                                  _dashboardBloc.add(
                                                      DashboarddataEvent());
                                                },
                                        );
                                      },
                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: CustomColor.whiteColor,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.08),
                                              offset: const Offset(0, 1),
                                              blurRadius: 8,
                                              spreadRadius: -2,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(16),
                                              margin: const EdgeInsets.only(
                                                  right: 10),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: CustomColor
                                                    .notificationBellBgColor,
                                              ),
                                              child: CustomImageWidget(
                                                imagePath: StaticAssets
                                                    .notificationBell,
                                                imageType: 'svg',
                                                height: 24,
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    notification.title!,
                                                    style: GoogleFonts.inter(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: CustomColor.black,
                                                    ),
                                                  ),
                                                  Text(
                                                    notification.description!,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.inter(
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: CustomColor
                                                          .subtitleTextColor,
                                                    ),
                                                  ),
                                                  Text(
                                                    notification.date!,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: CustomColor
                                                          .subtitleTextColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ],
                    ),
                  ),
                );
              })),
    );
  }

  Container appBarSection(BuildContext context, state) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () {
              Navigator.pop(context);
            },
          ),
          Text(
            'Notification',
            style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w500),
          ),
          Container(
            width: 20,
          )
        ],
      ),
    );
  }
}
