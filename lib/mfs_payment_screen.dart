import 'dart:math';
import 'package:flutter/material.dart';

class MfsPaymentScreen extends StatefulWidget {
  final num amount;

  const MfsPaymentScreen({super.key, required this.amount});

  @override
  State<MfsPaymentScreen> createState() => _MfsPaymentScreenState();
}

class _MfsPaymentScreenState extends State<MfsPaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();

  String _selectedProvider = 'bKash';
  String? _generatedOtp;

  bool _otpSent = false;
  bool _isLoading = false;

  final List<String> _providers = const ['bKash', 'Nagad', 'Rocket', 'Other'];

  @override
  void dispose() {
    _mobileController.dispose();
    _otpController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  IconData _providerIcon(String provider) {
    switch (provider) {
      case 'bKash':
        return Icons.send_to_mobile_rounded;
      case 'Nagad':
        return Icons.account_balance_wallet_rounded;
      case 'Rocket':
        return Icons.rocket_launch_rounded;
      default:
        return Icons.payments_rounded;
    }
  }

  Color _providerColor(String provider) {
    switch (provider) {
      case 'bKash':
        return const Color(0xFFE91E63);
      case 'Nagad':
        return const Color(0xFFFF9800);
      case 'Rocket':
        return const Color(0xFF673AB7);
      default:
        return const Color(0xFF7E57C2);
    }
  }

  Widget _providerItem(String provider) {
    final color = _providerColor(provider);

    return Row(
      children: [
        Container(
          height: 32,
          width: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_providerIcon(provider), color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          provider,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(
    String label, {
    String? hint,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFD1C4E9)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF7E57C2), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  bool _isValidMobile(String number) {
    return RegExp(r'^01[0-9]{9}$').hasMatch(number);
  }

  void _sendOtp() {
    final mobile = _mobileController.text.trim();

    if (mobile.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter your number')));
      return;
    }

    if (!_isValidMobile(mobile)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid mobile number')),
      );
      return;
    }

    final otp = (100000 + Random().nextInt(900000)).toString();

    setState(() {
      _generatedOtp = otp;
      _otpSent = true;
      _otpController.clear();
      _pinController.clear();
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Verification Code'),
          content: Text(
            'A verification code has been sent to $mobile.\n\n'
            'Your OTP is: $otp\n\n'
            'Enter this code and your Security PIN to continue.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmPayment() async {
    FocusScope.of(context).unfocus();

    if (!_otpSent || _generatedOtp == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please request OTP first')));
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_otpController.text.trim() != _generatedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect verification code')),
      );
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() => _isLoading = false);

    Navigator.pop(context, {
      'paid': true,
      'provider': _selectedProvider,
      'mobile': _mobileController.text.trim(),
    });
  }

  void _cancelPayment() {
    Navigator.pop(context, {'paid': false});
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = _providerColor(_selectedProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'MFS Payment',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7E57C2), Color(0xFFB39DDB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Mobile Financial Service',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Pay ৳${widget.amount.toStringAsFixed(0)} securely',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            value: _selectedProvider,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              'Payment Method',
                              hint: 'Choose provider',
                              icon: Icons.payments_outlined,
                            ),
                            selectedItemBuilder: (context) {
                              return _providers.map((provider) {
                                return _providerItem(provider);
                              }).toList();
                            },
                            items: _providers.map((provider) {
                              return DropdownMenuItem<String>(
                                value: provider,
                                child: _providerItem(provider),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedProvider = value;
                                  _otpSent = false;
                                  _generatedOtp = null;
                                  _otpController.clear();
                                  _pinController.clear();
                                });
                              }
                            },
                          ),

                          const SizedBox(height: 16),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selectedColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selectedColor.withOpacity(0.25),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _providerIcon(_selectedProvider),
                                  color: selectedColor,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'You selected $_selectedProvider for this payment.',
                                    style: TextStyle(
                                      color: selectedColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _mobileController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            decoration: _inputDecoration(
                              'Enter your number',
                              hint: '01XXXXXXXXX',
                              icon: Icons.phone_outlined,
                            ),
                            onChanged: (_) {
                              if (_otpSent) {
                                setState(() {
                                  _otpSent = false;
                                  _generatedOtp = null;
                                  _otpController.clear();
                                  _pinController.clear();
                                });
                              }
                            },
                            validator: (value) {
                              final number = value?.trim() ?? '';

                              if (number.isEmpty) {
                                return 'Please enter your number';
                              }

                              if (!_isValidMobile(number)) {
                                return 'Enter a valid mobile number';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _isLoading ? null : _sendOtp,
                              icon: const Icon(Icons.sms_outlined),
                              label: Text(
                                _otpSent
                                    ? 'Resend Verification Code'
                                    : 'Get Verification Code',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF7E57C2),
                                side: const BorderSide(
                                  color: Color(0xFF7E57C2),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),

                          if (_otpSent) ...[
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                'Verification Code',
                                hint: 'Enter 6-digit code',
                                icon: Icons.verified_user_outlined,
                              ),
                              validator: (value) {
                                final otp = value?.trim() ?? '';

                                if (otp.isEmpty) {
                                  return 'Please enter verification code';
                                }

                                if (!RegExp(r'^[0-9]{6}$').hasMatch(otp)) {
                                  return 'Code must be 6 digits';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            TextFormField(
                              controller: _pinController,
                              keyboardType: TextInputType.number,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              decoration: _inputDecoration(
                                'Security PIN',
                                hint: 'Enter your Security PIN',
                                icon: Icons.lock_outline,
                              ),
                              validator: (value) {
                                final pin = value?.trim() ?? '';

                                if (pin.isEmpty) {
                                  return 'Please enter Security PIN';
                                }

                                if (!RegExp(r'^[0-9]{5}$').hasMatch(pin)) {
                                  return 'Security PIN must be 5 digits';
                                }

                                return null;
                              },
                            ),
                          ],

                          const SizedBox(height: 22),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton(
                              onPressed: _isLoading ? null : _confirmPayment,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF7E57C2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                _isLoading
                                    ? 'Processing...'
                                    : 'Confirm Payment',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton(
                              onPressed: _isLoading ? null : _cancelPayment,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF7E57C2),
                                side: const BorderSide(
                                  color: Color(0xFF7E57C2),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
