import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/item_model.dart';
import '../widgets/qris_code_box.dart';

class DetailPage extends StatefulWidget {
  final ApiItem item;
  final bool isWishlisted;
  final String userPhone;
  final String userAddress;
  final VoidCallback onToggleWishlist;
  final VoidCallback onAddToCart;
  final void Function(OrderRecord newOrder) onOrderCreated;
  final void Function(OrderRecord paidOrder) onOrderPaid;

  const DetailPage({
    super.key,
    required this.item,
    required this.isWishlisted,
    required this.userPhone,
    required this.userAddress,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.onOrderCreated,
    required this.onOrderPaid,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int _currentImageIndex = 0;
  late bool _isFavorite;
  int _quantity = 1;
  String _selectedMethod = 'BRI'; // BRI, BNI, BCA, QRIS

  static const Color _primaryPlum = Color(0xFF2D142C);
  static const Color _accentRose = Color(0xFFE15B64);
  static const Color _softBlush = Color(0xFFF9ECEC);

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isWishlisted;
  }

  String _generatePaymentCode(String method) {
    final digitsOnly = widget.userPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final randomPart = (100000 + Random().nextInt(899999)).toString();
    final combined = '$digitsOnly$randomPart'.padRight(12, '0').substring(0, 12);

    if (method == 'QRIS') {
      return 'QRIS-$combined';
    }
    final prefix = switch (method) {
      'BRI' => '0211',
      'BNI' => '0212',
      _ => '0213', // BCA
    };
    return '$prefix$combined';
  }

  String _methodFullTitle(String method) {
    return switch (method) {
      'BRI' => 'BRI Virtual Account',
      'BNI' => 'BNI Virtual Account',
      'BCA' => 'BCA Virtual Account',
      _ => 'QRIS (Semua E-Wallet & M-Banking)',
    };
  }

  void _openCheckoutSheet() {
    final item = widget.item;
    final addressCtrl = TextEditingController(text: widget.userAddress);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final subtotal = item.priceIdr * _quantity;
            const shippingFee = 15000;
            final total = subtotal + shippingFee;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Checkout Pembayaran',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _primaryPlum,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF6F5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFF0E4E4)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              item.imageUrl,
                              width: 54,
                              height: 54,
                              fit: BoxFit.contain,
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
                                    fontWeight: FontWeight.bold,
                                    color: _primaryPlum,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.formattedPriceIdr,
                                  style: const TextStyle(
                                    color: _accentRose,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: _quantity > 1
                                    ? () => setModalState(() => _quantity--)
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline,
                                    size: 20),
                              ),
                              Text(
                                '$_quantity',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                onPressed: _quantity < item.stock
                                    ? () => setModalState(() => _quantity++)
                                    : null,
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 20),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Alamat Pengiriman',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: _primaryPlum,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: addressCtrl,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.location_on_outlined,
                            color: _accentRose, size: 20),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Metode Pembayaran (Virtual Account & QRIS)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: _primaryPlum,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 3.3,
                      children: [
                        _buildMethodTile(
                          code: 'BRI',
                          label: 'BRI VA',
                          icon: Icons.account_balance_outlined,
                          setModalState: setModalState,
                        ),
                        _buildMethodTile(
                          code: 'BNI',
                          label: 'BNI VA',
                          icon: Icons.account_balance_outlined,
                          setModalState: setModalState,
                        ),
                        _buildMethodTile(
                          code: 'BCA',
                          label: 'BCA VA',
                          icon: Icons.account_balance_outlined,
                          setModalState: setModalState,
                        ),
                        _buildMethodTile(
                          code: 'QRIS',
                          label: 'QRIS Instan',
                          icon: Icons.qr_code_scanner_rounded,
                          setModalState: setModalState,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal Produk'),
                        Text(ApiItem.formatRupiah(subtotal)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Ongkos Kirim'),
                        Text(ApiItem.formatRupiah(shippingFee)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Tagihan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: _primaryPlum,
                          ),
                        ),
                        Text(
                          ApiItem.formatRupiah(total),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: _accentRose,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          final payCode = _generatePaymentCode(_selectedMethod);
                          final newOrder = OrderRecord(
                            orderId:
                                'PSN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                            item: item,
                            quantity: _quantity,
                            totalAmount: total,
                            paymentMethod: _selectedMethod,
                            paymentTitle: _methodFullTitle(_selectedMethod),
                            paymentCode: payCode,
                            shippingAddress: addressCtrl.text.trim().isNotEmpty
                                ? addressCtrl.text.trim()
                                : widget.userAddress,
                            createdAt: DateTime.now(),
                            isPaid: false,
                          );
                          widget.onOrderCreated(newOrder);
                          Navigator.pop(ctx);
                          _showPaymentInstructionDialog(newOrder);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _accentRose,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: Icon(_selectedMethod == 'QRIS'
                            ? Icons.qr_code_2_rounded
                            : Icons.receipt_long_rounded),
                        label: Text(
                          _selectedMethod == 'QRIS'
                              ? 'Tampilkan Kode QRIS'
                              : 'Buat Kode Pembayaran VA',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMethodTile({
    required String code,
    required String label,
    required IconData icon,
    required void Function(VoidCallback) setModalState,
  }) {
    final active = _selectedMethod == code;
    return InkWell(
      onTap: () => setModalState(() => _selectedMethod = code),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? _accentRose : const Color(0xFFFAF6F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? _accentRose : const Color(0xFFE5D4D4),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: active ? Colors.white : _primaryPlum),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : _primaryPlum,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentInstructionDialog(OrderRecord order) {
    final isQris = order.paymentMethod == 'QRIS';
    final bankSlug = order.paymentMethod.toLowerCase();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            Icon(
              isQris ? Icons.qr_code_scanner_rounded : Icons.payments_outlined,
              color: _accentRose,
              size: 26,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isQris ? 'Pembayaran QRIS' : 'Menunggu Pembayaran VA',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _primaryPlum,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Metode: ${order.paymentTitle}',
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Total Tagihan: ${ApiItem.formatRupiah(order.totalAmount)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: _accentRose,
                  fontSize: 14.5,
                ),
              ),
              const SizedBox(height: 14),
              if (isQris) ...[
                Center(
                  child: QrisCodeBox(referenceCode: order.paymentCode),
                ),
                const SizedBox(height: 12),
                Text(
                  'Scan kode QRIS di atas melalui aplikasi DANA, OVO, GoPay, ShopeePay, atau Mobile Banking, lalu tekan tombol konfirmasi setelah selesai membayar.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _softBlush,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF0D4D6)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nomor Virtual Account:',
                              style: TextStyle(
                                  fontSize: 11, color: Colors.black54),
                            ),
                            const SizedBox(height: 3),
                            SelectableText(
                              order.paymentCode,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: _primaryPlum,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: order.paymentCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kode VA berhasil disalin!'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _accentRose,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label:
                            const Text('Salin', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAF6F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5D4D4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Link Pembayaran Simulator:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _primaryPlum,
                        ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        'https://simulator.finpay.id/va/$bankSlug',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Salin kode VA di atas dan tempel pada situs simulator pembayaran di atas, lalu tekan Konfirmasi Sudah Bayar.',
                        style: TextStyle(fontSize: 11.5, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dCtx);
              Navigator.pop(context);
            },
            child: const Text('Nanti Saja'),
          ),
          FilledButton.icon(
            onPressed: () {
              widget.onOrderPaid(order);
              Navigator.pop(dCtx);
              _showPaidSuccessGaya1(order);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1F8A5B),
            ),
            icon: const Icon(Icons.check_circle_rounded, size: 18),
            label: const Text('Konfirmasi Sudah Bayar'),
          ),
        ],
      ),
    );
  }

  void _showPaidSuccessGaya1(OrderRecord order) {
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

    showDialog(
      context: context,
      builder: (sCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.verified_rounded, color: Color(0xFF1F8A5B), size: 28),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pembayaran Berhasil! ✨',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _primaryPlum,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terima kasih! Pembayaran via ${order.paymentTitle} sebesar ${ApiItem.formatRupiah(order.totalAmount)} telah kami terima. Pesananmu sedang disiapkan.',
              style: const TextStyle(height: 1.45, fontSize: 13.5),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F7EF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Lunas • Terverifikasi Otomatis (${order.paymentCode})',
                style: const TextStyle(
                  color: Color(0xFF1F8A5B),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(sCtx);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: _accentRose),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final gallery =
        item.images.isNotEmpty ? item.images : <String>[item.imageUrl];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _primaryPlum,
        elevation: 0,
        title: const Text(
          'Detail Produk',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryPlum,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              widget.onToggleWishlist();
            },
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _accentRose,
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Tautan "${item.title}" disalin'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            icon: const Icon(Icons.share_outlined, color: _primaryPlum),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 280,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFBEAEA), Color(0xFFF4D9DB)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  PageView.builder(
                    itemCount: gallery.length,
                    onPageChanged: (index) {
                      setState(() => _currentImageIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Image.network(
                          gallery[index],
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.spa_outlined,
                            size: 64,
                            color: _accentRose,
                          ),
                        ),
                      );
                    },
                  ),
                  if (gallery.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(gallery.length, (index) {
                          final active = index == _currentImageIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? _primaryPlum
                                  : _primaryPlum.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _softBlush,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.formattedCategory} • ${item.brand}',
                      style: const TextStyle(
                        color: _accentRose,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _primaryPlum,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFF5A623), size: 20),
                      const SizedBox(width: 4),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _primaryPlum,
                        ),
                      ),
                      Text(
                        ' (${item.reviewsCount} Ulasan)',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1F8A5B),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${item.stock} Unit Tersedia',
                        style: const TextStyle(
                          color: Color(0xFF1F8A5B),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    item.formattedPriceIdr,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: _accentRose,
                    ),
                  ),
                  const Divider(height: 30, color: Color(0xFFF0E4E4)),
                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _primaryPlum,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: Colors.grey.shade800,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child:
                            _buildSpecCard('Volume / Berat', '${item.weight} g'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSpecCard('Formula', item.warrantyInfo),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSpecCard('Pengiriman', item.shippingInfo),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child:
                            _buildSpecCard('Kategori', item.formattedCategory),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: widget.onAddToCart,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accentRose,
                  side: const BorderSide(color: _accentRose, width: 1.4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.shopping_bag_outlined, size: 19),
                label: const Text(
                  'Tambah ke Keranjang',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _openCheckoutSheet,
                style: FilledButton.styleFrom(
                  backgroundColor: _accentRose,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                label: const Text(
                  'Beli Sekarang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF6F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0E4E4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: _primaryPlum,
            ),
          ),
        ],
      ),
    );
  }
}
