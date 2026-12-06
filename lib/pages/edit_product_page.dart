
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/product_service.dart';

class EditProductPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductPage({
    super.key,
    required this.product,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController namaController;
  late TextEditingController kategoriController;
  late TextEditingController hargaController;
  late TextEditingController stokController;
  late TextEditingController deskripsiController;

  Uint8List? imageBytes;
  String? imageName;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    namaController = TextEditingController(
      text: widget.product['nama']?.toString() ?? '',
    );

    kategoriController = TextEditingController(
      text: widget.product['kategori']?.toString() ?? '',
    );

    hargaController = TextEditingController(
      text: widget.product['harga']?.toString().split('.').first ?? '',
    );

    stokController = TextEditingController(
      text: widget.product['stok']?.toString() ?? '',
    );

    deskripsiController = TextEditingController(
      text: widget.product['deskripsi']?.toString() ?? '',
    );
  }

  // Memilih gambar dari galeri
  Future<void> pilihGambar() async {
    final picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        imageBytes = bytes;
        imageName = image.name;
      });
    }
  }

  // Menyimpan perubahan produk
  Future<void> simpanPerubahan() async {
    if (namaController.text.trim().isEmpty ||
        kategoriController.text.trim().isEmpty ||
        hargaController.text.trim().isEmpty ||
        stokController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua data'),
        ),
      );
      return;
    }

    final harga = int.tryParse(hargaController.text);
    final stok = int.tryParse(stokController.text);

    if (harga == null || stok == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga dan stok harus berupa angka'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Menggunakan gambar lama jika tidak memilih gambar baru
      String gambar = widget.product['gambar']?.toString() ?? '';

      // Upload gambar baru jika dipilih
      if (imageBytes != null && imageName != null) {
        gambar = await ProductService.uploadImage(
          imageBytes!,
          imageName!,
        );
      }

      // Update data produk
      final result = await ProductService.updateProduct(
        int.parse(widget.product['id'].toString()),
        {
          'nama': namaController.text.trim(),
          'kategori': kategoriController.text.trim(),
          'harga': harga,
          'stok': stok,
          'deskripsi': deskripsiController.text.trim(),
          'gambar': gambar,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Produk berhasil diperbarui',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengedit produk: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    kategoriController.dispose();
    hargaController.dispose();
    stokController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gambarLama =
        widget.product['gambar']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview gambar
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 180,
                      height: 180,
                      child: imageBytes != null
                          ? Image.memory(
                              imageBytes!,
                              fit: BoxFit.cover,
                            )
                          : gambarLama.isNotEmpty
                              ? Image.network(
                                  gambarLama,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.image_not_supported,
                                      size: 60,
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.image,
                                  size: 60,
                                ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: isLoading ? null : pilihGambar,
                    icon: const Icon(Icons.image),
                    label: const Text('Ganti Gambar'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Produk',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: kategoriController,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: hargaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Harga',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: stokController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Stok',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: deskripsiController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : simpanPerubahan,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Simpan Perubahan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
