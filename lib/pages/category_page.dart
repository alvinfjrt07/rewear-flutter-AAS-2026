
import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late Future<List<dynamic>> categoriesFuture;

  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    categoriesFuture = ProductService.getCategories();
    checkRole();
  }

  // Mengecek role akun
  Future<void> checkRole() async {
    final profile = await AuthService.getProfile();

    if (!mounted) return;

    setState(() {
      isAdmin = profile['role'] == 'admin';
    });
  }

  // Memuat ulang kategori
  void refreshCategories() {
    setState(() {
      categoriesFuture = ProductService.getCategories();
    });
  }

  // Form tambah dan edit kategori
  Future<void> showCategoryDialog({
    int? id,
    String? nama,
  }) async {
    final controller = TextEditingController(text: nama ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            id == null ? 'Tambah Kategori' : 'Edit Kategori',
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nama Kategori',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final namaKategori = controller.text.trim();

                if (namaKategori.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nama kategori harus diisi'),
                    ),
                  );
                  return;
                }

                try {
                  if (id == null) {
                    await ProductService.addCategory(namaKategori);
                  } else {
                    await ProductService.updateCategory(
                      id,
                      namaKategori,
                    );
                  }

                  if (!context.mounted) return;
                  Navigator.pop(context, true);
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result == true) {
      refreshCategories();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori berhasil disimpan'),
        ),
      );
    }
  }

  // Hapus kategori
  Future<void> deleteCategory(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Kategori'),
          content: const Text(
            'Yakin ingin menghapus kategori ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await ProductService.deleteCategory(id);

      refreshCategories();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kategori berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus kategori: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori Produk'),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Gagal memuat kategori: ${snapshot.error}'),
            );
          }

          final categories = snapshot.data ?? [];

          if (categories.isEmpty) {
            return const Center(
              child: Text('Belum ada kategori'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];

              final id = int.parse(category['id'].toString());
              final nama = category['nama_kategori'].toString();

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.category),
                  ),
                  title: Text(nama),

                  trailing: isAdmin
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                showCategoryDialog(
                                  id: id,
                                  nama: nama,
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                deleteCategory(id);
                              },
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () {
                showCategoryDialog();
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
