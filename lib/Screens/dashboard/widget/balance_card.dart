import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/input_fields/custom_color.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    this.symbol,
    this.balance,
    this.provider,
    this.accountLabel,
    this.iban,
    this.currencyFlag,
  });

  final String? symbol, balance, provider, accountLabel, iban, currencyFlag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _box(),
      child: Row(
        children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('YOUR BALANCE',
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: CustomColor.inputFieldTitleTextColor)),
                const SizedBox(height: 8),
                RichText(
                    text: TextSpan(children: [
                  if ((symbol ?? '').isNotEmpty)
                    TextSpan(
                        text: symbol,
                        style: GoogleFonts.inter(
                            fontSize: 36,
                            color: CustomColor.inputFieldTitleTextColor)),
                  TextSpan(
                      text: balance ?? '0.00',
                      style: GoogleFonts.inter(
                          fontSize: 36, color: CustomColor.black)),
                ])),
                if (provider != 'wallet')
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text("${accountLabel ?? 'IBAN'}: ${iban ?? 'N/A'}",
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: CustomColor.inputFieldTitleTextColor)),
                  ),
              ])),
          if ((currencyFlag ?? '').isNotEmpty)
            CircleAvatar(
                radius: 18, backgroundImage: NetworkImage(currencyFlag!)),
        ],
      ),
    );
  }

  BoxDecoration _box() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 2.5))
        ],
      );
}
