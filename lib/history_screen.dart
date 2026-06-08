import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';
import 'volunteer_screen.dart';
import 'profile_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final SupabaseClient supabase = Supabase.instance.client;

  bool isLoading = true;
  List donationHistory = [];

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    setState(() => isLoading = true);

    final data = await supabase
        .from('donations')
        .select()
        .order('created_at', ascending: false);

    setState(() {
      donationHistory = data;
      isLoading = false;
    });
  }

  void _openHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _openVolunteer(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const VolunteerScreen()),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  String formatDate(dynamic date) {
    if (date == null) return 'N/A';

    try {
      final parsedDate = DateTime.parse(date.toString());
      return '${parsedDate.day.toString().padLeft(2, '0')}-'
          '${parsedDate.month.toString().padLeft(2, '0')}-'
          '${parsedDate.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  String formatPaymentMethod(dynamic method) {
    if (method == null) return 'N/A';

    final value = method.toString().trim();

    if (value.isEmpty) return 'N/A';

    if (value == 'bKash' ||
        value == 'Nagad' ||
        value == 'Rocket' ||
        value == 'Other') {
      return 'MFS ($value)';
    }

    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF4B3FAF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Donation History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        //       actions: [
        //         IconButton(icon: const Icon(Icons.refresh), onPressed: fetchHistory),
        //       ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Expanded(
                  child: isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF6C4DFF),
                          ),
                        )
                      : donationHistory.isEmpty
                      ? const Center(
                          child: Text(
                            'No donation history found',
                            style: TextStyle(
                              color: Color(0xFF7E7E95),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: const Color(0xFF6C4DFF),
                          onRefresh: fetchHistory,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(18),
                            itemCount: donationHistory.length,
                            itemBuilder: (context, index) {
                              final item = donationHistory[index];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: _DonationHistoryCard(
                                  donorName: item['donor_name'] ?? 'Unknown',
                                  donatedFor:
                                      item['cause'] ?? item['sector'] ?? 'N/A',
                                  donatedAmount: '৳${item['amount'] ?? 0}',
                                  paymentMethod: formatPaymentMethod(
                                    item['payment_method'],
                                  ),
                                  date: formatDate(item['created_at']),
                                ),
                              );
                            },
                          ),
                        ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                  child: Container(
                    height: 68,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        GestureDetector(
                          onTap: () => _openHome(context),
                          child: const _BottomNavItem(
                            icon: Icons.home_rounded,
                            label: 'Home',
                          ),
                        ),
                        const _BottomNavItem(
                          icon: Icons.history,
                          label: 'History',
                          active: true,
                        ),
                        GestureDetector(
                          onTap: () => _openVolunteer(context),
                          child: const _BottomNavItem(
                            icon: Icons.groups_outlined,
                            label: 'Volunteer',
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _openProfile(context),
                          child: const _BottomNavItem(
                            icon: Icons.person_outline,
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

class _DonationHistoryCard extends StatelessWidget {
  final String donorName;
  final String donatedFor;
  final String donatedAmount;
  final String paymentMethod;
  final String date;

  const _DonationHistoryCard({
    required this.donorName,
    required this.donatedFor,
    required this.donatedAmount,
    required this.paymentMethod,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final firstLetter = donorName.trim().isNotEmpty
        ? donorName.trim()[0].toUpperCase()
        : '?';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5DDF7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFF1EBFF),
                child: Text(
                  firstLetter,
                  style: const TextStyle(
                    color: Color(0xFF6C4DFF),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  donorName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E2E42),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _row(Icons.favorite_outline, 'Donated For', donatedFor),
          _row(Icons.attach_money, 'Amount', donatedAmount),
          _row(Icons.account_balance_wallet_outlined, 'Payment', paymentMethod),
          _row(Icons.calendar_month, 'Date', date),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 19, color: const Color(0xFF6C4DFF)),
          const SizedBox(width: 10),
          SizedBox(
            width: 105,
            child: Text(
              '$title:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E2E42),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF7E7E95),
                fontWeight: FontWeight.w500,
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
