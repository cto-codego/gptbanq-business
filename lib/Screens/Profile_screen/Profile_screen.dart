import 'package:gptbanqbusiness/Screens/Profile_screen/bloc/profile_bloc.dart';
import 'package:gptbanqbusiness/utils/assets.dart';
import 'package:gptbanqbusiness/utils/input_fields/custom_color.dart';
import 'package:gptbanqbusiness/widgets/custom_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';

import '../../Config/locale_cubit.dart';
import '../../Models/profile_info.dart';
import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../translation/dynamic_translator.dart';
import '../../translation/language_picker.dart';
import '../../utils/strings.dart';
import '../../utils/user_data_manager.dart';
import '../../utils/webview_screen.dart';
import '../../widgets/buttons/custom_floating_action_button.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/toast/custom_dialog_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard/deposit_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileBloc _profileBloc = ProfileBloc();

  @override
  void initState() {
    super.initState();
    _profileBloc.add(getprofileEvent());
  }

  @override
  void dispose() {
    _profileBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // Get the localization object

    return Scaffold(
      backgroundColor: CustomColor.notificationBgColor,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: BlocProvider(
        create: (context) => _profileBloc,
        child: BlocListener<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state.statusModel?.status == 0) {
              CustomToast.showError(context, t.sorry,
                  state.statusModel!.message!); // Localized string
            }
            if (state.payWithModel?.status == 0) {
              CustomToast.showError(context, t.sorry,
                  state.payWithModel!.message!); // Localized string
            }
            if (state.logoutModel?.status == 1) {
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            }
          },
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              final profileModel = state.profileModel;
              final isLoading = state.isloading;

              if (profileModel == null) {
                return const SafeArea(
                    child: Center(child: CircularProgressIndicator()));
              }

              return ProgressHUD(
                inAsyncCall: isLoading,
                child: SafeArea(
                  child: Container(
                    padding: const EdgeInsets.only(
                        left: 16, right: 16, top: 10, bottom: 60),
                    child: ListView(
                      children: [
                        _buildHeader(), // Pass localized object here
                        _buildProfileCard(context, profileModel),
                        _buildMyAddressSection(context, profileModel),
                        if (profileModel.sof?.sourceOfWealth == 1)
                          _buildSofCard(
                              profileModel.sof!.label!,
                              profileModel.sof!.sourceOfWealthMsg!,
                              'sourceOfWealthScreen'),
                        if (profileModel.sof?.sourceOfWealth == 2)
                          _buildSofCard(
                              profileModel.sof!.label!,
                              profileModel.sof!.sourceOfWealthMsg!,
                              'sourceOfWealthScreen'),
                        _buildDetailsSection(state),
                        if (profileModel.hide_cdg_fee == 1)
                          _buildFeePaySection(context, state),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: const CustomFloatingActionButton(),
    );
  }

  Widget _buildHeader() {
    final t = AppLocalizations.of(context)!; // Get the localization object

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(bottom: 15, top: 10),
      child: DynText(
        t.profile, // Localized string for "Profile"
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          color: CustomColor.black,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, ProfileModel profileModel) {
    final t = AppLocalizations.of(context)!; // Get the localization object

    final imageUrl = (profileModel.profileimage ?? '').isEmpty
        ? null
        : NetworkImage(profileModel.profileimage!);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: CustomColor.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0D000000),
              offset: Offset(0, 2),
              blurRadius: 4,
              spreadRadius: -2),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: CustomColor.profileImageContainerColor, width: 5),
                  shape: BoxShape.circle,
                  image: imageUrl != null
                      ? DecorationImage(image: imageUrl, fit: BoxFit.cover)
                      : null,
                  color: imageUrl == null
                      ? CustomColor.profileImageContainerColor
                      : null,
                ),
                child: imageUrl == null
                    ? Icon(Icons.person,
                        size: 48,
                        color: CustomColor.black.withValues(alpha: 0.3))
                    : null,
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: CustomColor.primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 3),
                      DynText(
                        profileModel.accountStatus ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: CustomColor.profileImageContainerColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xffE3FFEA).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xffAEEBBD)),
                    ),
                    child: DynText(
                      profileModel.planName ?? '',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                          color: const Color(0xff34C759),
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      CustomImageWidget(
                          imagePath: StaticAssets.wallet,
                          imageType: 'svg',
                          height: 15),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DynText(
                          t.myBalance, // Localized string for "My Balance"
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            color: CustomColor.black.withValues(alpha: 0.5),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  DynText(
                    "€ ${profileModel.balance ?? '0'}",
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        color: CustomColor.black,
                        fontSize: 25,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  DynText(
                    profileModel.email ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        color: CustomColor.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                  if (profileModel.needShowUpgrade == 1) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () {
                        User.planpage = 1;
                        User.planlink = profileModel.planurl;
                        Navigator.pushNamed(context, 'planScreen');
                      },
                      child: DynText(
                        t.upgradePlan, // Localized string for "Upgrade Plan"
                        style: GoogleFonts.inter(
                            color: CustomColor.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyAddressSection(
      BuildContext context, ProfileModel profileModel) {
    final t = AppLocalizations.of(context)!; // Get the localization object

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: DynText(
            t.myAddress, // Localized string for "My Address"
            style: GoogleFonts.inter(
                color: CustomColor.black,
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
        ),
        InkWell(
          onTap: () {
            var ibanId = User.ibanId;
            Navigator.push(
              context,
              PageTransition(
                child: DashboardDepositScreen(ibanId: ibanId),
                type: PageTransitionType.rightToLeft,
                alignment: Alignment.center,
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            alignment: Alignment.centerLeft,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: CustomColor.whiteColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x0D000000),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                    spreadRadius: -2),
              ],
            ),
            child: Row(
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A52E1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: CustomImageWidget(
                      imagePath: StaticAssets.location,
                      imageType: 'svg',
                      height: 20),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ✅ Fixed Overflow here
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              "${profileModel.name ?? ''} ${profileModel.surname ?? ''}",
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                  color: CustomColor.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            fit: FlexFit.loose,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A52E1)
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: DynText(
                                  t.mainAddress,
                                  // Localized string for "Main Address"
                                  style: GoogleFonts.inter(
                                      color: CustomColor.primaryColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w400),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      DynText(
                        "${t.ibanAccount}: ${profileModel.iban ?? ''}",
                        // Localized "IBAN Account"
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                            color: CustomColor.black.withValues(alpha: 0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                CustomImageWidget(
                    imagePath: StaticAssets.arrowRight,
                    imageType: 'svg',
                    height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSofCard(String label, String message, String routeName) {
    return InkWell(
      onTap: () {
        Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => true);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xffFFFCF0),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0D000000),
                offset: Offset(0, 2),
                blurRadius: 4,
                spreadRadius: -2),
          ],
        ),
        child: Row(
          children: [
            CustomImageWidget(
                imagePath: StaticAssets.timeRewind,
                imageType: 'svg',
                height: 21),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DynText(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        color: CustomColor.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                  ),
                  DynText(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        color: CustomColor.black.withValues(alpha: 0.7),
                        fontSize: 13,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsSection(ProfileState state) {
    final t = AppLocalizations.of(context)!; // Add this for localization

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 5, left: 5),
          child: DynText(
            t.details, // Localized "Details"
            style: GoogleFonts.inter(
                color: Color(0x4D000000),
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: CustomColor.whiteColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CustomColor.primaryInputHintBorderColor),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0D000000),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                  spreadRadius: -2),
            ],
          ),
          child: Column(
            children: [
              CustomActionButton(
                icon: StaticAssets.lock,
                label: t.changePassword, // Localized 'Change Password'
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                    context, 'changePasswordScreen', (route) => true),
              ),
              Divider(color: CustomColor.black.withValues(alpha: 0.2)),
              CustomActionButton(
                icon: StaticAssets.languageIcon,
                // choose any icon you have (or StaticAssets.info)
                label: t.changeLanguage,
                // add key in l10n, or just "Language"
                onTap: _changeLanguage,
              ),
              Divider(color: CustomColor.black.withValues(alpha: 0.2)),
              CustomActionButton(
                icon: StaticAssets.contactUs,
                label: t.contactUs, // Localized 'Contact Us'
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          WebViewScreen(url: state.profileModel!.contactUs!)),
                ),
              ),
              Divider(color: CustomColor.black.withValues(alpha: 0.2)),
              CustomActionButton(
                icon: StaticAssets.info,
                label: t.helpAndFaq, // Localized 'Help & FAQs'
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          WebViewScreen(url: state.profileModel!.helpFaq!)),
                ),
              ),
              Divider(color: CustomColor.black.withValues(alpha: 0.2)),
              InkWell(
                onTap: () {
                  final t = AppLocalizations.of(context)!;

                  CustomDialogWidget.showWarningDialog(
                    context: context,
                    title: t.logoutButton,
                    subTitle: t.areYouSure,
                    dismissOnTouchOutside: false,
                    btnCancelText: t.cancel,
                    btnOkText: t.logoutButton,
                    btnCancelOnPress: () {},
                    btnOkOnPress: () {
                      _profileBloc.add(LogoutEvent());
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CustomImageWidget(
                              imagePath: StaticAssets.logout,
                              imageType: 'svg',
                              height: 25),
                          const SizedBox(width: 7),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.5,
                            child: DynText(
                              t.logoutButton, // Localized 'Log Out'
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                  color: CustomColor.errorColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                      CustomImageWidget(
                          imagePath: StaticAssets.arrowRight,
                          imageType: 'svg',
                          height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeePaySection(BuildContext context, ProfileState state) {
    final profile = state.profileModel!;
    final t = AppLocalizations.of(context)!; // Add this for localization

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 5, left: 5),
          child: DynText(t.settingsTitle,
              style: GoogleFonts.inter(
                  color: Color(0x4D000000),
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xffFFFCF0),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0D000000),
                  offset: Offset(0, 2),
                  blurRadius: 4,
                  spreadRadius: -2),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomImageWidget(
                      imagePath: StaticAssets.paymentImage,
                      imageType: 'png',
                      height: 25,
                      width: 25,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DynText(
                            t.feePayTitle, // Localized 'Fee Pay'
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          DynText(
                            profile.cdg_message ?? '',
                            maxLines: 2,
                            // softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: CustomColor.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if ((profile.paywith ?? '').isNotEmpty)
                Flexible(
                  fit: FlexFit.loose,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: CustomColor.primaryColor, width: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildPayWithButton(
                              context,
                              'EUR',
                              profile.paywith == '0',
                              () => _updatePayWith(context, 0),
                            ),
                            const SizedBox(width: 4),
                            _buildPayWithButton(
                              context,
                              Strings.coinName, // Localized coin name
                              profile.paywith == '1',
                              () => _updatePayWith(context, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPayWithButton(
    BuildContext context,
    String text,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? CustomColor.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.white : CustomColor.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  void _updatePayWith(BuildContext context, int value) {
    final bloc = context.read<ProfileBloc>();
    final cdg = double.tryParse(bloc.state.profileModel?.cdg ?? '') ?? 0;

    if (value == 1 && cdg <= 0) {
      final t = AppLocalizations.of(context)!; // ✅ Add localization reference
      CustomToast.showError(
        context,
        t.sorry, // Localized "Sorry"
        t.notEnoughBalance, // Localized error message
      );
      return;
    }

    bloc.add(PayWithEvent(payWith: value));
    bloc.add(getprofileEvent());
  }

  Future<void> _changeLanguage() async {
    String currentCode = 'en';
    try {
      final saved = await UserDataManager().getDefaultLanguage();
      if (saved.trim().isNotEmpty) {
        currentCode = saved.trim().toLowerCase();
      }
    } catch (_) {}

    final selectedCode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LanguagePickerSheet(currentCode: currentCode),
    );

    if (!mounted) return;
    if (selectedCode == null || selectedCode.trim().isEmpty) return;

    final code = selectedCode.trim().toLowerCase();
    if (code == currentCode) return;

    // loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final translator = context.read<DynamicTranslator>();
      await translator.predownloadTargetModel(code);
      await translator.translateTo('OK', code,
          detectSource: false, sourceBcp47: 'en');

      await UserDataManager().defaultLanguageSave(code);
      if (!mounted) return;

      context.read<LocaleCubit>().setLocale(Locale(code));
    } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }
}

class CustomActionButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const CustomActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Row(
          children: [
            CustomImageWidget(
              imagePath: icon,
              imageType: 'svg',
              height: 18,
              width: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DynText(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  color: CustomColor.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            CustomImageWidget(
              imagePath: StaticAssets.arrowRight,
              imageType: 'svg',
              height: 24,
              width: 24,
            ),
          ],
        ),
      ),
    );
  }
}
