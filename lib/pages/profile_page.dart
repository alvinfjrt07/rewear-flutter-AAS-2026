
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'category_page.dart';

const Color hijau = Color(0xFF315C46);

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> logout(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;

    await AuthService.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: AuthService.getProfile(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: hijau),
          );
        }

        final username = snapshot.data?['username'] ?? '';
        final email = snapshot.data?['email'] ?? '';
        final role = snapshot.data?['role'] ?? 'karyawan';

        final nama = username.isNotEmpty
            ? username
            : 'Pengguna ReWear';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profil Saya',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF263B30),
                ),
              ),

              const SizedBox(height: 20),

              // Kartu profil
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: const Color(0xFFE3EDE5),
                      child: Text(
                        nama[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          color: hijau,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      nama,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      email.isNotEmpty
                          ? email
                          : 'Email belum tersedia',
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Chip(
                      avatar: const Icon(
                        Icons.verified_user,
                        color: hijau,
                        size: 18,
                      ),
                      label: Text(
                        role == 'admin' ? 'Admin' : 'Karyawan',
                      ),
                      backgroundColor: const Color(0xFFE3EDE5),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Informasi Akun',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline,
                        color: hijau,
                      ),
                      title: const Text('Username'),
                      subtitle: Text(nama),
                      contentPadding: EdgeInsets.zero,
                    ),

                    const Divider(),

                    ListTile(
                      leading: const Icon(
                        Icons.email_outlined,
                        color: hijau,
                      ),
                      title: const Text('Email'),
                      subtitle: Text(
                        email.isNotEmpty ? email : '-',
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),

                    const Divider(),

                    ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: hijau,
                      ),
                      title: const Text('Role'),
                      subtitle: Text(
                        role == 'admin' ? 'Admin' : 'Karyawan',
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Tentang aplikasi
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.info_outline,
                    color: hijau,
                  ),
                  title: const Text('Tentang ReWear'),
                  subtitle: const Text(
                    'Platform pilihan fashion bekas berkualitas.',
                  ),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'ReWear',
                      applicationVersion: '1.0.0',
                      applicationLegalese:
                          'Aplikasi fashion preloved.',
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              // Menu Kelola Kategori khusus Admin
if (role == 'admin') ...[
  const SizedBox(height: 15),

  Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: ListTile(
      leading: const Icon(
        Icons.category_outlined,
        color: hijau,
      ),
      title: const Text('Kelola Kategori'),
      subtitle: const Text(
        'Tambah, edit, dan hapus kategori produk',
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CategoryPage(),
          ),
        );
      },
    ),
  ),
],

              // Tombol logout
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => logout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
