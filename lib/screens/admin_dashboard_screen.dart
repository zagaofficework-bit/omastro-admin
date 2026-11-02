import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/astrologer_model.dart';
import '../services/astrologer_service.dart';
import '../widgets/summary_card.dart';
import '../widgets/astrologer_card.dart';
import '../widgets/add_astrologer_dialog.dart';
import '../widgets/share_credentials_dialog.dart';

enum AstrologerFilter { all, pending, active, online }

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AstrologerService _service = AstrologerService();
  List<AstrologerModel> _astrologers = [];
  bool _isLoading = true;
  String _searchQuery = '';
  AstrologerFilter _currentFilter = AstrologerFilter.all;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAstrologers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAstrologers() async {
    setState(() => _isLoading = true);
    try {
      final list = await _service.fetchAstrologers();
      if (mounted) {
        setState(() {
          _astrologers = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<AstrologerModel> get _filteredAstrologers {
    return _astrologers.where((astro) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = astro.name.toLowerCase().contains(q);
        final matchesEmail = astro.email.toLowerCase().contains(q);
        final matchesSkills = astro.skills.any((s) => s.toLowerCase().contains(q));
        if (!matchesName && !matchesEmail && !matchesSkills) {
          return false;
        }
      }

      switch (_currentFilter) {
        case AstrologerFilter.pending:
          return astro.isPendingOnboarding;
        case AstrologerFilter.active:
          return !astro.isPendingOnboarding;
        case AstrologerFilter.online:
          return astro.isOnline;
        case AstrologerFilter.all:
          return true;
      }
    }).toList();
  }

  int get _totalCount => _astrologers.length;
  int get _pendingCount => _astrologers.where((a) => a.isPendingOnboarding).length;
  int get _activeCount => _astrologers.where((a) => !a.isPendingOnboarding).length;
  int get _totalConsultedMinutes =>
      _astrologers.fold(0, (sum, a) => sum + a.totalMinutesConsulted);

  Future<void> _openAddAstrologerDialog() async {
    final created = await AddAstrologerDialog.show(
      context,
      onAdd: (name, email, password) async {
        try {
          final newAstro = await _service.registerAstrologer(
            name: name,
            email: email,
            password: password,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.statusActive, size: 20),
                    SizedBox(width: 8),
                    Text('Astrologer successfully registered in Firebase & Supabase!'),
                  ],
                ),
                backgroundColor: AppTheme.bgElevated,
              ),
            );
          }

          // Reload fresh list from Supabase
          await _loadAstrologers();

          return newAstro;
        } catch (e) {
          debugPrint('[AddDialog] Backend call exception: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Registration error: ${e.toString().replaceAll('Exception: ', '')}'),
                backgroundColor: AppTheme.statusError,
                duration: const Duration(seconds: 5),
              ),
            );
          }
          return null;
        }
      },
    );

    if (created != null && mounted) {
      ShareCredentialsDialog.show(
        context,
        astrologer: created,
        password: created.initialPassword ?? 'OmAstroPassword#123',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgVoid,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            _buildTopNavBar(),

            // Main Content Area
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppTheme.primaryGold),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAstrologers,
                      color: AppTheme.primaryGold,
                      backgroundColor: AppTheme.bgCard,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Summary KPI Cards
                            _buildKpiSection(),
                            const SizedBox(height: 28),

                            // Filter & Search Toolbar
                            _buildControlBar(),
                            const SizedBox(height: 20),

                            // Astrologers Directory
                            _buildAstrologersSection(),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: const Color(0xFF0F0E17),
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
        label: const Text(
          'Add Astrologer',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        onPressed: _openAddAstrologerDialog,
      ),
    );
  }

  Widget _buildTopNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: const BoxDecoration(
        color: AppTheme.bgSurface,
        border: Border(bottom: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo & Branding
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryGold, AppTheme.primaryGoldDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryGold.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.auto_awesome,
                    color: Color(0xFF0F0E17),
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'OMASTRO',
                        style: TextStyle(
                          color: AppTheme.primaryGold,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'ADMIN',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Vendor & Astrologer Management Portal',
                    style: TextStyle(
                      color: AppTheme.textDim,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Right Actions
          Row(
            children: [
              // Refresh button
              IconButton(
                tooltip: 'Refresh Data',
                icon: const Icon(Icons.refresh_rounded, color: AppTheme.textMuted, size: 20),
                onPressed: _loadAstrologers,
              ),
              const SizedBox(width: 8),
              // Sync Indicator
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: AppTheme.statusActive),
                    SizedBox(width: 8),
                    Text(
                      'Supabase Connected',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              ElevatedButton.icon(
                onPressed: _openAddAstrologerDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Astrologer'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;
        final isMedium = constraints.maxWidth > 600 && constraints.maxWidth <= 900;

        if (isWide) {
          return Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Total Astrologers',
                  value: '$_totalCount',
                  subtitle: 'Registered on platform',
                  icon: Icons.people_alt_outlined,
                  accentColor: AppTheme.primaryGold,
                  bgTint: AppTheme.goldGlow,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SummaryCard(
                  title: 'Pending Onboarding',
                  value: '$_pendingCount',
                  subtitle: 'Awaiting mobile app setup',
                  icon: Icons.pending_actions_rounded,
                  accentColor: AppTheme.statusPending,
                  bgTint: AppTheme.statusPendingBg,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SummaryCard(
                  title: 'Active & Verified',
                  value: '$_activeCount',
                  subtitle: 'Accepting consultations',
                  icon: Icons.verified_user_outlined,
                  accentColor: AppTheme.statusActive,
                  bgTint: AppTheme.statusActiveBg,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SummaryCard(
                  title: 'Consulted Minutes',
                  value: '${_totalConsultedMinutes}m',
                  subtitle: 'Total platform duration',
                  icon: Icons.phone_in_talk_outlined,
                  accentColor: AppTheme.statusBlue,
                  bgTint: AppTheme.statusBlueBg,
                ),
              ),
            ],
          );
        } else if (isMedium) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Total Astrologers',
                      value: '$_totalCount',
                      subtitle: 'Registered on platform',
                      icon: Icons.people_alt_outlined,
                      accentColor: AppTheme.primaryGold,
                      bgTint: AppTheme.goldGlow,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SummaryCard(
                      title: 'Pending Onboarding',
                      value: '$_pendingCount',
                      subtitle: 'Awaiting mobile app setup',
                      icon: Icons.pending_actions_rounded,
                      accentColor: AppTheme.statusPending,
                      bgTint: AppTheme.statusPendingBg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Active & Verified',
                      value: '$_activeCount',
                      subtitle: 'Accepting consultations',
                      icon: Icons.verified_user_outlined,
                      accentColor: AppTheme.statusActive,
                      bgTint: AppTheme.statusActiveBg,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SummaryCard(
                      title: 'Consulted Minutes',
                      value: '${_totalConsultedMinutes}m',
                      subtitle: 'Total platform duration',
                      icon: Icons.phone_in_talk_outlined,
                      accentColor: AppTheme.statusBlue,
                      bgTint: AppTheme.statusBlueBg,
                    ),
                  ),
                ],
              ),
            ],
          );
        } else {
          return Column(
            children: [
              SummaryCard(
                title: 'Total Astrologers',
                value: '$_totalCount',
                subtitle: 'Registered on platform',
                icon: Icons.people_alt_outlined,
                accentColor: AppTheme.primaryGold,
                bgTint: AppTheme.goldGlow,
              ),
              const SizedBox(height: 12),
              SummaryCard(
                title: 'Pending Onboarding',
                value: '$_pendingCount',
                subtitle: 'Awaiting mobile app setup',
                icon: Icons.pending_actions_rounded,
                accentColor: AppTheme.statusPending,
                bgTint: AppTheme.statusPendingBg,
              ),
              const SizedBox(height: 12),
              SummaryCard(
                title: 'Active & Verified',
                value: '$_activeCount',
                subtitle: 'Accepting consultations',
                icon: Icons.verified_user_outlined,
                accentColor: AppTheme.statusActive,
                bgTint: AppTheme.statusActiveBg,
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildControlBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;

              final searchField = SizedBox(
                width: isWide ? 280 : double.infinity,
                height: 42,
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textWhite),
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search by name, email, skill...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppTheme.textDim),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            iconSize: 16,
                            icon: const Icon(Icons.close, color: AppTheme.textDim),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                  ),
                ),
              );

              final filterTabs = Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filterChip(AstrologerFilter.all, 'All ($_totalCount)'),
                  _filterChip(AstrologerFilter.pending, 'Pending Onboarding ($_pendingCount)'),
                  _filterChip(AstrologerFilter.active, 'Active ($_activeCount)'),
                  _filterChip(AstrologerFilter.online, 'Online Now'),
                ],
              );

              if (isWide) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    filterTabs,
                    searchField,
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    searchField,
                    const SizedBox(height: 14),
                    filterTabs,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _filterChip(AstrologerFilter filter, String label) {
    final isSelected = _currentFilter == filter;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _currentFilter = filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGold : AppTheme.bgSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGold : AppTheme.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0F0E17) : AppTheme.textMuted,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildAstrologersSection() {
    final list = _filteredAstrologers;

    if (list.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Column(
          children: [
            const Icon(Icons.person_search_outlined, size: 48, color: AppTheme.textDim),
            const SizedBox(height: 14),
            const Text(
              'No astrologers found',
              style: TextStyle(
                color: AppTheme.textWhite,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try clearing your search query or add a new astrologer.',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _openAddAstrologerDialog,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add New Astrologer'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 1;
        if (constraints.maxWidth > 1100) {
          crossAxisCount = 3;
        } else if (constraints.maxWidth > 700) {
          crossAxisCount = 2;
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 360,
          ),
          itemBuilder: (context, index) {
            final astro = list[index];
            return AstrologerCard(
              astrologer: astro,
              onRefresh: _loadAstrologers,
            );
          },
        );
      },
    );
  }
}
