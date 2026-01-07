// import 'package:gptbanqbusiness/Config/bloc/app_respotary.dart';
// import 'package:gptbanqbusiness/keys/User.dart';
// import 'package:gptbanqbusiness/cutom_weidget/input_textform.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
//
// // ⬇️ Add this import
// import '../../l10n/app_localizations.dart';
// import '../../widgets/buttons/default_back_button_widget.dart';
//
// class SteponeScreen extends StatefulWidget {
//   const SteponeScreen({super.key});
//
//   @override
//   State<SteponeScreen> createState() => _SteponeScreenState();
// }
//
// class _SteponeScreenState extends State<SteponeScreen> {
//   final _formkey = GlobalKey<FormState>();
//
//   final TextEditingController _name = TextEditingController();
//   final TextEditingController _lastname = TextEditingController();
//   final TextEditingController _dob = TextEditingController();
//   final TextEditingController _address = TextEditingController();
//   final TextEditingController _postalcode = TextEditingController();
//   final TextEditingController _city = TextEditingController();
//
//   bool active = false;
//
//   AppRespo appRespo = AppRespo();
//
//   @override
//   void initState() {
//     super.initState();
//     User.Screen = 'Signup';
//     appRespo.GetCountries();
//   }
//
//   void _refreshButtonState() {
//     if (_formkey.currentState?.validate() ?? false) {
//       setState(() => active = true);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final t = AppLocalizations.of(context)!;
//
//     return AnnotatedRegion<SystemUiOverlayStyle>(
//       value: const SystemUiOverlayStyle(
//         statusBarIconBrightness: Brightness.dark,
//         statusBarBrightness: Brightness.light,
//         statusBarColor: Colors.white,
//         systemNavigationBarIconBrightness: Brightness.dark,
//         systemNavigationBarColor: Colors.white,
//       ),
//       child: Scaffold(
//         resizeToAvoidBottomInset: true,
//         body: SafeArea(
//           child: GestureDetector(
//             onTap: () => FocusScope.of(context).unfocus(),
//             child: Container(
//               width: double.maxFinite,
//               height: double.maxFinite,
//               padding: const EdgeInsets.only(left: 25, right: 25, top: 40),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       DefaultBackButtonWidget(
//                           onTap: () => Navigator.pop(context)),
//                       const SizedBox.shrink(),
//                     ],
//                   ),
//                   const SizedBox(height: 15),
//                   DynText(
//                     t.stepOneTitle, // "Let's setup your bank account"
//                     style: GoogleFonts.inter(
//                       fontSize: 25,
//                       fontWeight: FontWeight.w500,
//                       color: Color(0xff2C2C2C),
//                     ),
//                   ),
//                   const SizedBox(height: 22),
//                   Form(
//                     key: _formkey,
//                     child: Expanded(
//                       child: ListView(
//                         shrinkWrap: true,
//                         children: [
//                           InputTextCustom(
//                             controller: _name,
//                             hint: t.firstNameHint,
//                             label: t.firstNameLabel,
//                             isEmail: false,
//                             isPassword: false,
//                             onChanged: _refreshButtonState,
//                           ),
//                           InputTextCustom(
//                             controller: _lastname,
//                             hint: t.lastNameHint,
//                             label: t.lastNameLabel,
//                             isEmail: false,
//                             isPassword: false,
//                             onChanged: _refreshButtonState,
//                           ),
//                           InputTextCustom(
//                             controller: _dob,
//                             hint: t.dobHint,
//                             label: t.dobLabel,
//                             isEmail: false,
//                             isPassword: false,
//                             readOnly: true,
//                             onTap: () async {
//                               final pickedDate = await showDatePicker(
//                                 context: context,
//                                 initialDate: DateTime.now(),
//                                 firstDate: DateTime(1920),
//                                 lastDate: DateTime.now(),
//                                 initialEntryMode:
//                                     DatePickerEntryMode.calendarOnly,
//                               );
//                               if (pickedDate != null) {
//                                 final formatted =
//                                     DateFormat('dd-MM-yyyy').format(pickedDate);
//                                 setState(() => _dob.text = formatted);
//                                 _refreshButtonState();
//                               }
//                             },
//                             onChanged: _refreshButtonState,
//                           ),
//                           InputTextCustom(
//                             controller: _address,
//                             hint: t.addressHint,
//                             label: t.addressLabel,
//                             isEmail: false,
//                             isPassword: false,
//                             onChanged: _refreshButtonState,
//                           ),
//                           InputTextCustom(
//                             controller: _city,
//                             hint: t.cityHint,
//                             label: t.cityLabel,
//                             isEmail: false,
//                             isPassword: false,
//                             onChanged: _refreshButtonState,
//                           ),
//                           InputTextCustom(
//                             controller: _postalcode,
//                             hint: t.postalCodeHint,
//                             label: t.postalCodeLabel,
//                             isEmail: false,
//                             isPassword: false,
//                             onChanged: _refreshButtonState,
//                           ),
//                           SizedBox(
//                             height: 60,
//                             width: double.infinity,
//                             child: ElevatedButton(
//                               onPressed: active
//                                   ? () {
//                                       if (_formkey.currentState!.validate()) {
//                                         User.Name = _name.text;
//                                         User.LastName = _lastname.text;
//                                         User.dob = _dob.text;
//                                         User.address = _address.text;
//                                         User.city = _city.text;
//                                         User.postcode = _postalcode.text;
//                                         Navigator.pushNamed(context, 'Step2');
//                                       }
//                                     }
//                                   : null,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xff10245C),
//                                 disabledBackgroundColor:
//                                     const Color(0xffC4C4C4),
//                                 elevation: 0,
//                                 shadowColor: Colors.transparent,
//                                 minimumSize: const Size.fromHeight(40),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(11),
//                                 ),
//                               ),
//                               child: DynText(
//                                 t.commonContinue,
//                                 style: GoogleFonts.inter(
//                                   color: Colors.white,
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
