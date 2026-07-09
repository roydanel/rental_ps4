import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/rental_model.dart';
import '../../providers/rental_provider.dart';
import '../../providers/auth_provider.dart';

class RentalDetailScreen extends StatelessWidget {
  final RentalModel rental;

  const RentalDetailScreen({super.key, required this.rental});

  @override
  Widget build(BuildContext context) {
    final rentalProvider = Provider.of<RentalProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Invoice Rental'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Invoice Header Card
            Card(
              color: Colors.blueGrey[900],
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Icon(Icons.receipt, size: 48, color: Colors.blueAccent),
                    const SizedBox(height: 12),
                    Text(
                      rental.transactionNumber,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rental.status.toUpperCase(),
                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Rental Details Section
            Text('Informasi Rental', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildRowDetail('Konsol PlayStation', rental.playstation?.name ?? '-'),
                    _buildRowDetail('Nomor PlayStation', rental.playstation?.number ?? '-'),
                    _buildRowDetail('Tipe PS', rental.playstation?.type ?? '-'),
                    _buildRowDetail('Paket Rental', rental.package?.name ?? 'Jam-Jaman (Kustom)'),
                    _buildRowDetail('Durasi Sewa', '${rental.rentDuration} Jam'),
                    const Divider(),
                    _buildRowDetail('Tanggal Sewa', rental.rentDate),
                    _buildRowDetail('Batas Kembali', rental.returnDate),
                    if (rental.actualReturnDate != null)
                      _buildRowDetail('Tanggal Dikembalikan', rental.actualReturnDate!),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Customer Info (only display to cashiers and admins)
            if (user != null && !user.isCustomer) ...[
              Text('Informasi Pelanggan', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildRowDetail('Nama Pelanggan', rental.customer?.name ?? '-'),
                      _buildRowDetail('Email', rental.customer?.email ?? '-'),
                      _buildRowDetail('No. HP', rental.customer?.phone ?? '-'),
                      _buildRowDetail('Alamat', rental.customer?.address ?? '-'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Games Selected Section
            if (rental.games != null && rental.games!.isNotEmpty) ...[
              Text('Game yang Dipilih', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: rental.games!.map((game) {
                    return ListTile(
                      leading: const Icon(Icons.sports_esports, color: Colors.blueAccent),
                      title: Text(game.name),
                      subtitle: Text(game.genre),
                      trailing: Text(
                        game.additionalPrice > 0 ? '+Rp ${game.additionalPrice.toInt()}' : 'Free',
                        style: const TextStyle(color: Colors.greenAccent),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Pricing Detail Section
            Text('Rincian Pembayaran', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildRowDetail('Metode Pembayaran', rental.payment?.paymentMethod.toUpperCase() ?? 'CASH'),
                    _buildRowDetail(
                      'Status Pembayaran', 
                      rental.payment?.paymentStatus.toUpperCase() ?? 'UNPAID',
                      valueColor: rental.payment?.isPaid == true ? Colors.greenAccent : Colors.orangeAccent,
                    ),
                    _buildRowDetail('Jumlah Terbayar', 'Rp ${rental.payment?.amountPaid.toInt() ?? 0}'),
                    const Divider(),
                    if (rental.fine > 0)
                      _buildRowDetail('Denda Keterlambatan', 'Rp ${rental.fine.toInt()}', valueColor: Colors.redAccent),
                    _buildRowDetail(
                      'Total Tarif', 
                      'Rp ${rental.totalPrice.toInt()}', 
                      valueColor: Colors.greenAccent, 
                      isBold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Booking Cancellation Button for customers
            if (rental.isPending && user != null && user.isCustomer)
              rentalProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final success = await rentalProvider.cancel(rental.id);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Booking berhasil dibatalkan.')),
                          );
                          Navigator.of(context).pop();
                        }
                      },
                      child: const Text('BATALKAN BOOKING RENTAL'),
                    ),
          ],
        ),
      ),
    );
  }

  Widget _buildRowDetail(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: Alignment.centerRight.x > 0 ? TextAlign.right : TextAlign.end,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : (valueColor != null ? FontWeight.bold : FontWeight.normal),
                color: valueColor ?? Colors.white,
                fontSize: isBold ? 15 : 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
