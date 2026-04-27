import 'package:gptbanqbusiness/utils/connectionStatusSingleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NoNetworkConnectionScreen extends StatefulWidget {
  static const id = 'NoNetworkConnectionScreen';

  const NoNetworkConnectionScreen({super.key});
  @override
  _NoNetworkConnectionScreenState createState() =>
      _NoNetworkConnectionScreenState();
}

class _NoNetworkConnectionScreenState extends State<NoNetworkConnectionScreen> {
  bool _isChecking = false;

  Future<void> _retryConnection() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    final connected = await ConnectionStatusSingleton.getInstance()
        .isConnectedToInternet();

    if (!mounted) return;

    if (connected) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Still offline. Please try again.')),
      );
    }

    setState(() => _isChecking = false);
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          statusBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white),
      child: WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F7FF),
          resizeToAvoidBottomInset: false,
          body: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFEAF0FF), Color(0xFFF8FAFF)],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 26),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE0E7FF)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1B001C7A),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDF2FF),
                            borderRadius: BorderRadius.circular(42),
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            color: Color(0xFF2A3F8F),
                            size: 42,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'No Internet Connection',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF0E1E55),
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'pop',
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Network unavailable right now. Check Wi-Fi or mobile data, then try again.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF4B5889),
                            fontSize: 14,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'pop',
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isChecking ? null : _retryConnection,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1434A4),
                              disabledBackgroundColor: const Color(0xFF8A98C7),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: _isChecking
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded),
                            label: Text(
                              _isChecking ? 'Checking...' : 'Retry Connection',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'pop',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
