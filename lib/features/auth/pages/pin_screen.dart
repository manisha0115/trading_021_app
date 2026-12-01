
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../navigation/trading_home_screen.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  String enteredPin = '';
  String firstPin = '';

  bool isConfirming = false;
  bool isFirstTime = false;
  bool isLoading = true;
  bool isVerifying = false;

  final int pinLength = 4;

  @override
  void initState() {
    super.initState();
    checkPin();
  }

  // Check whether PIN already exists
  Future<void> checkPin() async {
    try {
      final savedPin = await storage.read(key: 'user_pin');

      if (!mounted) return;

      setState(() {
        isFirstTime = savedPin == null;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showError('Unable to check saved PIN.');
      debugPrint('PIN loading error: $e');
    }
  }

  // Numeric keypad input
  void onNumberTap(String number) {
    if (isVerifying || enteredPin.length >= pinLength) {
      return;
    }

    setState(() {
      enteredPin += number;
    });
  }

  // Backspace
  void onDelete() {
    if (isVerifying || enteredPin.isEmpty) return;

    setState(() {
      enteredPin = enteredPin.substring(0, enteredPin.length - 1);
    });
  }

  // Verify or create PIN
  Future<void> verifyPin() async {
    if (!mounted || isVerifying || enteredPin.length != pinLength) {
      return;
    }

    setState(() {
      isVerifying = true;
    });

    try {
      if (isFirstTime) {
        // First step: Create PIN
        if (!isConfirming) {
          firstPin = enteredPin;

          setState(() {
            enteredPin = '';
            isConfirming = true;
            isVerifying = false;
          });

          return;
        }

        // Second step: Confirm PIN
        if (firstPin == enteredPin) {
          await storage.write(
            key: 'user_pin',
            value: enteredPin,
          );

          if (!mounted) return;

          openMarketScreen();
        } else {
          setState(() {
            enteredPin = '';
            firstPin = '';
            isConfirming = false;
            isVerifying = false;
          });

          showError('PIN does not match. Create your PIN again.');
        }
      } else {
        // Verify existing PIN
        final savedPin = await storage.read(key: 'user_pin');

        if (!mounted) return;

        if (enteredPin == savedPin) {
          openMarketScreen();
        } else {
          setState(() {
            enteredPin = '';
            isVerifying = false;
          });

          showError('Incorrect PIN. Please try again.');
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        enteredPin = '';
        isVerifying = false;
      });

      showError('Something went wrong. Please try again.');
      debugPrint('PIN verification error: $e');
    }
  }

  // Navigate to Trading Home screen
  void openMarketScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const TradingHomeScreen(),
      ),
    );
  }

  // Show error message
  void showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF08090B),
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.greenAccent,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF08090B),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Welcome text
                const Text(
                  'Welcome',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                // PIN instruction
                Text(
                  isFirstTime
                      ? (isConfirming
                      ? 'Confirm your Trading PIN'
                      : 'Create your Trading PIN')
                      : 'Enter your Trading PIN',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 20),

                // PIN boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(pinLength, (index) {
                    final active = index == enteredPin.length;
                    final filled = index < enteredPin.length;

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 62,
                      height: 65,
                      decoration: BoxDecoration(
                        color: const Color(0xFF15171B),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: active
                              ? Colors.greenAccent
                              : const Color(0xFF292B30),
                          width: active ? 2 : 1.5,
                        ),
                      ),
                      child: Center(
                        child: filled
                            ? const Icon(
                          Icons.circle,
                          size: 13,
                          color: Colors.white,
                        )
                            : null,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 22),

                // Numeric keypad
                buildKeypad(),

                const SizedBox(height: 15),

                // Enter PIN button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed:
                      enteredPin.length == pinLength && !isVerifying
                          ? verifyPin
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C69A),
                        disabledBackgroundColor: Colors.grey.shade800,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isVerifying
                          ? const SizedBox(
                        height: 23,
                        width: 23,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'Enter PIN',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Numeric keypad
  Widget buildKeypad() {
    final numbers = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '', '0', 'delete',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: numbers.length,
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 5,
          crossAxisSpacing: 12,
          childAspectRatio: 1.8,
        ),
        itemBuilder: (context, index) {
          final value = numbers[index];

          if (value.isEmpty) {
            return const SizedBox();
          }

          return InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: isVerifying
                ? null
                : () {
              if (value == 'delete') {
                onDelete();
              } else {
                onNumberTap(value);
              }
            },
            child: Center(
              child: value == 'delete'
                  ? const Icon(
                Icons.backspace_outlined,
                color: Colors.white,
                size: 30,
              )
                  : Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
