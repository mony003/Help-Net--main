import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class VolunteerScreen extends StatefulWidget {
  const VolunteerScreen({super.key});

  @override
  State<VolunteerScreen> createState() => _VolunteerScreenState();
}

class _VolunteerScreenState extends State<VolunteerScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  String? _selectedTimePreference;
  String? _selectedSector;

  bool _isSubmitting = false;

  final SupabaseClient _supabase = Supabase.instance.client;

  final List<String> _timeOptions = const [
    'Morning',
    'Afternoon',
    'Evening',
    'Weekend Only',
    'Anytime',
  ];

  final List<String> _sectorOptions = const [
    'Flood Relief',
    'Food Distribution',
    'Medical Support',
    'Education Support',
    'Child Welfare',
    'Environmental Work',
  ];

  @override
  void initState() {
    super.initState();
    _autoFillUserData();
  }

  void _autoFillUserData() {
    final user = _supabase.auth.currentUser;

    if (user != null) {
      _nameController.text = user.userMetadata?['full_name']?.toString() ?? '';
      _areaController.text = user.userMetadata?['area']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _experienceController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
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

  Future<void> _submitRequest() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = _supabase.auth.currentUser;

      await _supabase.from('volunteers').insert({
        'user_id': user?.id,
        'name': _nameController.text.trim(),
        'district': _areaController.text.trim(),
        'sector': _selectedSector,
        'time_preference': _selectedTimePreference,
        'experience': _experienceController.text.trim(),
        'reason': _reasonController.text.trim(),
        'status': 'pending',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Volunteer request sent to admin'),
          backgroundColor: Color(0xFF6C4DFF),
        ),
      );

      _formKey.currentState!.reset();
      _experienceController.clear();
      _reasonController.clear();

      setState(() {
        _selectedTimePreference = null;
        _selectedSector = null;
        _isSubmitting = false;
      });

      _autoFillUserData();
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void _openHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _openHistory(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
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
        title: const Text(
          'Volunteer Request',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7E57C2), Color(0xFFB39DDB)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Become a Volunteer',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Send a request to work as a volunteer based on your area, sector, and available time.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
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
                                    'Full Name',
                                    hint: 'Enter your full name',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your full name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _areaController,
                                  textInputAction: TextInputAction.next,
                                  decoration: _inputDecoration(
                                    'Area / District',
                                    hint: 'Enter your area',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter your area';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _selectedSector,
                                  decoration: _inputDecoration(
                                    'Volunteering Sector',
                                    hint: 'Select a sector',
                                  ),
                                  items: _sectorOptions.map((sector) {
                                    return DropdownMenuItem<String>(
                                      value: sector,
                                      child: Text(sector),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedSector = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please select a volunteering sector';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _selectedTimePreference,
                                  decoration: _inputDecoration(
                                    'Time Preference',
                                    hint: 'Select your preferred time',
                                  ),
                                  items: _timeOptions.map((time) {
                                    return DropdownMenuItem<String>(
                                      value: time,
                                      child: Text(time),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedTimePreference = value;
                                    });
                                  },
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please select your time preference';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _experienceController,
                                  maxLines: 3,
                                  textInputAction: TextInputAction.next,
                                  decoration: _inputDecoration(
                                    'Experience / Skills',
                                    hint: 'Write your skills or experience',
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _reasonController,
                                  maxLines: 4,
                                  decoration: _inputDecoration(
                                    'Why do you want to volunteer?',
                                    hint: 'Write a short reason',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please write a short reason';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: FilledButton.icon(
                                    onPressed: _isSubmitting
                                        ? null
                                        : _submitRequest,
                                    icon: _isSubmitting
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.volunteer_activism),
                                    label: Text(
                                      _isSubmitting
                                          ? 'Submitting...'
                                          : 'Submit Request',
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF7E57C2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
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
                        GestureDetector(
                          onTap: () => _openHistory(context),
                          child: const _BottomNavItem(
                            icon: Icons.history,
                            label: 'History',
                          ),
                        ),
                        const _BottomNavItem(
                          icon: Icons.groups_outlined,
                          label: 'Volunteer',
                          active: true,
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
