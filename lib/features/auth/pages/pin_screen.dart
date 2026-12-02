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

  void onNumberTap(String number) {
    if (isVerifying || enteredPin.length >= pinLength) return;

    setState(() {
      enteredPin += number;
    });
  }

  void onDelete() {
    if (isVerifying || enteredPin.isEmpty) return;

    setState(() {
      enteredPin = enteredPin.substring(0, enteredPin.length - 1);
    });
  }

  Future<void> verifyPin() async {
    if (!mounted || isVerifying || enteredPin.length != pinLength) return;

    setState(() {
      isVerifying = true;
    });

    try {
      if (isFirstTime) {
        if (!isConfirming) {
          firstPin = enteredPin;

          setState(() {
            enteredPin = '';
            isConfirming = true;
            isVerifying = false;
          });
          return;
        }

        if (firstPin == enteredPin) {
          await storage.write(key: 'user_pin', value: enteredPin);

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

  void openMarketScreen() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const TradingHomeScreen(),
      ),
    );
  }

  void showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Center(
          child: CircularProgressIndicator(color: colors.primary),
        ),
      );
    }

    final instruction = isFirstTime
        ? (isConfirming ? 'Confirm your 4-digit PIN' : 'Create your 4-digit PIN')
        : 'Enter your 4-digit PIN';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 8),
                      Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '021',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Text(
                            'Welcome',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            instruction,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 34),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(pinLength, (index) {
                                final filled = index < enteredPin.length;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  margin: const EdgeInsets.symmetric(horizontal: 12),
                                  width: 15,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: filled ? colors.primary : Colors.transparent,
                                    border: Border.all(
                                      color: filled ? colors.primary : colors.outline,
                                      width: 1.8,
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              isVerifying
                                  ? 'Verifying PIN...'
                                  : isFirstTime
                                  ? (isConfirming
                                  ? 'Re-enter the PIN to confirm'
                                  : 'Choose a secure PIN')
                                  : 'Your account is protected',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: 12,
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.75,
                            ),
                            itemBuilder: (context, index) {
                              const values = [
                                '1', '2', '3',
                                '4', '5', '6',
                                '7', '8', '9',
                                '.', '0', 'delete',
                              ];
                              final value = values[index];

                              if (value.isEmpty) return const SizedBox.shrink();

                              final isDelete = value == 'delete';

                              return Material(
                                color: isDelete
                                    ? colors.surfaceContainerLow
                                    : colors.surface,
                                borderRadius: BorderRadius.circular(8),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: isVerifying
                                      ? null
                                      : () {
                                    if (isDelete) {
                                      onDelete();
                                    } else {
                                      onNumberTap(value);
                                    }
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: colors.outlineVariant,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: isDelete
                                        ? Icon(
                                      Icons.backspace_outlined,
                                      color: colors.onSurface,
                                      size: 23,
                                    )
                                        : Text(
                                      value,
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: const [],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton(
                              onPressed: enteredPin.length == pinLength && !isVerifying
                                  ? verifyPin
                                  : null,
                              child: isVerifying
                                  ? const SizedBox(
                                width: 21,
                                height: 21,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                                  : Text(
                                isFirstTime
                                    ? (isConfirming ? 'Confirm PIN' : 'Continue')
                                    : 'Unlock',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
