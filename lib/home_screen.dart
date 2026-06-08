import 'package:flutter/material.dart';
import 'package:help_net/mfs_payment_screen.dart';
import 'package:help_net/card_payment_screen.dart';
import 'package:help_net/profile_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'volunteer_screen.dart';
import 'history_screen.dart';
import 'emergency_support_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<num> _fetchRemainingAmount() async {
    final donations = await _supabase.from('donations').select('amount');
    final adminUsage = await _supabase.from('donation_usage').select('amount');

    final fundRequests = await _supabase
        .from('fund_requests')
        .select('approved_amount, status')
        .eq('status', 'approved');

    num totalDonation = 0;
    num totalAdminUsed = 0;
    num totalFundUsed = 0;

    for (final item in donations) {
      totalDonation += num.tryParse(item['amount'].toString()) ?? 0;
    }

    for (final item in adminUsage) {
      totalAdminUsed += num.tryParse(item['amount'].toString()) ?? 0;
    }

    for (final item in fundRequests) {
      totalFundUsed += num.tryParse(item['approved_amount'].toString()) ?? 0;
    }

    return totalDonation - totalAdminUsed - totalFundUsed;
  }

  void _openDonationForm(
    BuildContext context,
    String causeTitle,
    IconData icon,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DonationFormScreen(causeTitle: causeTitle, icon: icon),
      ),
    );
  }

  void _openHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
  }

  void _openEmergencySupport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmergencySupportScreen()),
    );
  }

  String _money(num amount) => '৳${amount.toStringAsFixed(0)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF8F5FF,
      ), // Softer, more premium base lavender
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Friendly App Header Text
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome Back,',
                                    style: TextStyle(
                                      color: Colors.purple.shade900.withOpacity(
                                        0.5,
                                      ),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'HelpNet Portal',
                                    style: TextStyle(
                                      color: Color(0xFF4A148C),
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const HomeScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF7E57C2,
                                    ).withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.refresh_rounded,
                                    color: Color(0xFF7E57C2),
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Wallet Balance Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF5E35B1),
                                  Color(0xFF7E57C2),
                                  Color(0xFF9E79DB),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF5E35B1,
                                  ).withOpacity(0.24),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: FutureBuilder<num>(
                              future: _fetchRemainingAmount(),
                              builder: (context, snapshot) {
                                final remaining = snapshot.data ?? 0;

                                return Row(
                                  children: [
                                    Container(
                                      height: 56,
                                      width: 56,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Icon(
                                        Icons.account_balance_wallet_rounded,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'AVAILABLE DONATION POOL',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.75,
                                              ),
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            snapshot.connectionState ==
                                                    ConnectionState.waiting
                                                ? 'Updating...'
                                                : _money(remaining),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 32,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Modern Emergency Banner
                          GestureDetector(
                            onTap: () => _openEmergencySupport(context),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: const Color(
                                    0xFF7E57C2,
                                  ).withOpacity(0.15),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 44,
                                    width: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFE81B60,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.volunteer_activism_rounded,
                                      color: Color(0xFFE81B60),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Emergency Support & Logs',
                                          style: TextStyle(
                                            color: Color(0xFF2A2A2A),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Transparency records & fund requests',
                                          style: TextStyle(
                                            color: Colors.black54,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16,
                                    color: Color(0xFF7E57C2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Section Title
                          const Row(
                            children: [
                              Icon(
                                Icons.campaign_rounded,
                                color: Color(0xFF7E57C2),
                                size: 22,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Active Campaigns',
                                style: TextStyle(
                                  color: Color(0xFF2A2A2A),
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Bounded, Responsive Grid Layout
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;
                              final cardWidth = (width - 16) / 2;

                              return GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio:
                                    cardWidth /
                                    195, // Fixed secure bounding height ratio
                                children: [
                                  _CampaignCard(
                                    title: 'Post Flood Relief',
                                    causeTitle: 'Post Flood Relief',
                                    color1: const Color(0xFF4A148C),
                                    color2: const Color(0xFF7E57C2),
                                    icon: Icons.water_drop_rounded,
                                    onTap: () => _openDonationForm(
                                      context,
                                      'Post Flood Relief',
                                      Icons.water_drop_rounded,
                                    ),
                                  ),
                                  _CampaignCard(
                                    title: 'Fight Deforestation',
                                    causeTitle: 'Fight Deforestation',
                                    color1: const Color(0xFF2E7D32),
                                    color2: const Color(0xFF81C784),
                                    icon: Icons.forest_rounded,
                                    onTap: () => _openDonationForm(
                                      context,
                                      'Fight Deforestation',
                                      Icons.forest_rounded,
                                    ),
                                  ),
                                  _CampaignCard(
                                    title: 'Rescuing Wildlife',
                                    causeTitle: 'Rescuing Wildlife',
                                    color1: const Color(0xFFEF6C00),
                                    color2: const Color(0xFFFFB74D),
                                    icon: Icons.pets_rounded,
                                    onTap: () => _openDonationForm(
                                      context,
                                      'Rescuing Wildlife',
                                      Icons.pets_rounded,
                                    ),
                                  ),
                                  _CampaignCard(
                                    title: 'Children Education',
                                    causeTitle: 'Helpless Children Education',
                                    color1: const Color(0xFF0277BD),
                                    color2: const Color(0xFF4FC3F7),
                                    icon: Icons.school_rounded,
                                    onTap: () => _openDonationForm(
                                      context,
                                      'Helpless Children Education',
                                      Icons.school_rounded,
                                    ),
                                  ),
                                  _CampaignCard(
                                    title: 'Orphan Support',
                                    causeTitle: 'Orphan Welfare Donation',
                                    color1: const Color(0xFFC2185B),
                                    color2: const Color(0xFFF06292),
                                    icon: Icons.child_care_rounded,
                                    onTap: () => _openDonationForm(
                                      context,
                                      'Orphan Welfare Donation',
                                      Icons.child_care_rounded,
                                    ),
                                  ),
                                  _CampaignCard(
                                    title: 'Health Services',
                                    causeTitle:
                                        'Healthcare for Underprivileged',
                                    color1: const Color(0xFFD32F2F),
                                    color2: const Color(0xFFE57373),
                                    icon: Icons.local_hospital_rounded,
                                    onTap: () => _openDonationForm(
                                      context,
                                      'Healthcare for Underprivileged',
                                      Icons.local_hospital_rounded,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Floating Nav Rail Segment
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Container(
                    height: 70,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7E57C2).withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        const _BottomNavItem(
                          icon: Icons.home_rounded,
                          label: 'Home',
                          active: true,
                        ),
                        GestureDetector(
                          onTap: () => _openHistory(context),
                          child: const _BottomNavItem(
                            icon: Icons.history_rounded,
                            label: 'History',
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const VolunteerScreen(),
                              ),
                            );
                          },
                          child: const _BottomNavItem(
                            icon: Icons.groups_rounded,
                            label: 'Volunteer',
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            );
                          },
                          child: const _BottomNavItem(
                            icon: Icons.person_rounded,
                            label: 'Profile',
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
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final String title;
  final String causeTitle;
  final Color color1;
  final Color color2;
  final IconData icon;
  final VoidCallback onTap;

  const _CampaignCard({
    required this.title,
    required this.causeTitle,
    required this.color1,
    required this.color2,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7E57C2).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: const Color(0xFF7E57C2).withOpacity(0.06),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Action Badge Circle containing the icon
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color1, color2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: color1.withOpacity(0.24),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                ),
                const SizedBox(height: 16),

                // Title Area (Secure Layout without Expanded)
                SizedBox(
                  height:
                      42, // Fix constraint to hold exactly 2 lines perfectly
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.3,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2A2A2A),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Action Arrow Alignment Indicator
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Donate Now',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7E57C2),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: Color(0xFF7E57C2),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DonationFormScreen extends StatefulWidget {
  final String causeTitle;
  final IconData icon;

  const DonationFormScreen({
    super.key,
    required this.causeTitle,
    required this.icon,
  });

  @override
  State<DonationFormScreen> createState() => _DonationFormScreenState();
}

class _DonationFormScreenState extends State<DonationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  final SupabaseClient _supabase = Supabase.instance.client;

  String _selectedPayment = 'MFS';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _autoFillUserData();
  }

  void _autoFillUserData() {
    final user = _supabase.auth.currentUser;

    if (user != null) {
      _nameController.text =
          user.userMetadata?['full_name']?.toString() ??
          user.userMetadata?['name']?.toString() ??
          user.email?.split('@').first ??
          '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(
    String label, {
    String? hint,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixText: prefixText,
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
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Future<void> _insertDonation(
    num amount, {
    required String paymentMethod,
  }) async {
    final user = _supabase.auth.currentUser;

    await _supabase.from('donations').insert({
      'user_id': user?.id,
      'donor_name': _nameController.text.trim(),
      'cause': widget.causeTitle,
      'amount': amount,
      'payment_method': paymentMethod,
      'note': _noteController.text.trim(),
      'status': 'completed',
      'used_for': 'Not used yet',
      'used_amount': 0,
    });
  }

  Future<void> _submitDonation() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final amount = num.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter valid amount')));
      return;
    }

    if (_isLoading) return;

    try {
      setState(() {
        _isLoading = true;
      });

      if (_selectedPayment == 'MFS') {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MfsPaymentScreen(amount: amount)),
        );

        if (!mounted) return;

        if (result != null && result['paid'] == true) {
          final provider = result['provider']?.toString() ?? 'Other';
          final paymentMethod = 'MFS ($provider)';

          await _insertDonation(amount, paymentMethod: paymentMethod);

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DonationSuccessScreen(
                causeTitle: widget.causeTitle,
                donorName: _nameController.text.trim(),
                amount: amount.toStringAsFixed(0),
                paymentMethod: paymentMethod,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Payment cancelled')));
        }
      } else if (_selectedPayment == 'Card') {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CardPaymentScreen(amount: amount)),
        );

        if (!mounted) return;

        if (result != null && result['paid'] == true) {
          final cardType = result['cardType']?.toString() ?? 'Card';
          final lastFour = result['lastFour']?.toString() ?? '';

          final paymentMethod = lastFour.isEmpty
              ? 'Card ($cardType)'
              : 'Card ($cardType •••• $lastFour)';

          await _insertDonation(amount, paymentMethod: paymentMethod);

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => DonationSuccessScreen(
                causeTitle: widget.causeTitle,
                donorName: _nameController.text.trim(),
                amount: amount.toStringAsFixed(0),
                paymentMethod: paymentMethod,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Payment cancelled')));
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _amountChip(String amount) {
    return InkWell(
      onTap: () {
        setState(() {
          _amountController.text = amount;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF3E8FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD1C4E9)),
        ),
        child: Text(
          '৳$amount',
          style: const TextStyle(
            color: Color(0xFF7E57C2),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        title: const Text('Donation Form'),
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
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7E57C2), Color(0xFFB39DDB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 62,
                          width: 62,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            widget.icon,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            widget.causeTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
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
                          TextFormField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: _inputDecoration(
                              'Donor Name',
                              hint: 'Enter your name',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            decoration: _inputDecoration(
                              'Donation Amount',
                              hint: 'Enter amount',
                              prefixText: '৳ ',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter donation amount';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _amountChip('100'),
                              _amountChip('500'),
                              _amountChip('1000'),
                              _amountChip('2000'),
                            ],
                          ),

                          const SizedBox(height: 16),

                          DropdownButtonFormField<String>(
                            value: _selectedPayment,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              'Payment Method',
                              hint: 'Select payment method',
                            ),
                            selectedItemBuilder: (context) {
                              return const [
                                Text(
                                  'MFS',
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                Text(
                                  'Card',
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ];
                            },
                            items: const [
                              DropdownMenuItem(
                                value: 'MFS',
                                child: Text(
                                  'MFS (Mobile Financial Service)',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'Card',
                                child: Text('Card'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedPayment = value;
                                });
                              }
                            },
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _noteController,
                            maxLines: 3,
                            decoration: _inputDecoration(
                              'Note',
                              hint: 'Write a short note (optional)',
                            ),
                          ),

                          const SizedBox(height: 22),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: FilledButton(
                              onPressed: _isLoading ? null : _submitDonation,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF7E57C2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                _isLoading
                                    ? 'Please wait...'
                                    : 'Confirm Donation',
                                style: const TextStyle(fontSize: 16),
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

class DonationSuccessScreen extends StatelessWidget {
  final String causeTitle;
  final String donorName;
  final String amount;
  final String paymentMethod;

  const DonationSuccessScreen({
    super.key,
    required this.causeTitle,
    required this.donorName,
    required this.amount,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        title: const Text('Donation Success'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 82,
                      width: 82,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE7F6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: Color(0xFF7E57C2),
                        size: 42,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Thank You!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2A2A2A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$donorName, your donation was submitted successfully.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _InfoTile(label: 'Cause', value: causeTitle),
                    const SizedBox(height: 10),
                    _InfoTile(label: 'Amount', value: '৳$amount'),
                    const SizedBox(height: 10),
                    _InfoTile(label: 'Payment', value: paymentMethod),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF7E57C2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Back to Home',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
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
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD1C4E9)),
      ),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF7E57C2),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF2A2A2A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color activeColor = const Color(0xFF7E57C2);
    final Color inactiveColor = Colors.grey;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 24, color: active ? activeColor : inactiveColor),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? activeColor : inactiveColor,
          ),
        ),
      ],
    );
  }
}
