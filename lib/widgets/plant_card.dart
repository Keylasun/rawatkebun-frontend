import 'package:flutter/material.dart';
import '../models/plant_model.dart';
import '../utils/date_utils_wib.dart';
import 'plant_image.dart';

class PlantCard extends StatelessWidget {
  const PlantCard({
    super.key,
    required this.plant,
    required this.isGrid,
    required this.isWatering,
    required this.onTap,
    required this.onWater,
  });

  final PlantModel plant;
  final bool isGrid;
  final bool isWatering;
  final VoidCallback onTap;
  final VoidCallback onWater;

  Color _statusBg(int selisih) {
    if (selisih < 0) return const Color(0xFFFCECE8);
    if (selisih == 0) return const Color(0xFFFBF3DC);
    return const Color(0xFFE7F0EA);
  }

  Color _statusFg(int selisih) {
    if (selisih < 0) return const Color(0xFFB5452F);
    if (selisih == 0) return const Color(0xFF9A6B12);
    return const Color(0xFF2F6649);
  }

  Color _kondisiBg(String kondisi) {
    switch (kondisi) {
      case 'Perlu Pupuk':
        return const Color(0xFFFBF3DC);
      case 'Sakit':
        return const Color(0xFFFCECE8);
      default:
        return const Color(0xFFE7F0EA);
    }
  }

  Color _kondisiFg(String kondisi) {
    switch (kondisi) {
      case 'Perlu Pupuk':
        return const Color(0xFF9A6B12);
      case 'Sakit':
        return const Color(0xFFB5452F);
      default:
        return const Color(0xFF2F6649);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E9E5)),
          ),
          padding: EdgeInsets.all(isGrid ? 12 : 14),
          child: isGrid ? _buildGridLayout() : _buildListLayout(),
        ),
      ),
    );
  }

  Widget _buildListLayout() {
    final hasCal =
        plant.googleCalendarEventId != null &&
        plant.googleCalendarEventId!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'plant-photo-${plant.id}',
              child: PlantImage(
                photoSource: plant.effectivePhoto,
                jenisTanaman: plant.jenisTanaman,
                width: 72,
                height: 72,
                borderRadius: 14,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          plant.namaTanaman,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E2822),
                          ),
                        ),
                      ),
                      if (hasCal)
                        const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: Tooltip(
                            message: 'Tersinkron ke Google Calendar',
                            child: Icon(
                              Icons.event_available_rounded,
                              size: 16,
                              color: Color(0xFF2F6649),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _miniChip(
                        plant.jenisTanaman,
                        const Color(0xFFF3F5F3),
                        const Color(0xFF4F5D55),
                      ),
                      _miniChip(
                        plant.kondisiTanaman,
                        _kondisiBg(plant.kondisiTanaman),
                        _kondisiFg(plant.kondisiTanaman),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Siram tiap ${plant.intervalSiramHari} hari • Terakhir ${DateUtilsWib.formatReadableDate(plant.terakhirDisiram)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5F6B64),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if ((plant.catatanPerawatan ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            plant.catatanPerawatan!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF5F6B64),
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _statusBg(plant.selisihHari),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                DateUtilsWib.wateringStatusLabel(plant.selisihHari),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _statusFg(plant.selisihHari),
                ),
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: (isWatering || plant.isWateredToday) ? null : onWater,
              style: TextButton.styleFrom(
                foregroundColor: plant.isWateredToday
                    ? const Color(0xFF4A6B57)
                    : const Color(0xFF2F6649),
                disabledForegroundColor: const Color(0xFF4A6B57),
                backgroundColor: plant.isWateredToday
                    ? const Color(0xFFE7F0EA)
                    : const Color(0xFFF1F6F3),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: isWatering
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF2F6649),
                      ),
                    )
                  : Icon(
                      plant.isWateredToday
                          ? Icons.check_circle_rounded
                          : Icons.water_drop_rounded,
                      size: 16,
                    ),
              label: Text(
                isWatering
                    ? 'Menyiram...'
                    : (plant.isWateredToday ? 'Sudah Disiram' : 'Siram'),
                style:
                    const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Hero(
              tag: 'plant-photo-${plant.id}',
              child: AspectRatio(
                aspectRatio: 1.25,
                child: PlantImage(
                  photoSource: plant.effectivePhoto,
                  jenisTanaman: plant.jenisTanaman,
                  width: double.infinity,
                  borderRadius: 12,
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: _miniChip(
                plant.jenisTanaman,
                Colors.white.withValues(alpha: 0.92),
                const Color(0xFF1E2822),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          plant.namaTanaman,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2822),
          ),
        ),
        const SizedBox(height: 4),
        _miniChip(
          plant.kondisiTanaman,
          _kondisiBg(plant.kondisiTanaman),
          _kondisiFg(plant.kondisiTanaman),
        ),
        const Spacer(),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _statusBg(plant.selisihHari),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            DateUtilsWib.wateringStatusLabel(plant.selisihHari),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: _statusFg(plant.selisihHari),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.tonalIcon(
            onPressed: (isWatering || plant.isWateredToday) ? null : onWater,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE7F0EA),
              foregroundColor: const Color(0xFF2F6649),
              disabledBackgroundColor: const Color(0xFFE7F0EA),
              disabledForegroundColor: const Color(0xFF4A6B57),
              padding: const EdgeInsets.symmetric(vertical: 6),
              minimumSize: const Size.fromHeight(34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: isWatering
                ? const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF2F6649),
                    ),
                  )
                : Icon(
                    plant.isWateredToday
                        ? Icons.check_circle_rounded
                        : Icons.water_drop_rounded,
                    size: 15,
                  ),
            label: Text(
              isWatering
                  ? '...'
                  : (plant.isWateredToday ? 'Sudah Disiram' : 'Siram'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _miniChip(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
