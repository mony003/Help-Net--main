import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;

  late TabController _tabController;

  bool isLoading = true;
  bool isAdmin = false;

  List volunteers = [];
  List fundRequests = [];
  List donations = [];
  List donationUsage = [];

  final Color bg = const Color(0xFFF7F4FC);
  final Color cardBg = Colors.white;
  final Color primary = const Color(0xFF6C4DFF);
  final Color pink = const Color(0xFFFF6B8A);
  final Color textSub = const Color(0xFF7E7E95);
  final Color border = const Color(0xFFE5DDF7);

  final List<String> sectors = const [
    'Post Flood Relief',
    'Fight Deforestation',
    'Rescuing Wildlife',
    'Helpless Children Education',
    'Orphan Welfare Donation',
    'Healthcare for Underprivileged',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    checkAdminAndLoad();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> logout(BuildContext context) async {
    await supabase.auth.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> checkAdminAndLoad() async {
    setState(() => isLoading = true);

    final currentUser = supabase.auth.currentUser;

    if (currentUser == null) {
      setState(() {
        isAdmin = false;
        isLoading = false;
      });
      return;
    }

    final userData = await supabase
        .from('users')
        .select('role')
        .eq('id', currentUser.id)
        .maybeSingle();

    isAdmin = userData != null && userData['role'] == 'admin';

    if (isAdmin) {
      await fetchAdminData();
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  Future<void> fetchAdminData() async {
    final volunteerData = await supabase
        .from('volunteers')
        .select()
        .order('created_at', ascending: false);

    final fundData = await supabase
        .from('fund_requests')
        .select()
        .order('created_at', ascending: false);

    final donationData = await supabase
        .from('donations')
        .select()
        .order('created_at', ascending: false);

    final usageData = await supabase
        .from('donation_usage')
        .select()
        .order('created_at', ascending: false);

    if (!mounted) return;

    setState(() {
      volunteers = volunteerData;
      fundRequests = fundData;
      donations = donationData;
      donationUsage = usageData;
    });
  }

  Future<void> refreshAdminData() async {
    setState(() => isLoading = true);

    await fetchAdminData();

    if (!mounted) return;

    setState(() => isLoading = false);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Admin data refreshed')));
  }

  Future<void> updateVolunteerStatus(int id, String status) async {
    await supabase.from('volunteers').update({'status': status}).eq('id', id);

    await fetchAdminData();

    if (!mounted) return;

    ScaffoldMessenger.of(
      this.context,
    ).showSnackBar(SnackBar(content: Text('Volunteer $status successfully')));
  }

  Future<void> updateFundStatus(int id, String status, num amount) async {
    await supabase
        .from('fund_requests')
        .update({
          'status': status,
          'approved_amount': status == 'approved' ? amount : 0,
        })
        .eq('id', id);

    await fetchAdminData();
  }

  double totalDonatedBySector(String sector) {
    return donations
        .where((d) {
          final status = (d['status'] ?? '').toString().toLowerCase();
          final donationSector = (d['sector'] ?? d['cause'] ?? '').toString();

          return donationSector == sector &&
              (status == 'completed' || status == 'approved' || status == '');
        })
        .fold(0.0, (sum, d) => sum + ((d['amount'] ?? 0) as num).toDouble());
  }

  double totalUsedBySector(String sector) {
    return donationUsage
        .where((u) => u['sector'] == sector)
        .fold(0.0, (sum, u) => sum + ((u['amount'] ?? 0) as num).toDouble());
  }

  double totalAllDonations() {
    return donations
        .where((item) {
          final status = (item['status'] ?? '').toString().toLowerCase();
          return status == 'completed' || status == 'approved' || status == '';
        })
        .fold(
          0.0,
          (sum, item) => sum + ((item['amount'] ?? 0) as num).toDouble(),
        );
  }

  double totalAllAdminUsage() {
    return donationUsage.fold(
      0.0,
      (sum, item) => sum + ((item['amount'] ?? 0) as num).toDouble(),
    );
  }

  double totalApprovedFundRequests() {
    return fundRequests
        .where((item) => item['status'] == 'approved')
        .fold(
          0.0,
          (sum, item) =>
              sum + ((item['approved_amount'] ?? 0) as num).toDouble(),
        );
  }

  double totalRemainingMoney() {
    return totalAllDonations() -
        totalAllAdminUsage() -
        totalApprovedFundRequests();
  }

  Widget statusBadge(String status) {
    Color color;

    if (status == 'approved') {
      color = primary;
    } else if (status == 'rejected') {
      color = Colors.redAccent;
    } else {
      color = const Color(0xFF7B61FF);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget darkCard({required Widget child}) {
    return Card(
      color: cardBg,
      elevation: 1.5,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  Widget summaryBox({
    required IconData icon,
    required String title,
    required String amount,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF2E2E42),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showApproveFundDialog(dynamic item) async {
    if ((item['status'] ?? 'pending') != 'pending') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This fund request is already processed')),
      );
      return;
    }

    final requestedAmount = ((item['requested_amount'] ?? 0) as num).toDouble();
    final availableFunds = totalRemainingMoney();

    await showDialog(
      context: context,
      builder: (_) {
        return _ApproveFundDialog(
          item: item,
          requestedAmount: requestedAmount,
          availableFunds: availableFunds,
          onApprove: (approvedAmount) async {
            await updateFundStatus(item['id'], 'approved', approvedAmount);

            if (!mounted) return;

            Navigator.pop(context);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Fund request approved for ৳$approvedAmount'),
              ),
            );
          },
        );
      },
    );
  }

  Widget volunteerCard(dynamic item) {
    final status = item['status'] ?? 'pending';
    final isPending = status == 'pending';

    return darkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Volunteer Application',
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sector: ${item['sector'] ?? 'N/A'}',
            style: const TextStyle(
              color: Color(0xFF2E2E42),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'District: ${item['district'] ?? 'N/A'}',
            style: TextStyle(color: textSub),
          ),
          const SizedBox(height: 12),
          statusBadge(status),
          if (isPending) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        updateVolunteerStatus(item['id'], 'approved'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        updateVolunteerStatus(item['id'], 'rejected'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: pink,
                      side: const BorderSide(color: Color(0xFFFFB7C5)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget fundCard(dynamic item) {
    final status = item['status'] ?? 'pending';
    final isPending = status == 'pending';

    return darkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fund Request',
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item['problem'] ?? 'No problem added',
            style: const TextStyle(
              color: Color(0xFF2E2E42),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Requested: ৳${item['requested_amount'] ?? 0}',
            style: TextStyle(color: textSub),
          ),
          Text(
            'Approved: ৳${item['approved_amount'] ?? 0}',
            style: TextStyle(color: textSub),
          ),
          const SizedBox(height: 12),
          statusBadge(status),
          if (isPending) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => showApproveFundDialog(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Approve Amount'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await updateFundStatus(item['id'], 'rejected', 0);

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fund request rejected')),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: pink,
                      side: const BorderSide(color: Color(0xFFFFB7C5)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget donationCard(dynamic item) {
    return darkCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['donor_name'] ?? 'Unknown',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sector: ${item['sector'] ?? item['cause'] ?? 'N/A'}',
                  style: TextStyle(color: textSub),
                ),
                Text(
                  'Payment: ${item['payment_method'] ?? 'N/A'}',
                  style: TextStyle(color: textSub),
                ),
                Text(
                  'Status: ${item['status'] ?? 'completed'}',
                  style: TextStyle(color: textSub),
                ),
              ],
            ),
          ),
          Text(
            '৳${item['amount']}',
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget transparencyCard(String sector) {
    final donated = totalDonatedBySector(sector);
    final used = totalUsedBySector(sector);
    final remaining = donated - used;

    return darkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sector,
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Total Donated: ৳${donated.toStringAsFixed(0)}',
            style: TextStyle(color: textSub),
          ),
          Text(
            'Total Used: ৳${used.toStringAsFixed(0)}',
            style: TextStyle(color: textSub),
          ),
          const SizedBox(height: 6),
          Text(
            'Remaining: ৳${remaining.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Color(0xFF2E2E42),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget usageCard(dynamic item) {
    return darkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['used_for'] ?? 'Usage Purpose',
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sector: ${item['sector'] ?? 'N/A'}',
            style: TextStyle(color: textSub),
          ),
          Text(
            'Used Date: ${item['used_date'] ?? 'N/A'}',
            style: TextStyle(color: textSub),
          ),
          if ((item['description'] ?? '').toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Description: ${item['description']}',
                style: TextStyle(color: textSub),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Amount Used',
                style: TextStyle(
                  color: Color(0xFF2E2E42),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '৳${item['amount'] ?? 0}',
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget approvedFundUsageCard(dynamic item) {
    return darkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['problem'] ?? 'Approved Fund Request',
            style: TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 10),
          Text('Sector: Emergency Fund', style: TextStyle(color: textSub)),
          Text(
            'Requested: ৳${item['requested_amount'] ?? 0}',
            style: TextStyle(color: textSub),
          ),
          Text(
            'Approved Date: ${item['created_at'] ?? 'N/A'}',
            style: TextStyle(color: textSub),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Amount Given',
                style: TextStyle(
                  color: Color(0xFF2E2E42),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '৳${item['approved_amount'] ?? 0}',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget previewSection({
    required String title,
    required List items,
    required String emptyMessage,
    required Widget Function(dynamic item) itemBuilder,
  }) {
    final previewItems = items.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF2E2E42),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          emptyText(emptyMessage)
        else ...[
          ...previewItems.map(itemBuilder),
          if (items.length > 4)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.visibility),
                label: const Text('View More'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminFullHistoryScreen(
                        title: title,
                        items: items,
                        type: title.contains('Emergency') ? 'fund' : 'usage',
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ],
    );
  }

  Future<void> showAddUsageDialog() async {
    await showDialog(
      context: context,
      builder: (_) {
        return _AddUsageDialog(
          sectors: sectors,
          remainingMoney: totalRemainingMoney(),
          onSave:
              (selectedSector, usedFor, amount, description, usedDate) async {
                await supabase.from('donation_usage').insert({
                  'sector': selectedSector,
                  'used_for': usedFor,
                  'amount': amount,
                  'description': description,
                  'used_date': usedDate,
                  'used_by': supabase.auth.currentUser?.id,
                });

                if (!mounted) return;

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Admin usage added successfully'),
                  ),
                );

                await fetchAdminData();
              },
        );
      },
    );
  }

  Widget transparencyTab() {
    final approvedFundRequests = fundRequests
        .where((item) => item['status'] == 'approved')
        .toList();

    final remainingMoney = totalRemainingMoney();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        darkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Donation Overview',
                style: TextStyle(
                  color: Color(0xFF2E2E42),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              summaryBox(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Remaining Donation Balance',
                amount: '৳${remainingMoney.toStringAsFixed(0)}',
                color: primary,
                bgColor: const Color(0xFFF1EBFF),
              ),
              summaryBox(
                icon: Icons.volunteer_activism,
                title: 'Emergency Fund Given',
                amount: '৳${totalApprovedFundRequests().toStringAsFixed(0)}',
                color: primary,
                bgColor: const Color(0xFFF8F5FF),
              ),
              summaryBox(
                icon: Icons.receipt_long,
                title: 'Admin Usage',
                amount: '৳${totalAllAdminUsage().toStringAsFixed(0)}',
                color: Colors.redAccent,
                bgColor: const Color(0xFFFFF5F5),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: showAddUsageDialog,
          icon: const Icon(Icons.add),
          label: const Text('Add Admin Usage'),
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Sector Transparency',
          style: TextStyle(
            color: Color(0xFF2E2E42),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...sectors.map(transparencyCard),
        const SizedBox(height: 22),
        previewSection(
          title: 'Emergency Fund History',
          items: approvedFundRequests,
          emptyMessage: 'No approved fund requests yet.',
          itemBuilder: approvedFundUsageCard,
        ),
        const SizedBox(height: 22),
        previewSection(
          title: 'Admin Usage History',
          items: donationUsage,
          emptyMessage: 'No admin usage records yet.',
          itemBuilder: usageCard,
        ),
      ],
    );
  }

  Widget emptyText(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          text,
          style: TextStyle(
            color: textSub,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingVolunteers = volunteers
        .where((item) => item['status'] == 'pending')
        .length;

    final pendingFundRequests = fundRequests
        .where((item) => item['status'] == 'pending')
        .length;

    if (isLoading) {
      return Scaffold(
        backgroundColor: bg,
        body: Center(child: CircularProgressIndicator(color: primary)),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Admin Panel',
            style: TextStyle(color: Color(0xFF4B3FAF)),
          ),
        ),
        body: const Center(
          child: Text(
            'Access denied. Please login with an admin account.',
            style: TextStyle(color: Color(0xFF2E2E42)),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'HelpNet Administration',
          style: TextStyle(
            color: Color(0xFF4B3FAF),
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: primary,
          labelColor: primary,
          unselectedLabelColor: textSub,
          tabs: [
            Tab(text: 'Applications ($pendingVolunteers)'),
            Tab(text: 'Fund Requests ($pendingFundRequests)'),
            const Tab(text: 'Donations'),
            const Tab(text: 'Transparency'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: Icon(Icons.refresh_rounded, color: primary),
            onPressed: refreshAdminData,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          volunteers.isEmpty
              ? emptyText('No volunteer applications yet.')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: volunteers.map(volunteerCard).toList(),
                ),
          fundRequests.isEmpty
              ? emptyText('No fund requests yet.')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: fundRequests.map(fundCard).toList(),
                ),
          donations.isEmpty
              ? emptyText('No donations yet.')
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: donations.map(donationCard).toList(),
                ),
          transparencyTab(),
        ],
      ),
    );
  }
}

class AdminFullHistoryScreen extends StatelessWidget {
  final String title;
  final List items;
  final String type;

  const AdminFullHistoryScreen({
    super.key,
    required this.title,
    required this.items,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF6C4DFF);
    final Color border = const Color(0xFFE5DDF7);
    final Color textSub = const Color(0xFF7E7E95);

    Widget card(dynamic item) {
      if (type == 'fund') {
        return Card(
          color: Colors.white,
          elevation: 1.5,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['problem'] ?? 'Approved Fund Request',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sector: Emergency Fund',
                  style: TextStyle(color: textSub),
                ),
                Text(
                  'Requested: ৳${item['requested_amount'] ?? 0}',
                  style: TextStyle(color: textSub),
                ),
                Text(
                  'Approved Date: ${item['created_at'] ?? 'N/A'}',
                  style: TextStyle(color: textSub),
                ),
                const SizedBox(height: 10),
                Text(
                  'Amount Given: ৳${item['approved_amount'] ?? 0}',
                  style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      }

      return Card(
        color: Colors.white,
        elevation: 1.5,
        margin: const EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['used_for'] ?? 'Usage Purpose',
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Sector: ${item['sector'] ?? 'N/A'}',
                style: TextStyle(color: textSub),
              ),
              Text(
                'Used Date: ${item['used_date'] ?? 'N/A'}',
                style: TextStyle(color: textSub),
              ),
              if ((item['description'] ?? '').toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Description: ${item['description']}',
                    style: TextStyle(color: textSub),
                  ),
                ),
              const SizedBox(height: 10),
              const Text(
                'Amount Used',
                style: TextStyle(
                  color: Color(0xFF2E2E42),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '৳${item['amount'] ?? 0}',
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F4FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF4B3FAF),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: items.isEmpty
          ? const Center(child: Text('No history found.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: items.map(card).toList(),
            ),
    );
  }
}

// ==========================================
// Stateful Dialogs to fix Lifecycle Crash
// ==========================================

class _AddUsageDialog extends StatefulWidget {
  final List<String> sectors;
  final double remainingMoney;
  final Future<void> Function(
    String selectedSector,
    String usedFor,
    num amount,
    String description,
    String usedDate,
  )
  onSave;

  const _AddUsageDialog({
    super.key,
    required this.sectors,
    required this.remainingMoney,
    required this.onSave,
  });

  @override
  State<_AddUsageDialog> createState() => _AddUsageDialogState();
}

class _AddUsageDialogState extends State<_AddUsageDialog> {
  late final TextEditingController amountController;
  late final TextEditingController usedForController;
  late final TextEditingController descriptionController;

  late String selectedSector;
  late DateTime selectedDate;

  final Color primary = const Color(0xFF6C4DFF);
  final Color border = const Color(0xFFE5DDF7);

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
    usedForController = TextEditingController();
    descriptionController = TextEditingController();
    selectedSector = widget.sectors.first;
    selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    amountController.dispose();
    usedForController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usedDate =
        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Admin Usage',
              style: TextStyle(
                color: Color(0xFF2E2E42),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),
            DropdownButtonFormField<String>(
              value: selectedSector,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Sector',
                filled: true,
                fillColor: const Color(0xFFF8F5FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: widget.sectors.map((sector) {
                return DropdownMenuItem(
                  value: sector,
                  child: Text(sector, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedSector = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: usedForController,
              decoration: InputDecoration(
                labelText: 'Usage Title / Purpose',
                filled: true,
                fillColor: const Color(0xFFF8F5FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '৳ ',
                filled: true,
                fillColor: const Color(0xFFF8F5FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Detailed Description (Optional)',
                filled: true,
                fillColor: const Color(0xFFF8F5FF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );

                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F5FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month, color: primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Used Date: $usedDate',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2E2E42),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final amount = num.tryParse(amountController.text.trim());

                      if (usedForController.text.trim().isEmpty ||
                          amount == null ||
                          amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please enter usage title and valid amount',
                            ),
                          ),
                        );
                        return;
                      }

                      if (amount > widget.remainingMoney) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Not enough remaining donation balance',
                            ),
                          ),
                        );
                        return;
                      }

                      await widget.onSave(
                        selectedSector,
                        usedForController.text.trim(),
                        amount,
                        descriptionController.text.trim(),
                        usedDate,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ApproveFundDialog extends StatefulWidget {
  final dynamic item;
  final double requestedAmount;
  final double availableFunds;
  final Future<void> Function(num approvedAmount) onApprove;

  const _ApproveFundDialog({
    super.key,
    required this.item,
    required this.requestedAmount,
    required this.availableFunds,
    required this.onApprove,
  });

  @override
  State<_ApproveFundDialog> createState() => _ApproveFundDialogState();
}

class _ApproveFundDialogState extends State<_ApproveFundDialog> {
  late final TextEditingController amountController;
  final Color primary = const Color(0xFF6C4DFF);

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Approve Fund Request',
        style: TextStyle(color: Color(0xFF6C4DFF), fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Requested Amount: ৳${widget.requestedAmount.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'Available Funds: ৳${widget.availableFunds.toStringAsFixed(0)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Approved Amount',
              prefixText: '৳ ',
              hintText: 'Example: 2000',
              filled: true,
              fillColor: const Color(0xFFF8F5FF),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final approvedAmount = num.tryParse(amountController.text.trim());

            if (approvedAmount == null || approvedAmount <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter a valid approved amount'),
                ),
              );
              return;
            }

            if (approvedAmount > widget.requestedAmount) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Approved amount cannot be greater than requested amount',
                  ),
                ),
              );
              return;
            }

            if (approvedAmount > widget.availableFunds) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Not enough remaining funds to approve this amount',
                  ),
                ),
              );
              return;
            }

            await widget.onApprove(approvedAmount);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Approve'),
        ),
      ],
    );
  }
}
