import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/plant_model.dart';
import '../providers/auth_provider.dart';
import '../providers/plant_provider.dart';
import '../utils/date_utils_wib.dart';
import '../widgets/plant_card.dart';
import '../widgets/state_views.dart';
import 'plant_detail_screen.dart';
import 'plant_form_screen.dart';

class KebunTab extends StatefulWidget {
  const KebunTab({
    super.key,
    required this.onAskAiForPlant,
  });

  final void Function(PlantModel plant) onAskAiForPlant;

  @override
  State<KebunTab> createState() => _KebunTabState();
}

class _KebunTabState extends State<KebunTab> {
  static const _jenisFilters = ['Semua', 'Indoor', 'Outdoor', 'Hidroponik'];
  static const _kondisiFilters = ['Semua', 'Sehat', 'Perlu Pupuk', 'Sakit'];

  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final plantProvider = context.read<PlantProvider>();
      if (plantProvider.plants.isEmpty && !plantProvider.isLoading) {
        plantProvider.fetchPlants();
      }
      plantProvider.fetchCatalog();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final provider = context.read<PlantProvider>();
    provider.setSearchQuery(value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        provider.fetchPlants();
      }
    });
  }

  Future<void> _waterPlant(PlantModel plant) async {
    final provider = context.read<PlantProvider>();
    final updated = await provider.waterPlant(plant.id);
    if (!mounted) return;
    if (updated != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${updated.namaTanaman} sudah disiram! Jadwal berikutnya ${DateUtilsWib.formatReadableDate(updated.jadwalSiramBerikutnya)}.',
          ),
          backgroundColor: const Color(0xFF2F6649),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui jadwal siram.'),
          backgroundColor: Color(0xFFB5452F),
        ),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Sesi login dan pengingat notifikasi lokal akan dibersihkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB5452F),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  Future<void> _openAddPlant() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PlantFormScreen()),
    );
  }

  Future<void> _openDetail(PlantModel plant) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlantDetailScreen(
          plantId: plant.id,
          initialPlant: plant,
          onAskAiForPlant: widget.onAskAiForPlant,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final plantProvider = context.watch<PlantProvider>();
    final user = auth.user;
    final firstName = (user?.fullName ?? user?.username ?? 'Pekebun')
        .trim()
        .split(' ')
        .first;
    final plants = plantProvider.plants;
    final dueCount = plantProvider.dueTodayOrLateCount;
    final attentionCount = plantProvider.attentionCount;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, $firstName',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E2822),
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateUtilsWib.formatTodayBanner(),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF5F6B64),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: plantProvider.isGridView
                        ? 'Tampilan Daftar'
                        : 'Tampilan Grid',
                    onPressed: plantProvider.toggleViewMode,
                    icon: Icon(
                      plantProvider.isGridView
                          ? Icons.view_list_rounded
                          : Icons.grid_view_rounded,
                      color: const Color(0xFF2F6649),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Keluar',
                    onPressed: _confirmLogout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Color(0xFF5F6B64),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _summaryTile(
                      label: 'Total Koleksi',
                      value: '${plants.length}',
                      icon: Icons.yard_rounded,
                      bg: const Color(0xFFE7F0EA),
                      fg: const Color(0xFF2F6649),
                      onTap: () {
                        plantProvider.resetFilters();
                        _searchController.clear();
                        plantProvider.fetchPlants();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _summaryTile(
                      label: 'Perlu Siram',
                      value: '$dueCount',
                      icon: Icons.water_drop_rounded,
                      bg: dueCount > 0
                          ? const Color(0xFFFCECE8)
                          : const Color(0xFFE7F0EA),
                      fg: dueCount > 0
                          ? const Color(0xFFB5452F)
                          : const Color(0xFF2F6649),
                      onTap: null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _summaryTile(
                      label: 'Butuh Rawat',
                      value: '$attentionCount',
                      icon: Icons.healing_rounded,
                      bg: attentionCount > 0
                          ? const Color(0xFFFBF3DC)
                          : const Color(0xFFE7F0EA),
                      fg: attentionCount > 0
                          ? const Color(0xFF9A6B12)
                          : const Color(0xFF2F6649),
                      onTap: () {
                        plantProvider.setKondisiFilter(
                          plantProvider.selectedKondisi == 'Perlu Pupuk'
                              ? 'Semua'
                              : 'Perlu Pupuk',
                        );
                        plantProvider.fetchPlants();
                      },
                    ),
                  ),
                ],
              ),
              if (plants.isNotEmpty) ...[
                const SizedBox(height: 10),
                _buildGardenProgressBar(plants.length, dueCount),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Cari nama tanaman...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5F6B64),
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            plantProvider.setSearchQuery('');
                            plantProvider.fetchPlants();
                          },
                          icon: const Icon(Icons.clear_rounded, size: 18),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E9E5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E9E5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF2F6649)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ..._jenisFilters.map((jenis) {
                      final selected = plantProvider.selectedJenis == jenis;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(jenis),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (_) {
                            plantProvider.setJenisFilter(jenis);
                            plantProvider.fetchPlants();
                          },
                          selectedColor: const Color(0xFFE7F0EA),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? const Color(0xFF2F6649)
                                : const Color(0xFF5F6B64),
                          ),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF2F6649)
                                : const Color(0xFFDCE2DD),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    }),
                    const VerticalDivider(width: 14, indent: 6, endIndent: 6),
                    ..._kondisiFilters.where((k) => k != 'Semua').map((kondisi) {
                      final selected = plantProvider.selectedKondisi == kondisi;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(kondisi),
                          selected: selected,
                          showCheckmark: false,
                          onSelected: (val) {
                            plantProvider.setKondisiFilter(
                              val ? kondisi : 'Semua',
                            );
                            plantProvider.fetchPlants();
                          },
                          selectedColor: const Color(0xFFFBF3DC),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? const Color(0xFF9A6B12)
                                : const Color(0xFF5F6B64),
                          ),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xFF9A6B12)
                                : const Color(0xFFDCE2DD),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _buildBody(plantProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(PlantProvider plantProvider) {
    if (plantProvider.isLoading && plantProvider.plants.isEmpty) {
      return const LoadingStateView();
    }
    if (plantProvider.errorMessage != null && plantProvider.plants.isEmpty) {
      return ErrorStateView(
        message: plantProvider.errorMessage!,
        onRetry: () => plantProvider.fetchPlants(),
      );
    }
    if (plantProvider.plants.isEmpty) {
      return EmptyStateView(
        isFiltered: plantProvider.hasActiveFilters,
        onAction: () {
          if (plantProvider.hasActiveFilters) {
            _searchController.clear();
            plantProvider.resetFilters();
            plantProvider.fetchPlants();
          } else {
            _openAddPlant();
          }
        },
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF2F6649),
      onRefresh: () => plantProvider.fetchPlants(),
      child: plantProvider.isGridView
          ? LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 680 ? 3 : 2;
                return GridView.builder(
                  padding: const EdgeInsets.only(bottom: 92),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: plantProvider.plants.length,
                  itemBuilder: (_, index) {
                    final plant = plantProvider.plants[index];
                    return PlantCard(
                      plant: plant,
                      isGrid: true,
                      isWatering: plantProvider.isWatering(plant.id),
                      onTap: () => _openDetail(plant),
                      onWater: () => _waterPlant(plant),
                    );
                  },
                );
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 92),
              itemCount: plantProvider.plants.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final plant = plantProvider.plants[index];
                return PlantCard(
                  plant: plant,
                  isGrid: false,
                  isWatering: plantProvider.isWatering(plant.id),
                  onTap: () => _openDetail(plant),
                  onWater: () => _waterPlant(plant),
                );
              },
            ),
    );
  }

  Widget _buildGardenProgressBar(int total, int dueCount) {
    final safeCount = (total - dueCount).clamp(0, total);
    final ratio = total > 0 ? safeCount / total : 1.0;
    final pct = (ratio * 100).round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E9E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Kesiapan Jadwal Kebun',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5F6B64),
                ),
              ),
              const Spacer(),
              Text(
                '$safeCount/$total terjaga ($pct%)',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2F6649),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: const Color(0xFFE7F0EA),
              color: dueCount > 0
                  ? const Color(0xFF9A6B12)
                  : const Color(0xFF2F6649),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile({
    required String label,
    required String value,
    required IconData icon,
    required Color bg,
    required Color fg,
    VoidCallback? onTap,
  }) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 15, color: fg),
                  const Spacer(),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
