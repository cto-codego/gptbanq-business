import 'package:gptbanqbusiness/utils/custom_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../translation/dyn_text.dart';

class ApproveNotfications {
  static void approveTransaction({
    String title = '',
    String body = '',
    BuildContext? context,
    final onConfirm,
    final onDecline,
  }) {
    showGeneralDialog(
      context: context!,
      pageBuilder: (BuildContext buildContext, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return Container(
          color: Colors.white,
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          child: Center(
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  children: [
                    Expanded(
                      child: ScrollConfiguration(
                        behavior: CustomScrollBehavior(),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 18, right: 18),
                          child: ListView(
                            // crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 20),
                              DynText(
                                title,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w600,
                                   
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 40),
                              Image.asset(
                                'images/bell.png',
                                color: const Color(0xff090B78),
                                width: 100,
                                height: 100,
                              ),
                              const SizedBox(height: 40),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(height: 20),
                                    DynText(
                                      body,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                         
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 100),
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(100),
                                    gradient: const LinearGradient(colors: [
                                      Color(0xff090B78),
                                      Color(0xff090B78)
                                    ])),
                                child: ElevatedButton(
                                  onPressed: onConfirm,
                                  style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15.0)),
                                      backgroundColor: Colors.transparent,
                                      elevation: 0,
                                      shadowColor: Colors.transparent,
                                      minimumSize: const Size.fromHeight(50)),
                                  child:  DynText(
                                    "Confirm",
                                    style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 16,
                                         
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 50),
                              InkWell(
                                onTap: onDecline,
                                child: Container(
                                  alignment: Alignment.center,
                                  width: double.infinity,
                                  height: 40,
                                  child: DynText(
                                    'Cancel',
                                    style: GoogleFonts.inter(
                                      color: Colors.black.withValues(alpha:0.7),
                                      fontSize: 16,
                                      decoration: TextDecoration.underline,
                                       
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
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
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha:0.1),
      transitionDuration: const Duration(milliseconds: 0),
    );
  }
}
