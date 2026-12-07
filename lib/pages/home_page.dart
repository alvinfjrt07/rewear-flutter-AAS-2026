
import 'package:flutter/material.dart';
import '../services/product_service.dart';
import 'add_product_page.dart';
import 'edit_product_page.dart';
import 'detail_product_page.dart';
import 'profile_page.dart';
import 'stock_page.dart';

const Color hijau = Color(0xFF315C46);
const Color latar = Color(0xFFF5F7F3);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<dynamic>> productsFuture;

  final searchController = TextEditingController();

  String keyword = '';
  String selectedCategory = 'Semua';
  int currentIndex = 0;

  final Set<String> favoriteIds = {};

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

  void refreshProducts() {
    setState(() {
      productsFuture = ProductService.getProducts();
    });
  }

  Future<void> tambahProduk() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddProductPage(),
      ),
    );

    if (result == true && mounted) {
      refreshProducts();
    }
  }

  Future<void> editProduk(Map<String, dynamic> product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProductPage(product: product),
      ),
    );

    if (result == true && mounted) {
      refreshProducts();
    }
  }

  Future<void> hapusProduk(int id) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Hapus Produk'),
        content: const Text(
          'Yakin ingin menghapus produk ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;

    try {
      final result = await ProductService.deleteProduct(id);

      if (!mounted) return;

      setState(() {
        favoriteIds.remove(id.toString());
      });

      refreshProducts();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Produk berhasil dihapus',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus produk: $e'),
        ),
      );
    }
  }

  void toggleFavorite(String id) {
    setState(() {
      if (favoriteIds.contains(id)) {
        favoriteIds.remove(id);
      } else {
        favoriteIds.add(id);
      }
    });
  }

  void bukaDetail(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailProductPage(product: product),
      ),
    );
  }

  // HEADER BANNER
  Widget buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF315C46),
            Color(0xFF527D62),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FASHION PILIHANMU',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tampil keren,\ntetap hemat!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Temukan berbagai fashion menarik di ReWear.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.shopping_bag_rounded,
            color: Colors.white,
            size: 75,
          ),
        ],
      ),
    );
  }

  // DASHBOARD RINGKASAN PRODUK
  Widget buildDashboard(List<dynamic> products) {
    final totalProduk = products.length;

    final totalStok = products.fold<int>(
      0,
      (total, product) {
        return total +
            (int.tryParse(
                  product['stok']?.toString() ?? '0',
                ) ??
                0);
      },
    );

    final stokMenipis = products.where((product) {
      final stok = int.tryParse(
            product['stok']?.toString() ?? '0',
          ) ??
          0;

      return stok <= 5;
    }).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Ringkasan Produk',
          'Pantau kondisi produk ReWear kamu',
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: buildDashboardCard(
                title: 'Total Produk',
                value: totalProduk.toString(),
                icon: Icons.inventory_2_rounded,
                color: hijau,
                background: const Color(0xFFE8F0E9),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildDashboardCard(
                title: 'Total Stok',
                value: totalStok.toString(),
                icon: Icons.warehouse_rounded,
                color: const Color(0xFF4776A8),
                background: const Color(0xFFE8EFF7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        buildDashboardCard(
          title: 'Stok Menipis',
          value: '$stokMenipis Produk',
          subtitle: 'Produk dengan stok 5 atau kurang',
          icon: Icons.warning_amber_rounded,
          color: const Color(0xFFB7791F),
          background: const Color(0xFFFFF3DF),
          fullWidth: true,
        ),
      ],
    );
  }

  // KARTU DASHBOARD
  Widget buildDashboardCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color background,
    String? subtitle,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: color.withOpacity(0.8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH BAR
  Widget buildSearch() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        setState(() {
          keyword = value.toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Cari pakaian yang kamu suka...',
        hintStyle: const TextStyle(
          color: Colors.grey,
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: hijau,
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
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // JUDUL SECTION
  Widget buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263B30),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // HALAMAN HOME
  Widget buildHome() {
    return FutureBuilder<List<dynamic>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: hijau),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 55,
                  color: Colors.grey,
                ),
                const SizedBox(height: 12),
                const Text('Gagal mengambil produk'),
                TextButton(
                  onPressed: refreshProducts,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final products = snapshot.data ?? [];

        final categories = [
          'Semua',
          ...products
              .map((p) => p['kategori']?.toString() ?? '')
              .where((c) => c.isNotEmpty)
              .toSet(),
        ];

        final filtered = products.where((p) {
          final nama = (p['nama'] ?? '').toString().toLowerCase();
          final kategori =
              (p['kategori'] ?? '').toString().toLowerCase();

          return (nama.contains(keyword) ||
                  kategori.contains(keyword)) &&
              (selectedCategory == 'Semua' ||
                  kategori == selectedCategory.toLowerCase());
        }).toList();

        return RefreshIndicator(
          color: hijau,
          onRefresh: () async {
            refreshProducts();
            await productsFuture;
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              buildBanner(),
              const SizedBox(height: 22),
              buildDashboard(products),
              const SizedBox(height: 25),
              buildSearch(),
              const SizedBox(height: 25),
              buildSectionTitle(
                'Kategori',
                'Pilih kategori fashion favoritmu',
              ),
              const SizedBox(height: 13),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: categories.map((category) {
                    final selected = selectedCategory == category;

                    return Padding(
                      padding: const EdgeInsets.only(right: 9),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        selectedColor: hijau,
                        backgroundColor: Colors.white,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: selected
                                ? hijau
                                : Colors.transparent,
                          ),
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Produk Terbaru',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263B30),
                    ),
                  ),
                  Text(
                    '${filtered.length} produk',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              buildProductGrid(filtered),
            ],
          ),
        );
      },
    );
  }

  // HALAMAN FAVORIT
  Widget buildFavorite() {
    return FutureBuilder<List<dynamic>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: hijau),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text('Gagal mengambil produk'),
          );
        }

        final favorites = (snapshot.data ?? []).where((p) {
          return favoriteIds.contains(p['id'].toString());
        }).toList();

        if (favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE7EEE8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    size: 55,
                    color: hijau,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Belum Ada Favorit',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Produk yang kamu sukai akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            buildSectionTitle(
              'Produk Favorit',
              'Kumpulan produk yang kamu sukai',
            ),
            const SizedBox(height: 18),
            buildProductGrid(favorites),
          ],
        );
      },
    );
  }

  // KARTU PRODUK
  Widget buildProductGrid(List<dynamic> products) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 55),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 55,
                color: Colors.grey,
              ),
              SizedBox(height: 12),
              Text(
                'Produk tidak ditemukan',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 13,
        mainAxisSpacing: 13,
        childAspectRatio: 0.61,
      ),
      itemBuilder: (context, index) {
        final product =
            Map<String, dynamic>.from(products[index]);

        final id = product['id'].toString();
        final isFavorite = favoriteIds.contains(id);
        final gambar = product['gambar']?.toString() ?? '';

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.045),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onTap: () => bukaDetail(product),
                        child: gambar.startsWith('http')
                            ? Image.network(
                                gambar,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Container(
                                    color: const Color(0xFFE7EEE8),
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      size: 45,
                                      color: hijau,
                                    ),
                                  );
                                },
                              )
                            : Container(
                                color: const Color(0xFFE7EEE8),
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 45,
                                  color: hijau,
                                ),
                              ),
                      ),
                      Positioned(
                        top: 9,
                        right: 9,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => toggleFavorite(id),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 9,
                        left: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            product['kategori']?.toString() ?? '',
                            style: const TextStyle(
                              fontSize: 10,
                              color: hijau,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product['nama']?.toString() ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF263B30),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Rp ${product['harga']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: hijau,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => editProduk(product),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blue,
                            size: 19,
                          ),
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            final productId = int.tryParse(id);
                            if (productId != null) {
                              hapusProduk(productId);
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // TAMPILAN UTAMA
  @override
  Widget build(BuildContext context) {
    final titles = [
      'ReWear',
      'Favorit',
      'Stock',
      'Profile',
    ];

    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: hijau),
      ),
      child: Scaffold(
        backgroundColor: latar,

        appBar: AppBar(
          backgroundColor: latar,
          elevation: 0,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: hijau,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                titles[currentIndex],
                style: const TextStyle(
                  color: Color(0xFF263B30),
                  fontWeight: FontWeight.bold,
                  fontSize: 21,
                ),
              ),
            ],
          ),
          actions: [
            if (currentIndex == 0 || currentIndex == 2)
              IconButton(
                onPressed: refreshProducts,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: hijau,
                ),
              ),
            const SizedBox(width: 5),
          ],
        ),

        body: IndexedStack(
          index: currentIndex,
          children: [
            buildHome(),
            buildFavorite(),
            const StockPage(),
            const ProfilePage(),
          ],
        ),

        floatingActionButton: currentIndex == 0
            ? FloatingActionButton(
                onPressed: tambahProduk,
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                elevation: 3,
                child: const Icon(Icons.add),
              )
            : null,

        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE3EDE5),
          selectedIndex: currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorit',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Stock',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
