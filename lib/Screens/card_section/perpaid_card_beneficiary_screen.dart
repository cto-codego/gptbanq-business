import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../keys/User.dart';
import '../../translation/dyn_text.dart';
import '../../utils/assets.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/buttons/primary_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/custom_loading/cutom_progress_bar.dart';
import '../../widgets/input_fields/input_textform.dart';
import '../../widgets/input_fields/search_input_widget.dart';
import '../../widgets/toast/custom_toast.dart';
import '../dashboard//bloc/dashboard_bloc.dart';
import 'package:gptbanqbusiness/Models/card/card_beneficiary_list_model.dart';

// ✅ localization
import '../../l10n/app_localizations.dart';

class PrepaidCardBeneficiaryScreen extends StatefulWidget {
  const PrepaidCardBeneficiaryScreen({super.key});

  @override
  State<PrepaidCardBeneficiaryScreen> createState() =>
      _PrepaidCardBeneficiaryScreenState();
}

class _PrepaidCardBeneficiaryScreenState
    extends State<PrepaidCardBeneficiaryScreen> {
  final TextEditingController _searchController = TextEditingController();

  final DashboardBloc _cardBeneficiaryBloc = DashboardBloc();
  List<Datum> _filteredBeneficiaries = [];

  @override
  void initState() {
    super.initState();
    User.Screen = 'virtual card beneficiary';
    _cardBeneficiaryBloc.add(CardDetailsEvent());
    _cardBeneficiaryBloc.add(CardBeneficiaryListEvent());
  }

  void _filterBeneficiaries(String query) {
    final list =
        _cardBeneficiaryBloc.state.cardBeneficiaryListModel?.data ?? [];
    if (query.isEmpty) {
      setState(() {
        _filteredBeneficiaries = list;
      });
    } else {
      setState(() {
        _filteredBeneficiaries = list
            .where((b) =>
                (b.name ?? '').toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBg,
      body: SafeArea(
        bottom: false,
        child: BlocListener(
          bloc: _cardBeneficiaryBloc,
          listener: (context, DashboardState state) {
            if (state.statusModel?.status == 0) {
              CustomToast.showError(
                context,
                t.commonSorryTitle,
                state.statusModel!.message!,
              );
            }

            if (state.deleteCardBeneficiaryModel?.status == 1) {
              CustomToast.showSuccess(
                context,
                t.commonHeyTitle,
                state.deleteCardBeneficiaryModel!.message!,
              );
              Navigator.pushNamedAndRemoveUntil(
                context,
                'prepaidCardBeneficiaryScreen',
                (route) => true,
              );
            }
          },
          child: BlocBuilder(
            bloc: _cardBeneficiaryBloc,
            builder: (context, DashboardState state) {
              if (_filteredBeneficiaries.isEmpty &&
                  state.cardBeneficiaryListModel != null) {
                _filteredBeneficiaries = state.cardBeneficiaryListModel!.data!;
              }

              return ProgressHUD(
                inAsyncCall: state.isloading,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(
                          left: 16, right: 16, top: 20, bottom: 70),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 0, vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                DefaultBackButtonWidget(onTap: () {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    'debitCardScreen',
                                    (route) => false,
                                  );
                                }),
                                DynText(
                                  t.prepaidCardBeneficiaryTitle,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 20),
                              ],
                            ),
                          ),
                          _filteredBeneficiaries.isNotEmpty
                              ? SearchInputWidget(
                                  controller: _searchController,
                                  hintText: t.commonSearch,
                                  onSearchChanged: (value) {
                                    _filterBeneficiaries(value);
                                  },
                                )
                              : const SizedBox(),
                          const SizedBox(height: 10),
                          Expanded(
                            child: _filteredBeneficiaries.isNotEmpty
                                ? ListView.builder(
                                    itemCount: _filteredBeneficiaries.length,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      final b = _filteredBeneficiaries[index];

                                      return Slidable(
                                        endActionPane: ActionPane(
                                          motion: const ScrollMotion(),
                                          children: [
                                            SlidableAction(
                                              label: t.commonDelete,
                                              backgroundColor: Colors.red,
                                              icon: Icons.delete,
                                              onPressed: (_) {
                                                UserDataManager()
                                                    .cardBeneficiaryIdSave(
                                                        b.cbeneficaryId!);
                                                _cardBeneficiaryBloc.add(
                                                    DeleteCardBeneficiaryEvent());
                                              },
                                            ),
                                          ],
                                        ),
                                        child: InkWell(
                                          onTap: () {
                                            UserDataManager()
                                                .cardBeneficiaryIdSave(
                                                    b.cbeneficaryId!);
                                            showModalBottomSheet(
                                              useSafeArea: true,
                                              context: context,
                                              isDismissible: true,
                                              enableDrag: true,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  CustomColor.whiteColor,
                                              barrierColor: CustomColor.black
                                                  .withValues(alpha: 0.2),
                                              builder: (context) {
                                                return const SendMoneyBottomSheet();
                                              },
                                            );
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 0, vertical: 5),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 12),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0x1F000000),
                                                  offset: Offset(0, 2),
                                                  blurRadius: 8,
                                                  spreadRadius: -4,
                                                ),
                                              ],
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 44,
                                                  height: 44,
                                                  margin: const EdgeInsets.only(
                                                      right: 7),
                                                  alignment: Alignment.center,
                                                  child: Image.network(
                                                    state
                                                        .userCardDetailsModel!
                                                        .userCardDetails!
                                                        .cardImage
                                                        .toString(),
                                                  ),
                                                ),
                                                const SizedBox(width: 5),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    DynText(
                                                      b.name ?? '',
                                                      style: GoogleFonts.inter(
                                                        color:
                                                            CustomColor.black,
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    DynText(
                                                      "${t.prepaidMaskedCardPrefix} ${b.card ?? ''}",
                                                      style: GoogleFonts.inter(
                                                        color: CustomColor.black
                                                            .withValues(
                                                                alpha: 0.4),
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 20),
                                    child: Column(
                                      children: [
                                        CustomImageWidget(
                                          imagePath: StaticAssets.noTransaction,
                                          imageType: 'svg',
                                          height: 130,
                                        ),
                                        DynText(
                                          t.prepaidNoBeneficiary,
                                          style: GoogleFonts.inter(
                                            color: CustomColor.black
                                                .withValues(alpha: 0.6),
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            useSafeArea: true,
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: CustomColor.whiteColor,
                            barrierColor:
                                CustomColor.black.withValues(alpha: 0.2),
                            builder: (context) {
                              return const AddBeneficiaryBottomSheet();
                            },
                          );
                        },
                        child: Container(
                          alignment: Alignment.center,
                          width: MediaQuery.of(context).size.width * 0.85,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          margin: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: CustomColor.primaryColor,
                            borderRadius: BorderRadius.circular(48),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 5),
                                child: Icon(
                                  Icons.add,
                                  size: 20,
                                  color: CustomColor.whiteColor,
                                ),
                              ),
                              DynText(
                                t.prepaidAddBeneficiaryBtn,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  color: CustomColor.whiteColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class AddBeneficiaryBottomSheet extends StatefulWidget {
  const AddBeneficiaryBottomSheet({super.key});

  @override
  State<AddBeneficiaryBottomSheet> createState() =>
      _AddBeneficiaryBottomSheetState();
}

class _AddBeneficiaryBottomSheetState extends State<AddBeneficiaryBottomSheet> {
  final DashboardBloc _addCardBeneficiaryBloc = DashboardBloc();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _addCardBeneficiaryBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.commonSorryTitle,
            state.statusModel!.message!,
          );
        }

        if (state.statusModel?.status == 1) {
          CustomToast.showSuccess(
            context,
            t.commonHeyTitle,
            state.statusModel!.message!,
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            'prepaidCardBeneficiaryScreen',
            (route) => true,
          );
        }
      },
      child: BlocBuilder(
        bloc: _addCardBeneficiaryBloc,
        builder: (context, DashboardState state) {
          return Material(
            color: CustomColor.scaffoldBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: ProgressHUD(
              inAsyncCall: state.isloading,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                height: MediaQuery.of(context).size.height * 0.8,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              child: CustomImageWidget(
                                imagePath: StaticAssets.xClose,
                                imageType: 'svg',
                                height: 24,
                              ),
                            ),
                            DynText(
                              t.prepaidAddBeneficiaryTitle,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: CustomColor.black,
                              ),
                            ),
                            const SizedBox(width: 30),
                          ],
                        ),
                        const SizedBox(height: 20),
                        InputTextCustom(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          hint: t.commonEmailAddress,
                          label: t.commonEmailAddress,
                          autofocus: true,
                          isEmail: true,
                          isPassword: false,
                          onChanged: () {},
                        ),
                        InputTextCustom(
                          controller: _cardNumberController,
                          keyboardType: TextInputType.number,
                          hint: t.prepaidCardNumberHint,
                          label: t.prepaidCardNumberLast4Label,
                          isEmail: false,
                          isPassword: false,
                          onChanged: () {},
                        ),
                        const SizedBox(height: 20),
                        PrimaryButtonWidget(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              UserDataManager().addCardBeneficiaryEmailSave(
                                  _emailController.text);
                              UserDataManager().addCardBeneficiaryCardSave(
                                  _cardNumberController.text);

                              _addCardBeneficiaryBloc
                                  .add(AddCardBeneficiaryEvent());
                            }
                          },
                          buttonText: t.commonSubmit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SendMoneyBottomSheet extends StatefulWidget {
  const SendMoneyBottomSheet({super.key});

  @override
  State<SendMoneyBottomSheet> createState() => _SendMoneyBottomSheetState();
}

class _SendMoneyBottomSheetState extends State<SendMoneyBottomSheet> {
  final DashboardBloc _cardToCardTransferBloc = DashboardBloc();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _cardToCardTransferBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.commonSorryTitle,
            state.statusModel!.message!,
          );
        }

        if (state.cardToCardTransferFeeModel?.status == 1) {
          showModalBottomSheet(
            useSafeArea: true,
            context: context,
            isDismissible: true,
            enableDrag: true,
            isScrollControlled: true,
            backgroundColor: CustomColor.whiteColor,
            barrierColor: CustomColor.black.withValues(alpha: 0.2),
            builder: (context) => const SendMoneyDetailsBottomSheet(),
          );
        }
      },
      child: BlocBuilder(
        bloc: _cardToCardTransferBloc,
        builder: (context, DashboardState state) {
          return Material(
            color: CustomColor.scaffoldBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.7,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              child: CustomImageWidget(
                                imagePath: StaticAssets.xClose,
                                imageType: 'svg',
                                height: 24,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: DynText(
                                t.prepaidLoadCardTitle,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: CustomColor.black,
                                ),
                              ),
                            ),
                            const SizedBox(width: 30),
                          ],
                        ),
                        const SizedBox(height: 20),
                        InputTextCustom(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          hint: t.commonAmount,
                          label: t.commonAmount,
                          autofocus: true,
                          isEmail: false,
                          isPassword: false,
                          onChanged: () {},
                        ),
                        const SizedBox(height: 10),
                        PrimaryButtonWidget(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              UserDataManager().cardToCardTransferAmountSave(
                                  _amountController.text);

                              _cardToCardTransferBloc
                                  .add(CardToCardTransferFeesEvent());
                            }
                          },
                          buttonText: t.commonPay,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SendMoneyDetailsBottomSheet extends StatefulWidget {
  const SendMoneyDetailsBottomSheet({super.key});

  @override
  State<SendMoneyDetailsBottomSheet> createState() =>
      _SendMoneyDetailsBottomSheetState();
}

class _SendMoneyDetailsBottomSheetState
    extends State<SendMoneyDetailsBottomSheet> {
  final DashboardBloc _cardToCardTransferFeeBloc = DashboardBloc();

  @override
  void initState() {
    super.initState();
    _cardToCardTransferFeeBloc.add(CardToCardTransferFeesEvent());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener(
      bloc: _cardToCardTransferFeeBloc,
      listener: (context, DashboardState state) {
        if (state.statusModel?.status == 0) {
          CustomToast.showError(
            context,
            t.commonSorryTitle,
            state.statusModel!.message!,
          );
        }

        if (state.statusModel?.status == 1) {
          CustomToast.showSuccess(
            context,
            t.commonHeyTitle,
            state.statusModel!.message!,
          );
          Navigator.pushNamedAndRemoveUntil(
            context,
            'debitCardScreen',
            (route) => false,
          );
        }
      },
      child: BlocBuilder(
        bloc: _cardToCardTransferFeeBloc,
        builder: (context, DashboardState state) {
          final currency =
              state.cardToCardTransferFeeModel?.currecny?.toString() ?? '';
          final fee =
              state.cardToCardTransferFeeModel?.loadCardFee?.toString() ?? '';
          final totalPay =
              state.cardToCardTransferFeeModel?.totalPay?.toString() ?? '';

          return Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.6,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              width: MediaQuery.of(context).size.width,
              child: ProgressHUD(
                inAsyncCall: state.isloading,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: CustomImageWidget(
                              imagePath: StaticAssets.xClose,
                              imageType: 'svg',
                              height: 24,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: DynText(
                              t.prepaidCardToCardFeeTitle,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: CustomColor.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 30),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: CustomColor.hubContainerBgColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DynText(
                                  t.commonFee,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                DynText(
                                  "$currency $fee",
                                  textAlign: TextAlign.right,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black
                                        .withValues(alpha: 0.7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                DynText(
                                  t.commonTotalPay,
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                DynText(
                                  "$currency $totalPay",
                                  style: GoogleFonts.inter(
                                    color: CustomColor.black.withValues(alpha:0.7),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      PrimaryButtonWidget(
                        onPressed: () {
                          _cardToCardTransferFeeBloc
                              .add(CardToCardTransferConfirmEvent());
                        },
                        buttonText: t.commonConfirm,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
