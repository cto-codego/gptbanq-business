import 'package:gptbanqbusiness/Screens/transfer_screen/send_money.dart';
import 'package:gptbanqbusiness/Screens/transfer_screen/bloc/transfer_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Models/binficary_model.dart';
import '../../keys/User.dart';
import '../../l10n/app_localizations.dart';
import '../../translation/dyn_text.dart';
import '../../utils/assets.dart';
import '../../utils/input_fields/custom_color.dart';
import '../../widgets/buttons/default_back_button_widget.dart';
import '../../widgets/custom_image_widget.dart';
import '../../widgets/input_fields/search_input_widget.dart';
import '../../widgets/toast/custom_toast.dart';

class BeneficiaryListScreen extends StatefulWidget {
  const BeneficiaryListScreen({super.key});

  @override
  State<BeneficiaryListScreen> createState() => _BeneficiaryListScreenState();
}

class _BeneficiaryListScreenState extends State<BeneficiaryListScreen> {
  final TransferBloc _transferBloc = TransferBloc();
  final TextEditingController _searchController = TextEditingController();
  List<Datum> _filteredBeneficiaries = []; // Store filtered beneficiaries

  @override
  void initState() {
    super.initState();
    User.Screen = 'beneficiary';
    _transferBloc.add(binficarylistEvent(ibanId: User.ibanId));
  }

  void _filterBeneficiaries(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredBeneficiaries = _transferBloc.state.binficaryModel!.data!;
      });
    } else {
      setState(() {
        _filteredBeneficiaries = _transferBloc.state.binficaryModel!.data!
            .where((beneficiary) =>
                beneficiary.name!.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // <-- added

    return Scaffold(
      backgroundColor: CustomColor.whiteColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: BlocListener(
          bloc: _transferBloc,
          listener: (context, TransferState state) {
            if (state.statusModel?.status == 1) {
              _transferBloc.add(binficarylistEvent(ibanId: User.ibanId));
            } else if (state.statusModel?.status == 0) {
              CustomToast.showError(
                context,
                t.commonSorryBang, // was "Sorry!"
                state.statusModel!.message!,
              );
            }
          },
          child: BlocBuilder<TransferBloc, TransferState>(
            bloc: _transferBloc,
            builder: (context, TransferState state) {
              if (_filteredBeneficiaries.isEmpty &&
                  state.binficaryModel != null) {
                _filteredBeneficiaries = state.binficaryModel!.data!;
              }

              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    margin: const EdgeInsets.only(
                        left: 16, right: 16, top: 20, bottom: 70),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        appBarSection(context, state),
                        _filteredBeneficiaries.isNotEmpty
                            ? SearchInputWidget(
                                controller: _searchController,
                                hintText: t.commonSearch, // was "Search"
                                onSearchChanged: (value) {
                                  _filterBeneficiaries(value);
                                },
                              )
                            : const SizedBox(),
                        const SizedBox(height: 10),
                        _filteredBeneficiaries.isNotEmpty
                            ? Expanded(
                                child: ListView.builder(
                                  itemCount: _filteredBeneficiaries.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return Slidable(
                                      endActionPane: ActionPane(
                                        motion: const ScrollMotion(),
                                        children: [
                                          SlidableAction(
                                            label:
                                                t.commonDelete, // was 'Delete'
                                            backgroundColor: Colors.red,
                                            icon: Icons.delete,
                                            onPressed: ((context) {
                                              _transferBloc.add(
                                                DeleteBeneficiaryEvent(
                                                  uniqueId:
                                                      _filteredBeneficiaries[
                                                              index]
                                                          .uniqueId,
                                                ),
                                              );
                                            }),
                                          ),
                                        ],
                                      ),
                                      child: InkWell(
                                        onTap: () {
                                          if (_filteredBeneficiaries[index]
                                                  .beneficaryStatus ==
                                              1) {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    SendMoneyScreen(
                                                  name: _filteredBeneficiaries[
                                                          index]
                                                      .name,
                                                  account:
                                                      _filteredBeneficiaries[
                                                              index]
                                                          .account,
                                                  image: _filteredBeneficiaries[
                                                          index]
                                                      .profileimage,
                                                  id: _filteredBeneficiaries[
                                                          index]
                                                      .uniqueId!,
                                                  accountType:
                                                      _filteredBeneficiaries[
                                                              index]
                                                          .accountType,
                                                  symbol:
                                                      _filteredBeneficiaries[
                                                              index]
                                                          .currency,
                                                ),
                                              ),
                                            );
                                          } else if (_filteredBeneficiaries[
                                                      index]
                                                  .beneficaryStatus ==
                                              0) {
                                            CustomToast.showError(
                                              context,
                                              t.commonSorryBang, // was "Sorry!"
                                              _filteredBeneficiaries[index]
                                                  .beneficaryMsg!,
                                            );
                                          }
                                        },
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              vertical: 10),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8, horizontal: 0),
                                          decoration: BoxDecoration(
                                            color: CustomColor.whiteColor,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: CustomColor.black
                                                    .withValues(alpha:0.3),
                                                offset: const Offset(0, 2),
                                                blurRadius: 8,
                                                spreadRadius: -4,
                                              ),
                                            ],
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Row(
                                                  children: [
                                                    Container(
                                                      width: 44,
                                                      height: 44,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 7),
                                                      alignment:
                                                          Alignment.center,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        image: DecorationImage(
                                                          image: NetworkImage(
                                                            _filteredBeneficiaries[
                                                                    index]
                                                                .profileimage!,
                                                          ),
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          _filteredBeneficiaries[
                                                                  index]
                                                              .name!,
                                                          style:
                                                              GoogleFonts.inter(
                                                            color: _filteredBeneficiaries[
                                                                            index]
                                                                        .beneficaryStatus ==
                                                                    1
                                                                ? CustomColor
                                                                    .black
                                                                : CustomColor
                                                                    .black
                                                                    .withValues(alpha:
                                                                        0.2),
                                                            fontSize: 15,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        DynText(
                                                          "${t.accountTypeLabel}: ${_filteredBeneficiaries[index].accountType!}",
                                                          // was "Account Type: ..."
                                                          style:
                                                              GoogleFonts.inter(
                                                            color: _filteredBeneficiaries[
                                                                            index]
                                                                        .beneficaryStatus ==
                                                                    1
                                                                ? CustomColor
                                                                    .black
                                                                    .withValues(alpha:
                                                                        0.6)
                                                                : CustomColor
                                                                    .black
                                                                    .withValues(alpha:
                                                                        0.2),
                                                            fontSize: 11,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  height: 25,
                                                  width: 25,
                                                  alignment: Alignment.center,
                                                  margin: const EdgeInsets
                                                      .symmetric(horizontal: 5),
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    image: DecorationImage(
                                                      image: NetworkImage(
                                                          _filteredBeneficiaries[
                                                                  index]
                                                              .flag!),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomImageWidget(
                                      imagePath: StaticAssets.noTransaction,
                                      imageType: 'svg',
                                      height: 130,
                                    ),
                                    DynText(
                                      t.noBeneficiaryTitle, // was 'No Beneficiary'
                                      style: GoogleFonts.inter(
                                        color:
                                            CustomColor.black.withValues(alpha:0.6),
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'dynamicAddBeneficiaryScreen',
                          (route) => false,
                        );
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: MediaQuery.of(context).size.width * 0.85,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: CustomColor.primaryColor,
                          borderRadius: BorderRadius.circular(48),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(right: 5),
                              child: Icon(Icons.add,
                                  size: 20, color: Colors.white),
                            ),
                            DynText(
                              t.addBeneficiary,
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
              );
            },
          ),
        ),
      ),
    );
  }

  Container appBarSection(BuildContext context, state) {
    final t = AppLocalizations.of(context)!; // <-- added
    return Container(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DefaultBackButtonWidget(
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                  context, 'dashboard', (route) => false);
            },
          ),
          DynText(
            t.beneficiaryListTitle, // was 'Beneficiary List'
            style: GoogleFonts.inter(
              color: CustomColor.black,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(width: 20),
        ],
      ),
    );
  }
}
