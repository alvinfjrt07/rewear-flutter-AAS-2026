
import 'package:flutter/material.dart';

class DetailProductPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const DetailProductPage({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Produk"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product['gambar'] != null &&
                product['gambar'].toString().startsWith('https://'))
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product['gambar'],
                  width: double.infinity,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              )
            else
              const SizedBox(
                height: 250,
                child: Center(
                  child: Icon(Icons.image, size: 80),
                ),
              ),

            const SizedBox(height: 20),

            Text(
              product['nama'] ?? '',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              product['kategori'] ?? '',
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              "Rp ${product['harga']}",
              style: const TextStyle(
                fontSize: 22,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Text("Stok: ${product['stok']}"),

            const SizedBox(height: 20),

            const Text(
              "Deskripsi Produk",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              product['deskripsi'] ?? 'Tidak ada deskripsi',
            ),
          ],
        ),
      ),
    );
  }
}
