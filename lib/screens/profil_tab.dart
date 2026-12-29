import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/notification_service.dart';

class ProfilTab extends StatelessWidget {
  const ProfilTab({super.key});

  Future<void> _connectGoogle(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    try {
      final email = await auth.connectGoogleCalendar();
      if (!context.mounted) return;
      if (email != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terhubung ke Google Calendar ($email).'),
            backgroundColor: const Color(0xFF2F6649),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFF9A6B12),
        ),
      );
    }
  }

  Future<void> _testNotification(BuildContext context) async {
    await NotificationService.instance.scheduleTestNotification10s();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Notifikasi uji coba dijadwalkan. Akan muncul dalam 10 detik!',
        ),
        backgroundColor: Color(0xFF2F6649),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Sesi lokal dan seluruh pengingat notifikasi terjadwal akan dihapus.',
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
    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final googleEmail = auth.googleEmail;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Profil & Pengaturan',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E2822),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Akun aktif, integrasi Google Calendar, dan tim pengembang.',
            style: TextStyle(fontSize: 13, color: Color(0xFF5F6B64)),
          ),
          const SizedBox(height: 16),
          if (user != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2F6649),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: const Color(0xFFE7F0EA),
                    child: Text(
                      user.fullName.isNotEmpty
                          ? user.fullName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2F6649),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${user.username} • ${user.email}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5E9E5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 20,
                      color: Color(0xFF2F6649),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Integrasi Google Calendar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E2822),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  googleEmail != null
                      ? 'Terhubung dengan akun: $googleEmail'
                      : 'Belum terhubung via OAuth. Kamu tetap bisa menggunakan tombol "Tambah ke Kalender" instan di halaman detail tanaman.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF5F6B64),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => _connectGoogle(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE7F0EA),
                          foregroundColor: const Color(0xFF2F6649),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.link_rounded, size: 17),
                        label: Text(
                          googleEmail != null
                              ? 'Ganti Akun Google'
                              : 'Hubungkan Google',
                        ),
                      ),
                    ),
                    if (googleEmail != null) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () => auth.disconnectGoogleCalendar(),
                        child: const Text('Putus'),
                      ),
                    ],
                  ],
                ),
                const Divider(height: 24),
                const Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 20,
                      color: Color(0xFF2F6649),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Pengingat Notifikasi Lokal',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E2822),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Notifikasi otomatis dijadwalkan pukul 07.00 WIB sesuai tanggal siram berikutnya.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF5F6B64)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _testNotification(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2F6649),
                    side: const BorderSide(color: Color(0xFF2F6649)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.alarm_on_rounded, size: 17),
                  label: const Text('Uji Notifikasi (10 Detik)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Tim Pengembang (D4 Teknik Informatika — ULBI)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2822),
            ),
          ),
          const SizedBox(height: 10),
          _buildMemberCard(
            initials: 'ZN',
            photoBasePath: 'assets/images/profile/zahra',
            name: "Zahra Nur'azijah Lutfiani",
            npm: '714240052',
            prodi: 'D4 Teknik Informatika • Semester 5',
            role: 'Repo & DevOps, Backend Auth/JWT, Flutter Auth & Notifikasi',
          ),
          const SizedBox(height: 10),
          _buildMemberCard(
            initials: 'KS',
            photoBasePath: 'assets/images/profile/keyla',
            name: 'Keyla Sun',
            npm: '714240048',
            prodi: 'D4 Teknik Informatika • Semester 5',
            role: 'Backend CRUD & Rekomendasi, Flutter Kebun, Kalender & Form',
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB5452F),
              side: const BorderSide(color: Color(0xFFE5C4BC)),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text(
              'Keluar dari Akun',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard({
    required String initials,
    required String photoBasePath,
    required String name,
    required String npm,
    required String prodi,
    required String role,
  }) {
    final fallbackInitials = Text(
      initials,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: Color(0xFF2F6649),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9E5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFE7F0EA),
            child: ClipOval(
              child: Image.asset(
                '$photoBasePath.jpeg',
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Image.asset(
                  '$photoBasePath.jpg',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallbackInitials,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2822),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NPM $npm • $prodi',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2F6649),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF5F6B64),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
