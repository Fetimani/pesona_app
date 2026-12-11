import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/item_model.dart';
import '../services/api_service.dart';
import '../widgets/pesona_logo.dart';
import '../widgets/qris_code_box.dart';
import 'detail_page.dart';

class HomeListPage extends StatefulWidget {
  const HomeListPage({super.key});

  @override
  State<HomeListPage> createState() => _HomeListPageState();
}

class _HomeListPageState extends State<HomeListPage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<ApiItem> _allItems = [];
  List<ApiItem> _filteredItems = [];
  List<String> _categories = ['Semua'];
  String _selectedCategory = 'Semua';

  final Set<int> _wishlistIds = {};
  final List<ApiItem> _cartItems = [];
  final List<ApiItem> _historyItems = [];
  final List<OrderRecord> _orders = [];

  String _userName = 'Fetimani Tafonao';
  String _userEmail = 'fetimanitafonao4@gmail.com';
  String _userPhone = '085385805317';
  String _userAddress = 'Telang, Bangkalan, Jawa Timur';
  bool _isLoggedIn = true;

  int _selectedNavIndex = 0;
  bool _isLoading = true;
  bool _isGridView = true;
  String? _error;

  static const Color _primaryPlum = Color(0xFF2D142C);
  static const Color _accentRose = Color(0xFFE15B64);
  static const Color _softBlush = Color(0xFFF9ECEC);

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.removeListener(_applyFilters);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await _apiService.fetchItems();
      final uniqueCats = <String>{'Semua'};
      for (final item in items) {
        uniqueCats.add(item.formattedCategory);
      }

      setState(() {
        _allItems = items;
        _categories = uniqueCats.toList();
        _isLoading = false;
      });
      _applyFilters();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredItems = _allItems.where((item) {
        final matchesCategory = _selectedCategory == 'Semua' ||
            item.formattedCategory == _selectedCategory;
        final matchesQuery = query.isEmpty ||
            item.title.toLowerCase().contains(query) ||
            item.formattedCategory.toLowerCase().contains(query) ||
            item.brand.toLowerCase().contains(query);
        return matchesCategory && matchesQuery;
      }).toList();
    });
  }

  void _toggleWishlist(int id) {
    setState(() {
      if (_wishlistIds.contains(id)) {
        _wishlistIds.remove(id);
      } else {
        _wishlistIds.add(id);
      }
    });
  }

  void _addToCart(ApiItem item) {
    setState(() {
      _cartItems.add(item);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} masuk ke keranjang'),
        duration: const Duration(seconds: 1),
        backgroundColor: _primaryPlum,
      ),
    );
  }

  void _addOrder(OrderRecord order) {
    setState(() {
      _orders.insert(0, order);
    });
  }

  void _markOrderPaid(OrderRecord order) {
    setState(() {
      order.isPaid = true;
      order.paidAt = DateTime.now();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1F8A5B),
        duration: const Duration(seconds: 4),
        content: Text(
          'Pembayaran Berhasil! ✨ Terima kasih! Pembayaran via ${order.paymentTitle} sebesar ${ApiItem.formatRupiah(order.totalAmount)} telah kami terima.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: _buildBodyByTab(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedNavIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedNavIndex = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: _softBlush,
        height: 66,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: _accentRose),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: _accentRose),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded, color: _accentRose),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: _accentRose),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: _accentRose),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBodyByTab() {
    if (_selectedNavIndex == 1) {
      final topRated = [..._allItems]
        ..sort((a, b) => b.rating.compareTo(a.rating));
      return _buildSimpleListPage(
        title: 'Explore Pilihan Terbaik ✨',
        emptyText: 'Memuat rekomendasi...',
        items: topRated,
      );
    }
    if (_selectedNavIndex == 2) {
      final wishItems =
          _allItems.where((e) => _wishlistIds.contains(e.id)).toList();
      return _buildSimpleListPage(
        title: 'Wishlist Saya (${wishItems.length})',
        emptyText: 'Belum ada produk di Wishlist.',
        items: wishItems,
      );
    }
    if (_selectedNavIndex == 3) {
      return _buildOrdersAndHistoryTab();
    }
    if (_selectedNavIndex == 4) {
      return _buildUserProfileTab();
    }

    return Column(
      children: [
        _buildPremiumHeader(),
        _buildCategoryChips(),
        Expanded(child: _buildMainContent()),
      ],
    );
  }

  Widget _buildPremiumHeader() {
    final firstName = _isLoggedIn ? _userName.split(' ').first : 'Tamu';

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 14,
        left: 20,
        right: 20,
        bottom: 20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_primaryPlum, Color(0xFF4A1942)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PesonaLotusLogo(size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pesona',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      'Halo $firstName, Temukan Pesonamu ✨',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE6C8D0),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Muat Ulang Data',
                onPressed: _loadData,
                icon: const Icon(Icons.notifications_none_rounded,
                    color: Colors.white),
              ),
              Stack(
                children: [
                  IconButton(
                    tooltip: 'Keranjang Belanja',
                    onPressed: _showCartDialog,
                    icon: const Icon(Icons.shopping_cart_outlined,
                        color: Colors.white),
                  ),
                  if (_cartItems.isNotEmpty)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: _accentRose,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${_cartItems.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.18)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari produk kecantikan, parfum, dll...',
                      hintStyle: const TextStyle(
                        color: Color(0xFFD4B5BE),
                        fontSize: 13.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFFE6C8D0),
                        size: 20,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                                size: 18,
                              ),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => setState(() => _isGridView = !_isGridView),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _accentRose,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _isGridView ? Icons.tune_rounded : Icons.grid_view_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (_) {
              setState(() => _selectedCategory = category);
              _applyFilters();
            },
            selectedColor: _accentRose,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : _primaryPlum,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 12.5,
            ),
            side: BorderSide(
              color: isSelected ? _accentRose : const Color(0xFFEADADA),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }

  Widget _buildMainContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: _accentRose),
            SizedBox(height: 12),
            Text(
              'Memuat katalog Pesona...',
              style: TextStyle(color: _primaryPlum, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 52, color: _accentRose),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat data dari server.\n$_error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: _primaryPlum),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadData,
                style: FilledButton.styleFrom(backgroundColor: _accentRose),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            const Text(
              'Produk tidak ditemukan.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _primaryPlum,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Coba kata kunci atau kategori lain.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    if (_isGridView) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.67,
        ),
        itemCount: _filteredItems.length,
        itemBuilder: (context, index) => _buildGridCard(_filteredItems[index]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
      itemCount: _filteredItems.length,
      itemBuilder: (context, index) => _buildListCard(_filteredItems[index]),
    );
  }

  Widget _buildGridCard(ApiItem item) {
    final isWishlisted = _wishlistIds.contains(item.id);
    return GestureDetector(
      onTap: () => _openDetail(item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1E4E4)),
          boxShadow: [
            BoxShadow(
              color: _primaryPlum.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _softBlush,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        item.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.spa_outlined,
                          size: 40,
                          color: _accentRose,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: GestureDetector(
                      onTap: () => _toggleWishlist(item.id),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color:
                              isWishlisted ? _accentRose : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: _primaryPlum,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 15, color: Color(0xFFF5A623)),
                      const SizedBox(width: 3),
                      Text(
                        '${item.rating.toStringAsFixed(1)} (${item.reviewsCount})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: _softBlush,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.formattedCategory,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _accentRose,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          item.formattedPriceIdr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: _accentRose,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F7EF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Stok: ${item.stock}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F8A5B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(ApiItem item) {
    return GestureDetector(
      onTap: () => _openDetail(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF1E4E4)),
        ),
        child: Row(
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: _softBlush,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Image.network(
                item.imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.spa_outlined, color: _accentRose),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _primaryPlum,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.formattedCategory} • ⭐ ${item.rating.toStringAsFixed(1)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.formattedPriceIdr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _accentRose,
                        ),
                      ),
                      Text(
                        'Stok: ${item.stock}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F8A5B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleListPage({
    required String title,
    required String emptyText,
    required List<ApiItem> items,
  }) {
    return Column(
      children: [
        AppBar(title: Text(title)),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(emptyText))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, i) => _buildListCard(items[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildOrdersAndHistoryTab() {
    return Column(
      children: [
        AppBar(title: const Text('Pesanan & Riwayat')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Daftar Transaksi (${_orders.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _primaryPlum,
                ),
              ),
              const SizedBox(height: 10),
              if (_orders.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF0E4E4)),
                  ),
                  child: const Text(
                    'Belum ada transaksi. Pilih produk lalu tekan "Beli Sekarang" untuk bertransaksi via BRI VA, BNI VA, BCA VA, atau QRIS.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._orders.map((o) {
                  final isQris = o.paymentMethod == 'QRIS';
                  final bankSlug = o.paymentMethod.toLowerCase();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF0E4E4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${o.orderId} • ${isQris ? "QRIS" : "${o.paymentMethod} VA"}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _primaryPlum,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: o.isPaid
                                    ? const Color(0xFFE7F7EF)
                                    : const Color(0xFFFFF4E5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                o.isPaid
                                    ? 'Lunas • Terverifikasi'
                                    : 'Menunggu Pembayaran',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: o.isPaid
                                      ? const Color(0xFF1F8A5B)
                                      : const Color(0xFFB26A00),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${o.item.title} (${o.quantity} unit)',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        if (isQris) ...[
                          Row(
                            children: [
                              Text(
                                'Ref: ${o.paymentCode}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[700]),
                              ),
                              const SizedBox(width: 8),
                              if (!o.isPaid)
                                InkWell(
                                  onTap: () => _showQrisDialog(o),
                                  child: const Text(
                                    'Lihat Kode QR',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: _accentRose,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ] else ...[
                          Row(
                            children: [
                              SelectableText(
                                'Kode VA: ${o.paymentCode}',
                                style: TextStyle(
                                    fontSize: 12.5, color: Colors.grey[700]),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.copy_rounded,
                                    size: 16, color: _accentRose),
                                onPressed: () {
                                  Clipboard.setData(
                                      ClipboardData(text: o.paymentCode));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Kode VA disalin!'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          if (!o.isPaid)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: SelectableText(
                                'https://simulator.finpay.id/va/$bankSlug',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF1565C0),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ApiItem.formatRupiah(o.totalAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: _accentRose,
                                fontSize: 15,
                              ),
                            ),
                            if (!o.isPaid)
                              FilledButton(
                                onPressed: () => _markOrderPaid(o),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF1F8A5B),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                ),
                                child: const Text('Konfirmasi Sudah Bayar',
                                    style: TextStyle(fontSize: 11.5)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              const Divider(height: 28),
              Text(
                'Terakhir Dilihat (${_historyItems.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _primaryPlum,
                ),
              ),
              const SizedBox(height: 8),
              if (_historyItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Belum ada riwayat produk yang dibuka.'),
                )
              else
                ..._historyItems.map((e) => _buildListCard(e)),
            ],
          ),
        ),
      ],
    );
  }

  void _showQrisDialog(OrderRecord order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Scan QRIS Pembayaran',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: _primaryPlum,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrisCodeBox(referenceCode: order.paymentCode),
            const SizedBox(height: 10),
            Text(
              'Total: ${ApiItem.formatRupiah(order.totalAmount)}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: _accentRose,
                fontSize: 15,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _markOrderPaid(order);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1F8A5B),
            ),
            child: const Text('Konfirmasi Sudah Bayar'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfileTab() {
    return Column(
      children: [
        AppBar(
          title: const Text('Profil Akun'),
          actions: [
            if (_isLoggedIn)
              IconButton(
                tooltip: 'Edit Profil',
                onPressed: () => _showAccountFormDialog(isRegister: false),
                icon: const Icon(Icons.edit_outlined),
              ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: _isLoggedIn ? _buildLoggedInProfile() : _buildGuestAuthCard(),
          ),
        ),
      ],
    );
  }

  Widget _buildLoggedInProfile() {
    final paidCount = _orders.where((o) => o.isPaid).length;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_primaryPlum, Color(0xFF4A1942)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              const PesonaLotusLogo(size: 58),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _userEmail,
                      style: const TextStyle(
                        color: Color(0xFFE6C8D0),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _accentRose.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Pesona Beauty Member ✨',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildStatBox('Wishlist', '${_wishlistIds.length}'),
            const SizedBox(width: 10),
            _buildStatBox('Keranjang', '${_cartItems.length}'),
            const SizedBox(width: 10),
            _buildStatBox('Lunas', '$paidCount'),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF0E4E4)),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.phone_outlined, color: _accentRose),
                title: const Text('Nomor Telepon (Basis Kode VA)',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                subtitle: Text(_userPhone,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: _primaryPlum)),
              ),
              const Divider(height: 1),
              ListTile(
                leading:
                    const Icon(Icons.location_on_outlined, color: _accentRose),
                title: const Text('Alamat Pengiriman',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                subtitle: Text(_userAddress,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: _primaryPlum)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showAccountFormDialog(isRegister: true),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _primaryPlum,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: const Text('Daftar Akun Baru'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => setState(() => _isLoggedIn = false),
                style: FilledButton.styleFrom(
                  backgroundColor: _accentRose,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Keluar'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGuestAuthCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0E4E4)),
      ),
      child: Column(
        children: [
          const PesonaLotusLogo(size: 68),
          const SizedBox(height: 14),
          const Text(
            'Selamat Datang di Pesona',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _primaryPlum,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Masuk atau daftar akun untuk menyimpan wishlist, alamat pengiriman, dan riwayat pembayaranmu.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _showAccountFormDialog(isRegister: true),
              style: FilledButton.styleFrom(
                backgroundColor: _accentRose,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Daftar Akun Baru',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => setState(() => _isLoggedIn = true),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primaryPlum,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Masuk dengan Akun Tersimpan'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0E4E4)),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _accentRose,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountFormDialog({required bool isRegister}) {
    final nameCtrl = TextEditingController(text: isRegister ? '' : _userName);
    final emailCtrl =
        TextEditingController(text: isRegister ? '' : _userEmail);
    final phoneCtrl =
        TextEditingController(text: isRegister ? '' : _userPhone);
    final addrCtrl =
        TextEditingController(text: isRegister ? '' : _userAddress);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isRegister ? 'Daftar Akun Pesona' : 'Edit Profil Pengguna'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. Telepon'),
              ),
              TextField(
                controller: addrCtrl,
                decoration:
                    const InputDecoration(labelText: 'Alamat Pengiriman'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                if (nameCtrl.text.trim().isNotEmpty) {
                  _userName = nameCtrl.text.trim();
                }
                if (emailCtrl.text.trim().isNotEmpty) {
                  _userEmail = emailCtrl.text.trim();
                }
                if (phoneCtrl.text.trim().isNotEmpty) {
                  _userPhone = phoneCtrl.text.trim();
                }
                if (addrCtrl.text.trim().isNotEmpty) {
                  _userAddress = addrCtrl.text.trim();
                }
                _isLoggedIn = true;
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isRegister
                      ? 'Akun berhasil didaftarkan!'
                      : 'Profil berhasil diperbarui!'),
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: _accentRose),
            child: Text(isRegister ? 'Daftar' : 'Simpan'),
          ),
        ],
      ),
    );
  }

  void _showCartDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Keranjang (${_cartItems.length})'),
        content: _cartItems.isEmpty
            ? const Text('Keranjang belanja masih kosong.')
            : SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _cartItems
                      .map((e) => ListTile(
                            dense: true,
                            title: Text(e.title, maxLines: 1),
                            trailing: Text(e.formattedPriceIdr),
                          ))
                      .toList(),
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _openDetail(ApiItem item) {
    setState(() {
      _historyItems.removeWhere((e) => e.id == item.id);
      _historyItems.insert(0, item);
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          item: item,
          isWishlisted: _wishlistIds.contains(item.id),
          userPhone: _userPhone,
          userAddress: _userAddress,
          onToggleWishlist: () => _toggleWishlist(item.id),
          onAddToCart: () => _addToCart(item),
          onOrderCreated: _addOrder,
          onOrderPaid: _markOrderPaid,
        ),
      ),
    );
  }
}
