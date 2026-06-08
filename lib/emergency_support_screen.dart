import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'history_screen.dart';
import 'volunteer_screen.dart';
import 'profile_screen.dart';

enum TransparencyFilter { today, last7Days, last30Days }

class EmergencySupportScreen extends StatefulWidget {
  const EmergencySupportScreen({super.key});

  @override
  State<EmergencySupportScreen> createState() => _EmergencySupportScreenState();
}

class _EmergencySupportScreenState extends State<EmergencySupportScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  TransparencyFilter selectedFilter = TransparencyFilter.today;

  String money(num amount) => '৳${amount.toStringAsFixed(0)}';

  Map<String, String> getDateRange() {
    final now = DateTime.now();

    late DateTime startDate;
    final DateTime endDate = now;

    if (selectedFilter == TransparencyFilter.today) {
      startDate = DateTime(now.year, now.month, now.day, 0, 0, 0);
    } else if (selectedFilter == TransparencyFilter.last7Days) {
      startDate = now.subtract(const Duration(days: 7));
    } else {
      startDate = now.subtract(const Duration(days: 30));
    }

    return {
      'start': startDate.toUtc().toIso8601String(),
      'end': endDate.toUtc().toIso8601String(),
    };
  }

  Future<Map<String, dynamic>> getTransparencyData() async {
    final range = getDateRange();

    final startIso = range['start']!;
    final endIso = range['end']!;

    final donations = await _supabase.from('donations').select('amount');

    final allAdminUsage = await _supabase
        .from('donation_usage')
        .select('amount');

    final allApprovedRequests = await _supabase
        .from('fund_requests')
        .select('approved_amount, status')
        .eq('status', 'approved');

    final filteredAdminUsage = await _supabase
        .from('donation_usage')
        .select('sector, used_for, amount, description, used_date, created_at')
        .gte('created_at', startIso)
        .lte('created_at', endIso)
        .order('created_at', ascending: false);

    final filteredApprovedRequests = await _supabase
        .from('fund_requests')
        .select(
          'problem, requested_amount, approved_amount, status, created_at',
        )
        .eq('status', 'approved')
        .gte('created_at', startIso)
        .lte('created_at', endIso)
        .order('created_at', ascending: false);

    num totalCollected = 0;
    num totalAdminUsed = 0;
    num totalEmergencyGiven = 0;

    for (final item in donations) {
      totalCollected += num.tryParse(item['amount'].toString()) ?? 0;
    }

    for (final item in allAdminUsage) {
      totalAdminUsed += num.tryParse(item['amount'].toString()) ?? 0;
    }

    for (final item in allApprovedRequests) {
      totalEmergencyGiven +=
          num.tryParse(item['approved_amount'].toString()) ?? 0;
    }

    final totalUsed = totalAdminUsed + totalEmergencyGiven;
    final remaining = totalCollected - totalUsed;

    return {
      'totalCollected': totalCollected,
      'totalAdminUsed': totalAdminUsed,
      'totalEmergencyGiven': totalEmergencyGiven,
      'totalUsed': totalUsed,
      'remaining': remaining,
      'approvedRequests': filteredApprovedRequests,
      'adminUsage': filteredAdminUsage,
    };
  }

  Future<String> getUserPhone() async {
    final user = _supabase.auth.currentUser;

    final metaPhone =
        user?.userMetadata?['phone']?.toString() ??
        user?.userMetadata?['phone_number']?.toString() ??
        '';

    if (metaPhone.isNotEmpty) return metaPhone;

    if (user == null) return '';

    try {
      final data = await _supabase
          .from('users')
          .select('phone')
          .eq('id', user.id)
          .maybeSingle();

      return data?['phone']?.toString() ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<void> showFundRequestDialog(BuildContext context) async {
    final user = _supabase.auth.currentUser;
    final phone = await getUserPhone();

    if (!context.mounted) return;

    final nameController = TextEditingController(
      text:
          user?.userMetadata?['full_name']?.toString() ??
          user?.userMetadata?['name']?.toString() ??
          user?.email?.split('@').first ??
          '',
    );

    final emailController = TextEditingController(text: user?.email ?? '');
    final phoneController = TextEditingController(text: phone);
    final amountController = TextEditingController();
    final reasonController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Fund Request',
            style: TextStyle(
              color: Color(0xFF7E57C2),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                field(nameController, 'Name'),
                const SizedBox(height: 12),
                field(emailController, 'Email'),
                const SizedBox(height: 12),
                field(
                  phoneController,
                  'Phone Number',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                field(
                  amountController,
                  'Amount Required',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                field(reasonController, 'Reason / Purpose'),
                const SizedBox(height: 12),
                field(descriptionController, 'Description', maxLines: 4),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final amount = num.tryParse(amountController.text.trim());

                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter valid amount')),
                  );
                  return;
                }

                await _supabase.from('fund_requests').insert({
                  'user_id': user?.id,
                  'problem': descriptionController.text.trim().isEmpty
                      ? reasonController.text.trim()
                      : descriptionController.text.trim(),
                  'requested_amount': amount,
                  'approved_amount': 0,
                  'status': 'pending',
                });

                if (!context.mounted) return;

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Request Submitted')),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7E57C2),
              ),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  static Widget field(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF8F3FF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD1C4E9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF7E57C2), width: 1.5),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void openHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
  }

  void openVolunteer(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VolunteerScreen()),
    );
  }

  void openProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void openHome(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  String formatDate(dynamic date) {
    if (date == null) return 'N/A';

    try {
      final parsed = DateTime.parse(date.toString());
      return '${parsed.day.toString().padLeft(2, '0')}-'
          '${parsed.month.toString().padLeft(2, '0')}-'
          '${parsed.year}';
    } catch (_) {
      return 'N/A';
    }
  }

  String selectedFilterText() {
    if (selectedFilter == TransparencyFilter.today) return 'Today';
    if (selectedFilter == TransparencyFilter.last7Days) return 'Last 7 Days';
    return 'Last 30 Days';
  }

  Widget filterButtons() {
    return Row(
      children: [
        filterButton('Today', TransparencyFilter.today),
        const SizedBox(width: 8),
        filterButton('7 Days', TransparencyFilter.last7Days),
        const SizedBox(width: 8),
        filterButton('30 Days', TransparencyFilter.last30Days),
      ],
    );
  }

  Widget filterButton(String title, TransparencyFilter filter) {
    final bool active = selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = filter;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF7E57C2) : const Color(0xFFF8F3FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD1C4E9)),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.white : const Color(0xFF7E57C2),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget separatedAmountCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required Color iconColor,
    required Color amountColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E2E42),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: amountColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget previewHistoryCard({
    required BuildContext context,
    required String title,
    required String emptyText,
    required List<dynamic> items,
    required String type,
  }) {
    final previewItems = items.take(4).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E2E42),
            ),
          ),
          const SizedBox(height: 14),
          if (previewItems.isEmpty)
            Text(emptyText, style: const TextStyle(color: Colors.black54))
          else
            ...previewItems.map((item) {
              if (type == 'support') {
                return _TransparencyListItem(
                  icon: Icons.volunteer_activism,
                  title: item['problem'] ?? 'Emergency Support',
                  subtitle: 'Approved on ${formatDate(item['created_at'])}',
                  amount: money(item['approved_amount'] ?? 0),
                  amountColor: const Color(0xFF7E57C2),
                );
              }

              return _TransparencyListItem(
                icon: Icons.receipt_long,
                title: item['used_for'] ?? 'Usage',
                subtitle:
                    '${item['sector'] ?? 'N/A'} • ${formatDate(item['created_at'])}',
                amount: money(item['amount'] ?? 0),
                amountColor: Colors.redAccent,
              );
            }),
          if (items.length > 4) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FullTransparencyHistoryScreen(
                        title: type == 'support'
                            ? 'Emergency Fund History'
                            : 'Admin Usage History',
                        items: items,
                        type: type,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.visibility),
                label: const Text('View More'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'Support Center',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: FutureBuilder<Map<String, dynamic>>(
              future: getTransparencyData(),
              builder: (context, snapshot) {
                final data = snapshot.data ?? {};

                final totalCollected = data['totalCollected'] ?? 0;
                final totalAdminUsed = data['totalAdminUsed'] ?? 0;
                final totalEmergencyGiven = data['totalEmergencyGiven'] ?? 0;
                final totalUsed = data['totalUsed'] ?? 0;
                final remaining = data['remaining'] ?? 0;

                final approvedRequests =
                    data['approvedRequests'] as List<dynamic>? ?? [];

                final adminUsage = data['adminUsage'] as List<dynamic>? ?? [];

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: cardDecoration(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Donation Transparency',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2E2E42),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  filterButtons(),
                                  const SizedBox(height: 16),

                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF7E57C2),
                                          Color(0xFFB085E8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'All-Time Remaining Balance',
                                          style: TextStyle(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          snapshot.connectionState ==
                                                  ConnectionState.waiting
                                              ? 'Loading...'
                                              : money(remaining),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 34,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Buttons only filter the history list below.',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: miniCard(
                                          'TOTAL DONATION',
                                          money(totalCollected),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: miniCard(
                                          'TOTAL USED',
                                          money(totalUsed),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  separatedAmountCard(
                                    icon: Icons.volunteer_activism,
                                    title: 'Emergency Fund Given',
                                    subtitle:
                                        'Money approved for user emergency requests',
                                    amount: money(totalEmergencyGiven),
                                    iconColor: const Color(0xFF7E57C2),
                                    amountColor: const Color(0xFF7E57C2),
                                    bgColor: const Color(0xFFF8F3FF),
                                    borderColor: const Color(0xFFD1C4E9),
                                  ),

                                  const SizedBox(height: 12),

                                  separatedAmountCard(
                                    icon: Icons.receipt_long,
                                    title: 'Admin Usage',
                                    subtitle:
                                        'Money used by admin for campaign sectors',
                                    amount: money(totalAdminUsed),
                                    iconColor: Colors.redAccent,
                                    amountColor: Colors.redAccent,
                                    bgColor: const Color(0xFFFFF5F5),
                                    borderColor: const Color(0xFFFFCDD2),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            previewHistoryCard(
                              context: context,
                              title:
                                  'Emergency Fund History - ${selectedFilterText()}',
                              emptyText:
                                  'No emergency fund history found for ${selectedFilterText()}.',
                              items: approvedRequests,
                              type: 'support',
                            ),

                            const SizedBox(height: 18),

                            previewHistoryCard(
                              context: context,
                              title:
                                  'Admin Usage History - ${selectedFilterText()}',
                              emptyText:
                                  'No admin usage history found for ${selectedFilterText()}.',
                              items: adminUsage,
                              type: 'admin',
                            ),

                            const SizedBox(height: 18),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: cardDecoration(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Emergency Fund Request',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2E2E42),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Facing a financial emergency? Submit a request with valid details. Admin will review and approve the amount based on available funds.',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      height: 1.5,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 56,
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          showFundRequestDialog(context),
                                      icon: const Icon(Icons.request_page),
                                      label: const Text('Request Funds'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF7E57C2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                      child: Container(
                        height: 68,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: cardDecoration().copyWith(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            GestureDetector(
                              onTap: () => openHome(context),
                              child: const BottomNavItem(
                                icon: Icons.home_rounded,
                                label: 'Home',
                              ),
                            ),
                            GestureDetector(
                              onTap: () => openHistory(context),
                              child: const BottomNavItem(
                                icon: Icons.history,
                                label: 'History',
                              ),
                            ),
                            GestureDetector(
                              onTap: () => openVolunteer(context),
                              child: const BottomNavItem(
                                icon: Icons.groups_outlined,
                                label: 'Volunteer',
                              ),
                            ),
                            GestureDetector(
                              onTap: () => openProfile(context),
                              child: const BottomNavItem(
                                icon: Icons.person_outline,
                                label: 'Profile',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  static BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 18,
          offset: const Offset(0, 7),
        ),
      ],
    );
  }

  static Widget miniCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F3FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD1C4E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black45,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              color: Color(0xFF7E57C2),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class FullTransparencyHistoryScreen extends StatelessWidget {
  final String title;
  final List<dynamic> items;
  final String type;

  const FullTransparencyHistoryScreen({
    super.key,
    required this.title,
    required this.items,
    required this.type,
  });

  String money(num amount) => '৳${amount.toStringAsFixed(0)}';

  String formatDate(dynamic date) {
    if (date == null) return 'N/A';

    try {
      final parsed = DateTime.parse(date.toString());
      return '${parsed.day.toString().padLeft(2, '0')}-'
          '${parsed.month.toString().padLeft(2, '0')}-'
          '${parsed.year}';
    } catch (_) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7E57C2),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'No history found.',
                      style: TextStyle(
                        color: Color(0xFF7E7E95),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      if (type == 'support') {
                        return _TransparencyListItem(
                          icon: Icons.volunteer_activism,
                          title: item['problem'] ?? 'Emergency Support',
                          subtitle:
                              'Approved on ${formatDate(item['created_at'])}',
                          amount: money(item['approved_amount'] ?? 0),
                          amountColor: const Color(0xFF7E57C2),
                        );
                      }

                      return _TransparencyListItem(
                        icon: Icons.receipt_long,
                        title: item['used_for'] ?? 'Usage',
                        subtitle:
                            '${item['sector'] ?? 'N/A'} • ${formatDate(item['created_at'])}',
                        amount: money(item['amount'] ?? 0),
                        amountColor: Colors.redAccent,
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _TransparencyListItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;

  const _TransparencyListItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F3FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD1C4E9)),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF7E57C2)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF2E2E42),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            amount,
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const BottomNavItem({
    super.key,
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
