import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/rental_provider.dart';
import '../../providers/playstation_provider.dart';
import '../../providers/game_provider.dart';
import '../../models/rental_model.dart';
import '../../models/playstation_model.dart';
import '../../models/rental_package_model.dart';
import '../../core/api_client.dart';
import '../auth/login_screen.dart';
import '../customer/rental_detail_screen.dart';

class CashierDashboard extends StatefulWidget {
  const CashierDashboard({super.key});

  @override
  State<CashierDashboard> createState() => _CashierDashboardState();
}

class _CashierDashboardState extends State<CashierDashboard> {
  final _fineController = TextEditingController(text: '0');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RentalProvider>().fetchRentals();
    });
  }

  @override
  void dispose() {
    _fineController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showReturnDialog(RentalModel rental) async {
    _fineController.text = '0';

    // Calculate late fee preview
    final now = DateTime.now();
    final expectedReturn = DateTime.parse(rental.returnDate);
    int lateHours = 0;
    double calculatedLateFine = 0.00;

    if (now.isAfter(expectedReturn)) {
      lateHours = now.difference(expectedReturn).inHours;
      if (now.difference(expectedReturn).inMinutes % 60 > 0) {
        lateHours += 1;
      }
      calculatedLateFine = lateHours * 5000.00; // Rp 5,000 / hour late fee
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Kembalikan PlayStation'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Transaksi: ${rental.transactionNumber}'),
              Text(
                'Console: ${rental.playstation?.name ?? "-"} (${rental.playstation?.number ?? "-"})',
              ),
              const SizedBox(height: 12),
              Text('Batas Kembali: ${rental.returnDate}'),
              Text('Waktu Sekarang: ${now.toString().substring(0, 19)}'),
              if (lateHours > 0) ...[
                const SizedBox(height: 8),
                Text(
                  'Keterlambatan: $lateHours Jam',
                  style: const TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Denda Keterlambatan: Rp ${calculatedLateFine.toInt()}',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _fineController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Denda Tambahan Lain (Rp) - Opsional',
                  prefixIcon: Icon(Icons.money_off_csred_outlined),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final customFine =
                    double.tryParse(_fineController.text) ?? 0.00;
                final success = await context.read<RentalProvider>().returnPS(
                  rental.id,
                  customFine,
                );
                if (success && context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('PlayStation berhasil dikembalikan.'),
                    ),
                  );
                }
              },
              child: const Text('Konfirmasi'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rentalProvider = Provider.of<RentalProvider>(context);
    final user = context.watch<AuthProvider>().currentUser;

    final rentalsToday = rentalProvider.rentals.length;
    final ongoingRentals = rentalProvider.rentals
        .where((r) => r.isOngoing)
        .length;
    final pendingRentals = rentalProvider.rentals
        .where((r) => r.isPending || r.isProcessed)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Kasir'),
        actions: [
          IconButton(
            onPressed: () => _handleLogout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => rentalProvider.fetchRentals(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Text(
                'Selamat Bekerja, ${user?.name ?? "Kasir"}!',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // Summary Stats Rows
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Aktif Main',
                      '$ongoingRentals',
                      Colors.greenAccent,
                      Icons.play_circle_fill,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Booking Antrean',
                      '$pendingRentals',
                      Colors.orangeAccent,
                      Icons.pending_actions,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      'Total Sewa Hari Ini',
                      '$rentalsToday',
                      Colors.blueAccent,
                      Icons.receipt,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Daftar Transaksi Sewa',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to console choice page to create walk-in transaction
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const CashierSelectPlaystationScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Buat Transaksi'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Rentals list
              rentalProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : rentalProvider.rentals.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          'Tidak ada transaksi hari ini.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: rentalProvider.rentals.length,
                      itemBuilder: (context, index) {
                        final rental = rentalProvider.rentals[index];

                        Color statusColor;
                        switch (rental.status) {
                          case 'completed':
                            statusColor = Colors.greenAccent;
                            break;
                          case 'ongoing':
                            statusColor = Colors.lightBlueAccent;
                            break;
                          case 'cancelled':
                            statusColor = Colors.redAccent;
                            break;
                          default:
                            statusColor = Colors.orangeAccent;
                        }

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                ListTile(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            RentalDetailScreen(rental: rental),
                                      ),
                                    );
                                  },
                                  title: Text(
                                    '${rental.transactionNumber} (${rental.customer?.name ?? "Guest"})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${rental.playstation?.name ?? "PS4"} • ${rental.rentDuration} Jam\nSewa: ${rental.rentDate}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Rp ${rental.totalPrice.toInt()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        rental.status.toUpperCase(),
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (rental.isPending ||
                                        rental.isProcessed) ...[
                                      OutlinedButton(
                                        onPressed: () async {
                                          await rentalProvider.cancel(
                                            rental.id,
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.redAccent,
                                        ),
                                        child: const Text('Batal'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () async {
                                          final success = await rentalProvider
                                              .process(rental.id);
                                          if (success && context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Rental berhasil dimulai.',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        child: const Text('Proses Main'),
                                      ),
                                    ],
                                    if (rental.isOngoing) ...[
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                        ),
                                        onPressed: () =>
                                            _showReturnDialog(rental),
                                        icon: const Icon(Icons.check),
                                        label: const Text('Kembalikan PS'),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------- SELECT PLAYSTATION FOR WALK-IN RENTALS ----------------------
class CashierSelectPlaystationScreen extends StatefulWidget {
  const CashierSelectPlaystationScreen({super.key});

  @override
  State<CashierSelectPlaystationScreen> createState() =>
      _CashierSelectPlaystationScreenState();
}

class _CashierSelectPlaystationScreenState
    extends State<CashierSelectPlaystationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlaystationProvider>().fetchPlaystations(
        status: 'available',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final psProvider = Provider.of<PlaystationProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih PlayStation')),
      body: psProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : psProvider.playstations.isEmpty
          ? const Center(
              child: Text(
                'Semua PlayStation sedang disewa.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: psProvider.playstations.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final ps = psProvider.playstations[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.gamepad,
                      color: Colors.blueAccent,
                    ),
                    title: Text(ps.name),
                    subtitle: Text(
                      'No: ${ps.number} • Tipe: ${ps.type} • Tarif: Rp ${ps.pricePerHour.toInt()}/jam',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      // Cashier processes walk-in booking directly
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CashierCreateRentalForm(playstation: ps),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// ---------------------- CASHIER CREATE WALK-IN RENTAL FORM ----------------------
class CashierCreateRentalForm extends StatefulWidget {
  final PlaystationModel playstation;

  const CashierCreateRentalForm({super.key, required this.playstation});

  @override
  State<CashierCreateRentalForm> createState() =>
      _CashierCreateRentalFormState();
}

class _CashierCreateRentalFormState extends State<CashierCreateRentalForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _hoursController = TextEditingController(text: '1');
  int? _selectedPackageId;
  final List<int> _selectedGameIds = [];
  String _paymentMethod = 'cash';
  String _paymentStatus = 'paid'; // Cashier bookings default paid/dp
  double _totalPrice = 0.00;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RentalProvider>().fetchPackages();
      context.read<GameProvider>().fetchGames(status: 'active');
      // Set dummy customer email or handle input
    });
    _calculatePrice();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _calculatePrice() {
    double basePrice = 0.00;
    int duration = 0;
    final rentalProvider = context.read<RentalProvider>();

    if (_selectedPackageId != null) {
      final pkg = rentalProvider.packages.firstWhere(
        (p) => p.id == _selectedPackageId,
      );
      duration = pkg.durationHours;
      basePrice = pkg.price;
    } else {
      duration = int.tryParse(_hoursController.text) ?? 1;
      basePrice = widget.playstation.pricePerHour * duration;
    }

    double gamesPrice = 0.00;
    final gameProvider = context.read<GameProvider>();
    for (var id in _selectedGameIds) {
      final game = gameProvider.games.firstWhere((g) => g.id == id);
      gamesPrice += game.additionalPrice;
    }

    setState(() {
      _totalPrice = basePrice + gamesPrice;
    });
  }

  Future<void> _submitWalkIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      // Find customer ID by email first
      final apiClient = ApiClient();
      final userResponse = await apiClient.dio.get('/users?role=customer');
      final list = userResponse.data['data'] as List;

      final customer = list.firstWhere(
        (u) =>
            u['email'].toString().toLowerCase() ==
            _emailController.text.trim().toLowerCase(),
        orElse: () => null,
      );

      if (!mounted) return;

      if (customer == null) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Email Tidak Ditemukan'),
            content: const Text(
              'Email pelanggan belum terdaftar. Silakan daftarkan pelanggan terlebih dahulu.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
        setState(() => _isSaving = false);
        return;
      }

      final rentalProvider = context.read<RentalProvider>();
      int duration = 0;
      if (_selectedPackageId != null) {
        final pkg = rentalProvider.packages.firstWhere(
          (p) => p.id == _selectedPackageId,
        );
        duration = pkg.durationHours;
      } else {
        duration = int.tryParse(_hoursController.text) ?? 1;
      }

      final bookingData = {
        'customer_id': customer['id'],
        'playstation_id': widget.playstation.id,
        'rental_package_id': _selectedPackageId,
        'rent_duration': duration,
        'rent_date': DateTime.now().toString().substring(0, 19),
        'game_ids': _selectedGameIds,
        'payment_method': _paymentMethod,
        'payment_status': _paymentStatus,
        'amount_paid': _paymentStatus == 'paid'
            ? _totalPrice
            : (_paymentStatus == 'dp' ? _totalPrice * 0.3 : 0.00),
        'status': 'ongoing', // Starts immediately!
      };

      final success = await rentalProvider.bookRental(bookingData);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi walk-in sewa berhasil dimulai!'),
          ),
        );
        // Clean history stack back to cashier dashboard
        Navigator.of(context).pop();
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              rentalProvider.errorMessage ?? 'Gagal membuat transaksi.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghubungkan ke server.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rentalProvider = Provider.of<RentalProvider>(context);
    final gameProvider = Provider.of<GameProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Transaksi Kasir')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PlayStation: ${widget.playstation.name} (${widget.playstation.number})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),

              // Customer Email Field
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Pelanggan Terdaftar',
                  prefixIcon: Icon(Icons.email_outlined),
                  hintText: 'customer@rental.com',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email pelanggan wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Duration
              TextDropdown(
                selectedPackageId: _selectedPackageId,
                packages: rentalProvider.packages,
                onChanged: (val) {
                  setState(() => _selectedPackageId = val);
                  _calculatePrice();
                },
              ),

              if (_selectedPackageId == null) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hoursController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Durasi (Jam)'),
                  onChanged: (_) => _calculatePrice(),
                ),
              ],
              const SizedBox(height: 20),

              // Game Choices
              const Text(
                'Pilih Game (Opsional)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: gameProvider.games.map((g) {
                    return CheckboxListTile(
                      title: Text(g.name),
                      value: _selectedGameIds.contains(g.id),
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedGameIds.add(g.id);
                          } else {
                            _selectedGameIds.remove(g.id);
                          }
                        });
                        _calculatePrice();
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Payments
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Metode Pembayaran',
                ),
                items: const [
                  DropdownMenuItem(value: 'cash', child: Text('CASH / TUNAI')),
                  DropdownMenuItem(value: 'transfer', child: Text('TRANSFER')),
                  DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                ],
                onChanged: (val) => setState(() => _paymentMethod = val!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _paymentStatus,
                decoration: const InputDecoration(labelText: 'Status Bayar'),
                items: const [
                  DropdownMenuItem(value: 'paid', child: Text('Lunas')),
                  DropdownMenuItem(
                    value: 'dp',
                    child: Text('DP (Uang Muka 30%)'),
                  ),
                ],
                onChanged: (val) => setState(() => _paymentStatus = val!),
              ),
              const SizedBox(height: 32),

              Card(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Harga:'),
                          Text(
                            'Rp ${_totalPrice.toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _isSaving
                          ? const CircularProgressIndicator()
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _submitWalkIn,
                                child: const Text('MULAI TRANSAKSI SEWA'),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TextDropdown extends StatelessWidget {
  final int? selectedPackageId;
  final List<RentalPackageModel> packages;
  final ValueChanged<int?> onChanged;

  const TextDropdown({
    super.key,
    required this.selectedPackageId,
    required this.packages,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int?>(
      initialValue: selectedPackageId,
      decoration: const InputDecoration(labelText: 'Pilih Paket'),
      items: [
        const DropdownMenuItem(value: null, child: Text('Jam-jaman (Kustom)')),
        ...packages.map(
          (RentalPackageModel pkg) => DropdownMenuItem(
            value: pkg.id,
            child: Text(
              '${pkg.name} (${pkg.durationHours} Jam) - Rp ${pkg.price.toInt()}',
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
