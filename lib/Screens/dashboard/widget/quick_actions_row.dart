import 'package:gptbanqbusiness/widgets/buttons/custom_circle_button_widget.dart';
import 'package:flutter/material.dart';

import '../../../utils/assets.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({
    super.key,
    required this.showDeposit,
    required this.showConversion,
    required this.showMoveBalance,
    required this.onTransfer,
    required this.onDeposit,
    required this.onConvert,
    required this.onWalletTransfer,
    required this.onBankTap,
  });

  final bool showDeposit, showConversion, showMoveBalance;
  final VoidCallback onTransfer,
      onDeposit,
      onConvert,
      onWalletTransfer,
      onBankTap;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      CustomCircleButtonWidget(
          icon: StaticAssets.arrowUpRight, onPressed: onTransfer),
      if (showDeposit)
        CustomCircleButtonWidget(
            transferButton: false,
            icon: StaticAssets.arrowDownLeft,
            onPressed: onDeposit),
      if (showConversion)
        CustomCircleButtonWidget(
            icon: StaticAssets.exchangeIcon, onPressed: onConvert),
      if (showMoveBalance)
        CustomCircleButtonWidget(
            icon: StaticAssets.walletTransferIcon, onPressed: onWalletTransfer),
      CustomCircleButtonWidget(icon: StaticAssets.bank, onPressed: onBankTap),
    ]);
  }
}
