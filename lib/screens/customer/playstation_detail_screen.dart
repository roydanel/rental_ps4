import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/playstation_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/rental_provider.dart';

class PlaystationDetailScreen extends StatefulWidget {
  final PlaystationModel playstation;

  const PlaystationDetailScreen({super.key, required this.playstation});

  @override
  State<PlaystationDetailScreen> createState() =>
      _PlaystationDetailScreenState();
}

class _PlaystationDetailScreenState extends State<PlaystationDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hoursController = TextEditingController(text: '1');
  int? _selectedPackageId;
  final List<int> _selectedGameIds = [];
  String _paymentMethod = 'cash'; // cash, transfer, qris
  String _paymentStatus = 'unpaid'; // unpaid, dp, paid

  double _totalPrice = 0.00;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RentalProvider>().fetchPackages();
    });
    _calculatePrice();
  }

  @override
  void dispose() {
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

    // Add selected games price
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

  Future<void> _submitBooking() async {
    final authProvider = context.read<AuthProvider>();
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
      'customer_id': authProvider.currentUser!.id,
      'playstation_id': widget.playstation.id,
      'rental_package_id': _selectedPackageId,
      'rent_duration': duration,
      'rent_date': DateTime.now().toString().substring(
        0,
        19,
      ), // YYYY-MM-DD HH:MM:SS
      'game_ids': _selectedGameIds,
      'payment_method': _paymentMethod,
      'payment_status': _paymentStatus,
      'amount_paid': _paymentStatus == 'paid'
          ? _totalPrice
          : (_paymentStatus == 'dp' ? _totalPrice * 0.3 : 0.00),
    };

    final success = await rentalProvider.bookRental(bookingData);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking rental berhasil dibuat!')),
      );
      Navigator.of(context).pop(); // Back to dashboard
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Gagal Booking'),
          content: Text(
            rentalProvider.errorMessage ?? 'Terjadi kesalahan sistem.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rentalProvider = Provider.of<RentalProvider>(context);
    final gameProvider = Provider.of<GameProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.playstation.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Console Details Header
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.gamepad,
                          size: 48,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.playstation.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'No. Konsol: ${widget.playstation.number}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            Text(
                              'Tipe: ${widget.playstation.type} • Kondisi: ${widget.playstation.condition}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Harga: Rp ${widget.playstation.pricePerHour.toInt()}/jam',
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Duration Type Choices
              Text(
                'Pilih Paket atau Durasi Jam',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),

              // Packages List
              rentalProvider.packages.isEmpty
                  ? const CircularProgressIndicator()
                  : DropdownButtonFormField<int?>(
                      initialValue: _selectedPackageId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Paket Pilihan',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Jam-Jaman (Kustom Jam)'),
                        ),
                        ...rentalProvider.packages.map((pkg) {
                          return DropdownMenuItem<int?>(
                            value: pkg.id,
                            child: Text(
                              '${pkg.name} (${pkg.durationHours} Jam) - Rp ${pkg.price.toInt()}',
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedPackageId = val;
                        });
                        _calculatePrice();
                      },
                    ),

              // Custom Hours Input if no package
              if (_selectedPackageId == null) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hoursController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Durasi Main (Jam)',
                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                  onChanged: (_) => _calculatePrice(),
                  validator: (value) {
                    if (_selectedPackageId == null) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Durasi wajib ditentukan.';
                      }
                      final hrs = int.tryParse(value);
                      if (hrs == null || hrs < 1) {
                        return 'Durasi minimal 1 jam.';
                      }
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 24),

              // Game Choices
              Text(
                'Pilih Game yang Dimainkan (Opsional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              gameProvider.isLoading
                  ? const CircularProgressIndicator()
                  : Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          children: gameProvider.games.map((game) {
                            final isSelected = _selectedGameIds.contains(
                              game.id,
                            );
                            return CheckboxListTile(
                              title: Text(game.name),
                              subtitle: Text(game.genre),
                              secondary: Text(
                                game.additionalPrice > 0
                                    ? '+Rp ${game.additionalPrice.toInt()}'
                                    : 'Free',
                                style: TextStyle(
                                  color: game.additionalPrice > 0
                                      ? Colors.greenAccent
                                      : Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              value: isSelected,
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedGameIds.add(game.id);
                                  } else {
                                    _selectedGameIds.remove(game.id);
                                  }
                                });
                                _calculatePrice();
                              },
                            );
                          }).toList(),
                        ),
                      ),
                    ),
              const SizedBox(height: 24),

              // Payment Settings
              Text(
                'Metode Pembayaran',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Pilih Metode',
                  prefixIcon: Icon(Icons.payment_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'cash', child: Text('Tunai / Cash')),
                  DropdownMenuItem(
                    value: 'transfer',
                    child: Text('Transfer Bank'),
                  ),
                  DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _paymentMethod = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _paymentStatus,
                decoration: const InputDecoration(
                  labelText: 'Status Bayar Awal',
                  prefixIcon: Icon(Icons.hourglass_empty_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'unpaid',
                    child: Text('Belum Bayar (Bayar Nanti)'),
                  ),
                  DropdownMenuItem(
                    value: 'dp',
                    child: Text('DP (Uang Muka 30%)'),
                  ),
                  DropdownMenuItem(
                    value: 'paid',
                    child: Text('Lunas Sekarang'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _paymentStatus = val);
                  }
                },
              ),
              const SizedBox(height: 32),

              // Price Summary & Submit
              Card(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran:',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            'Rp ${_totalPrice.toInt()}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.greenAccent,
                            ),
                          ),
                        ],
                      ),
                      if (_paymentStatus == 'dp') ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Uang Muka (DP 30%):',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              'Rp ${(_totalPrice * 0.3).toInt()}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.orangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      rentalProvider.isLoading
                          ? const CircularProgressIndicator()
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _submitBooking,
                                child: const Text('BOOKING SEKARANG'),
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
