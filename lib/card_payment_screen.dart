import 'dart:math';
import 'package:flutter/material.dart';

class CardPaymentScreen extends StatefulWidget {
  final num amount;

  const CardPaymentScreen({super.key, required this.amount});

  @override
  State<CardPaymentScreen> createState() => _CardPaymentScreenState();
}

class _CardPaymentScreenState extends State<CardPaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _cardController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _otpController = TextEditingController();

  String _selectedCardType = 'Visa';
  String? _generatedOtp;

  bool _otpSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _cardController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  String _cleanCardNumber() {
    return _cardController.text.replaceAll(RegExp(r'\s+'), '');
  }

  Color _cardColor() {
    if (_selectedCardType == 'Visa') return const Color(0xFF1A237E);
    return const Color(0xFFE65100);
  }

  IconData _cardIcon() {
    if (_selectedCardType == 'Visa') return Icons.credit_card_rounded;
    return Icons.payment_rounded;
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

  void _resetVerification() {
    setState(() {
      _otpSent = false;
      _generatedOtp = null;
      _otpController.clear();
    });
  }

  void _formatCardNumber(String value) {
    final clean = value.replaceAll(RegExp(r'\D'), '');

    final buffer = StringBuffer();

    for (int i = 0; i < clean.length; i++) {
      if (i != 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(clean[i]);
    }

    final formatted = buffer.toString();

    if (formatted != _cardController.text) {
      _cardController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    _resetVerification();
  }

  void _formatExpiry(String value) {
    final clean = value.replaceAll(RegExp(r'\D'), '');

    String formatted = clean;

    if (clean.length >= 3) {
      formatted = '${clean.substring(0, 2)}/${clean.substring(2)}';
    }

    if (formatted.length > 5) {
      formatted = formatted.substring(0, 5);
    }

    if (formatted != _expiryController.text) {
      _expiryController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    _resetVerification();
  }

  bool _isValidExpiry(String value) {
    if (!RegExp(r'^(0[1-9]|1[0-2])\/[0-9]{2}$').hasMatch(value)) {
      return false;
    }

    final parts = value.split('/');
    final month = int.tryParse(parts[0]);
    final year = int.tryParse('20${parts[1]}');

    if (month == null || year == null) return false;

    final now = DateTime.now();
    final expiryDate = DateTime(year, month + 1, 0);

    return expiryDate.isAfter(now);
  }

  bool _matchesSelectedType(String cardNumber) {
    if (_selectedCardType == 'Visa') return cardNumber.startsWith('4');
    if (_selectedCardType == 'Mastercard') return cardNumber.startsWith('5');
    return false;
  }

  String _cardNumberError(String cardNumber) {
    if (cardNumber.isEmpty) {
      return 'Please enter card number';
    }

    if (!RegExp(r'^[0-9]{16}$').hasMatch(cardNumber)) {
      return 'Enter a valid 16-digit card number';
    }

    if (!_matchesSelectedType(cardNumber)) {
      return _selectedCardType == 'Visa'
          ? 'Visa card number must start with 4'
          : 'Mastercard number must start with 5';
    }

    return '';
  }

  void _sendOtp() {
    final cardNumber = _cleanCardNumber();

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter cardholder name')),
      );
      return;
    }

    final cardError = _cardNumberError(cardNumber);
    if (cardError.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(cardError)));
      return;
    }

    if (!_isValidExpiry(_expiryController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid expiry date')),
      );
      return;
    }

    if (!RegExp(r'^[0-9]{3}$').hasMatch(_cvvController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 3-digit security code')),
      );
      return;
    }

    final otp = (100000 + Random().nextInt(900000)).toString();
    final lastFour = cardNumber.substring(cardNumber.length - 4);

    setState(() {
      _generatedOtp = otp;
      _otpSent = true;
      _otpController.clear();
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Secure Payment Verification'),
          content: Text(
            'A verification code has been generated for your $_selectedCardType card ending in $lastFour.\n\n'
            'Verification Code: $otp\n\n'
            'Please enter the code below to complete your transaction.',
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please get verification code first')),
      );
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

    final cardNumber = _cleanCardNumber();
    final lastFour = cardNumber.substring(cardNumber.length - 4);

    Navigator.pop(context, {
      'paid': true,
      'cardType': _selectedCardType,
      'lastFour': lastFour,
    });
  }

  void _cancelPayment() {
    Navigator.pop(context, {'paid': false});
  }

  Widget _cardTypeOption(String type, IconData icon, Color color) {
    final bool selected = _selectedCardType == type;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCardType = type;
            _otpSent = false;
            _generatedOtp = null;
            _otpController.clear();
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.12) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? color : const Color(0xFFD1C4E9),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? color : Colors.grey, size: 22),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    type,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? color : const Color(0xFF555555),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardColor();

    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Card Payment',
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
                      gradient: LinearGradient(
                        colors: [cardColor, const Color(0xFFB39DDB)],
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
                          child: Icon(
                            _cardIcon(),
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Credit / Debit Card',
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
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Select Card Type',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2A2A2A),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Row(
                            children: [
                              _cardTypeOption(
                                'Visa',
                                Icons.credit_card_rounded,
                                const Color(0xFF1A237E),
                              ),
                              const SizedBox(width: 12),
                              _cardTypeOption(
                                'Mastercard',
                                Icons.payment_rounded,
                                const Color(0xFFE65100),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: cardColor.withOpacity(0.25),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(_cardIcon(), color: cardColor),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '$_selectedCardType selected',
                                    style: TextStyle(
                                      color: cardColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: _inputDecoration(
                              'Cardholder Name',
                              hint: 'Name on card',
                              icon: Icons.person_outline,
                            ),
                            onChanged: (_) => _resetVerification(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter cardholder name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _cardController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            maxLength: 19,
                            decoration: _inputDecoration(
                              'Debit / Credit Card Number',
                              hint: _selectedCardType == 'Visa'
                                  ? '4XXX XXXX XXXX XXXX'
                                  : '5XXX XXXX XXXX XXXX',
                              icon: Icons.credit_card,
                            ).copyWith(counterText: ''),
                            onChanged: _formatCardNumber,
                            validator: (value) {
                              final cardError = _cardNumberError(
                                _cleanCardNumber(),
                              );
                              if (cardError.isNotEmpty) return cardError;
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _expiryController,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.next,
                                  maxLength: 5,
                                  decoration: _inputDecoration(
                                    'Expiry Date',
                                    hint: 'MM/YY',
                                    icon: Icons.calendar_month_outlined,
                                  ).copyWith(counterText: ''),
                                  onChanged: _formatExpiry,
                                  validator: (value) {
                                    final expiry = value?.trim() ?? '';

                                    if (expiry.isEmpty) {
                                      return 'Required';
                                    }

                                    if (!_isValidExpiry(expiry)) {
                                      return 'Invalid';
                                    }

                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _cvvController,
                                  keyboardType: TextInputType.number,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                  maxLength: 3,
                                  decoration: _inputDecoration(
                                    'Security Code',
                                    hint: 'CVV',
                                    icon: Icons.lock_outline,
                                  ).copyWith(counterText: ''),
                                  onChanged: (_) => _resetVerification(),
                                  validator: (value) {
                                    final cvv = value?.trim() ?? '';

                                    if (cvv.isEmpty) {
                                      return 'Required';
                                    }

                                    if (!RegExp(r'^[0-9]{3}$').hasMatch(cvv)) {
                                      return 'Invalid';
                                    }

                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _isLoading ? null : _sendOtp,
                              icon: const Icon(Icons.verified_user_outlined),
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
                              textInputAction: TextInputAction.done,
                              decoration: _inputDecoration(
                                'Verification Code',
                                hint: 'Enter 6-digit code',
                                icon: Icons.password_outlined,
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

                  const SizedBox(height: 14),

                  const Text(
                    'Test card numbers: Visa 4111 1111 1111 1111 • Mastercard 5555 5555 5555 4444',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 12,
                      height: 1.4,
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
