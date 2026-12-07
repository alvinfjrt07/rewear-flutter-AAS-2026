
import 'package:flutter/material.dart';
import '../services/product_service.dart';

const Color stockGreen = Color(0xFF315C46);
const Color stockBackground = Color(0xFFF5F7F3);

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  late Future<List<dynamic>> productsFuture;

  final TextEditingController searchController =
      TextEditingController();

  String keyword = '';

  @override
  void initState() {
    super.initState();
    productsFuture = ProductService.getProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshProducts() async {
    final future = ProductService.getProducts();

    setState(() {
      productsFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  int getStock(dynamic product) {
    return int.tryParse(
          product['stok']?.toString() ?? '0',
        ) ??
        0;
  }

  int getPrice(dynamic product) {
  final harga = product is Map ? product['harga'] : product;

  return (double.tryParse(harga?.toString() ?? '') ?? 0).round();
}

  String formatRupiah(int value) {
    final text = value.toString();
    final result = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      result.write(text[i]);

      final remaining = text.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp $result';
  }

  // TAMBAH STOK
  Future<void> addStock(
    Map<String, dynamic> product,
  ) async {
    final jumlah = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AddStockDialog(
          productName:
              product['nama']?.toString() ?? 'Produk',
          currentStock: getStock(product),
        );
      },
    );

    if (jumlah == null || !mounted) return;

    try {
      final id = int.tryParse(
        product['id']?.toString() ?? '',
      );

      if (id == null) {
        throw Exception('ID produk tidak valid');
      }

      final stokBaru = getStock(product) + jumlah;

      final result = await ProductService.updateProduct(
        id,
        {
          'nama': product['nama'],
          'kategori': product['kategori'],
          'harga': getPrice(product),
          'stok': stokBaru,
          'deskripsi': product['deskripsi'] ?? '',
          'gambar': product['gambar'] ?? '',
        },
      );

      if (!mounted) return;

      await refreshProducts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ??
                'Stok berhasil ditambahkan',
          ),
          backgroundColor: stockGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menambahkan stok: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // KARTU RINGKASAN
  Widget summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // STATUS STOK
  Widget stockStatus(int stok) {
    Color color;
    Color background;
    String label;

    if (stok <= 0) {
      color = Colors.red;
      background = const Color(0xFFFFEEEE);
      label = 'Habis';
    } else if (stok <= 5) {
      color = Colors.orange.shade800;
      background = const Color(0xFFFFF3DF);
      label = 'Menipis';
    } else {
      color = stockGreen;
      background = const Color(0xFFE8F4EC);
      label = 'Tersedia';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // KARTU PRODUK
  Widget productCard(Map<String, dynamic> product) {
    final stok = getStock(product);
    final gambar = product['gambar']?.toString() ?? '';

    final Color statusColor = stok <= 0
        ? Colors.red
        : stok <= 5
            ? Colors.orange
            : stockGreen;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border(
          left: BorderSide(
            color: statusColor,
            width: 4,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 65,
              height: 65,
              child: gambar.startsWith('http')
                  ? Image.network(
                      gambar,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          color: const Color(0xFFE8F0E9),
                          child: const Icon(
                            Icons.image_not_supported,
                            color: stockGreen,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFFE8F0E9),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: stockGreen,
                        size: 30,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['nama']?.toString() ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF263B30),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  product['kategori']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Stok: $stok',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatRupiah(getPrice(product)),
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              stockStatus(stok),
              const SizedBox(height: 7),
              IconButton(
                onPressed: () => addStock(product),
                tooltip: 'Tambah stok',
                icon: const Icon(
                  Icons.add_circle,
                  color: stockGreen,
                  size: 29,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // HALAMAN UTAMA STOCK
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: stockGreen,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off,
                  size: 50,
                  color: Colors.grey,
                ),
                const SizedBox(height: 10),
                const Text('Gagal mengambil data stok'),
                TextButton(
                  onPressed: refreshProducts,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final products = snapshot.data ?? [];

        final totalProduk = products.length;

        final totalStok = products.fold<int>(
          0,
          (total, product) => total + getStock(product),
        );

        final totalNilai = products.fold<int>(
          0,
          (total, product) =>
              total +
              (getStock(product) * getPrice(product)),
        );

        final stokMenipis = products.where((product) {
          return getStock(product) <= 5;
        }).length;

        final produkTersedia = products.where((product) {
          return getStock(product) > 0;
        }).length;

        final persentase = totalProduk == 0
            ? 0
            : ((produkTersedia / totalProduk) * 100).round();

        final filteredProducts = products.where((product) {
          final nama =
              product['nama']?.toString().toLowerCase() ?? '';
          final kategori =
              product['kategori']?.toString().toLowerCase() ?? '';

          return nama.contains(keyword) ||
              kategori.contains(keyword);
        }).toList();

        return RefreshIndicator(
          color: stockGreen,
          onRefresh: refreshProducts,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              // TOTAL NILAI STOK
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF176044),
                      Color(0xFF438365),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL NILAI STOK',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      formatRupiah(totalNilai),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 25,
                      ),
                    ),
                    const Divider(
                      color: Colors.white30,
                      height: 30,
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$totalProduk Produk',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.trending_up,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$persentase% Tersedia',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // RINGKASAN PRODUK DAN STOK
              Row(
                children: [
                  Expanded(
                    child: summaryCard(
                      title: 'Total Produk',
                      value: totalProduk.toString(),
                      icon: Icons.inventory_2_outlined,
                      color: stockGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: summaryCard(
                      title: 'Total Stok',
                      value: totalStok.toString(),
                      icon: Icons.warehouse_outlined,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              summaryCard(
                title: 'Stok Menipis atau Habis',
                value: '$stokMenipis Produk',
                icon: Icons.warning_amber_rounded,
                color: Colors.orange.shade800,
              ),

              const SizedBox(height: 22),

              // PENCARIAN
              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    keyword = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Cari produk atau kategori...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: stockGreen,
                  ),
                  suffixIcon: keyword.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() {
                              keyword = '';
                            });
                          },
                          icon: const Icon(Icons.close),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // JUDUL DAFTAR PRODUK
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Daftar Produk',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263B30),
                    ),
                  ),
                  Text(
                    '${filteredProducts.length} Produk',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              if (filteredProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: Text(
                      'Produk tidak ditemukan',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),

              ...filteredProducts.map((product) {
                return productCard(
                  Map<String, dynamic>.from(product),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// DIALOG TAMBAH STOK
class AddStockDialog extends StatefulWidget {
  final String productName;
  final int currentStock;

  const AddStockDialog({
    super.key,
    required this.productName,
    required this.currentStock,
  });

  @override
  State<AddStockDialog> createState() =>
      _AddStockDialogState();
}

class _AddStockDialogState extends State<AddStockDialog> {
  final TextEditingController controller =
      TextEditingController();

  String? errorMessage;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void submit() {
    final jumlah = int.tryParse(controller.text.trim());

    if (jumlah == null || jumlah <= 0) {
      setState(() {
        errorMessage = 'Masukkan jumlah stok lebih dari 0';
      });
      return;
    }

    Navigator.of(context).pop(jumlah);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      title: const Text('Tambah Stok'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.productName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Text('Stok sekarang: ${widget.currentStock}'),
          const SizedBox(height: 15),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            onChanged: (_) {
              if (errorMessage != null) {
                setState(() {
                  errorMessage = null;
                });
              }
            },
            decoration: InputDecoration(
              labelText: 'Jumlah stok tambahan',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(
                Icons.add_box_outlined,
              ),
              errorText: errorMessage,
            ),
            onSubmitted: (_) => submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: stockGreen,
            foregroundColor: Colors.white,
          ),
          child: const Text('Tambah'),
        ),
      ],
    );
  }
}
