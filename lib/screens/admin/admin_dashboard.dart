import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/playstation_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/rental_provider.dart';
import '../../providers/report_provider.dart';
import '../../models/playstation_model.dart';
import '../../models/game_model.dart';
import '../../models/user_model.dart';
import '../../core/api_client.dart';
import '../auth/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _currentView = 'home'; // home, playstations, games, users, rentals

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadViewData();
    });
  }

  void _loadViewData() {
    context.read<ReportProvider>().fetchDashboardReport();
    context.read<PlaystationProvider>().fetchPlaystations();
    context.read<GameProvider>().fetchGames();
    context.read<RentalProvider>().fetchRentals();
  }

  Future<void> _handleLogout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _buildBody() {
    switch (_currentView) {
      case 'playstations':
        return const AdminManagePlaystationsView();
      case 'games':
        return const AdminManageGamesView();
      case 'users':
        return const AdminManageUsersView();
      case 'rentals':
        return const AdminManageRentalsView();
      default:
        return const AdminHomeReportView();
    }
  }

  String _getViewTitle() {
    switch (_currentView) {
      case 'playstations':
        return 'Kelola PlayStation 4';
      case 'games':
        return 'Kelola Game';
      case 'users':
        return 'Kelola Akun';
      case 'rentals':
        return 'Log Transaksi Rental';
      default:
        return 'Dashboard Admin';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getViewTitle()),
        actions: [
          IconButton(
            onPressed: _loadViewData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Segarkan Data',
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            // Drawer Header
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1E2028)),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.shield, size: 36, color: Colors.white),
              ),
              accountName: Text(user?.name ?? 'Admin'),
              accountEmail: Text(user?.email ?? 'admin@rental.com'),
            ),

            // Drawer Items
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text('Dashboard & Laporan'),
              selected: _currentView == 'home',
              onTap: () {
                setState(() => _currentView = 'home');
                Navigator.of(context).pop();
                context.read<ReportProvider>().fetchDashboardReport();
              },
            ),
            ListTile(
              leading: const Icon(Icons.gamepad_outlined),
              title: const Text('Kelola PS4'),
              selected: _currentView == 'playstations',
              onTap: () {
                setState(() => _currentView = 'playstations');
                Navigator.of(context).pop();
                context.read<PlaystationProvider>().fetchPlaystations();
              },
            ),
            ListTile(
              leading: const Icon(Icons.sports_esports_outlined),
              title: const Text('Kelola Game'),
              selected: _currentView == 'games',
              onTap: () {
                setState(() => _currentView = 'games');
                Navigator.of(context).pop();
                context.read<GameProvider>().fetchGames();
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Kelola Akun (Users)'),
              selected: _currentView == 'users',
              onTap: () {
                setState(() => _currentView == 'users');
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Transaksi Sewa'),
              selected: _currentView == 'rentals',
              onTap: () {
                setState(() => _currentView == 'rentals');
                Navigator.of(context).pop();
                context.read<RentalProvider>().fetchRentals();
              },
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.logout_rounded,
                color: Colors.redAccent,
              ),
              title: const Text(
                'Keluar Akun',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () => _handleLogout(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }
}

// ====================== VIEW 1: HOME & REPORTS VIEW ======================
class AdminHomeReportView extends StatelessWidget {
  const AdminHomeReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final reportProv = Provider.of<ReportProvider>(context);

    if (reportProv.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final data = reportProv.reportData;
    if (data == null) {
      return const Center(
        child: Text('Gagal memuat laporan. Periksa jaringan Anda.'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row of stats cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildStatBox(
                context,
                'Jumlah PS4',
                '${data.totalPlaystations}',
                Colors.blueAccent,
                Icons.gamepad,
              ),
              _buildStatBox(
                context,
                'Total Sewa',
                '${data.totalRentals}',
                Colors.orangeAccent,
                Icons.receipt,
              ),
              _buildStatBox(
                context,
                'Pendapatan Hari Ini',
                'Rp ${data.earningsToday.toInt()}',
                Colors.greenAccent,
                Icons.today,
              ),
              _buildStatBox(
                context,
                'Pendapatan Bulanan',
                'Rp ${data.earningsMonthly.toInt()}',
                Colors.cyanAccent,
                Icons.calendar_month,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Custom Chart 1: Daily Rentals
          Text(
            'Tren Jumlah Sewa (7 Hari Terakhir)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _buildChartContainer(
            context,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.chartData.map((point) {
                // Determine height factor based on max value
                final maxRentals = data.chartData
                    .map((e) => e.rentalsCount)
                    .fold(
                      1,
                      (prev, element) => element > prev ? element : prev,
                    );
                final heightPercent = maxRentals > 0
                    ? (point.rentalsCount / maxRentals)
                    : 0.0;
                final barHeight = 80 * heightPercent;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${point.rentalsCount}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 16,
                      height: barHeight > 4 ? barHeight : 4,
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      point.label,
                      style: const TextStyle(fontSize: 9, color: Colors.grey),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // Custom Chart 2: Daily Earnings
          Text(
            'Tren Pendapatan Harian (7 Hari Terakhir)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _buildChartContainer(
            context,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.chartData.map((point) {
                final maxEarnings = data.chartData
                    .map((e) => e.earnings)
                    .fold(
                      1000.0,
                      (prev, element) => element > prev ? element : prev,
                    );
                final heightPercent = point.earnings / maxEarnings;
                final barHeight = 80 * heightPercent;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${(point.earnings / 1000).toInt()}k',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 16,
                      height: barHeight > 4 ? barHeight : 4,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      point.label,
                      style: const TextStyle(fontSize: 9, color: Colors.grey),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // Popular PlayStation
          Text(
            'PlayStation Paling Laku',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.topPlaystations.length,
              itemBuilder: (context, index) {
                final ps = data.topPlaystations[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.blueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(ps.name),
                  subtitle: Text('No: ${ps.number} • ${ps.type}'),
                  trailing: Text(
                    'Disewa: ${ps.id} kali',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ), // In mock we use id/counter representation
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(
    BuildContext context,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContainer(BuildContext context, Widget child) {
    return Container(
      width: double.infinity,
      height: 160,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E313E), width: 1.0),
      ),
      child: child,
    );
  }
}

// ====================== VIEW 2: MANAGE PLAYSTATIONS ======================
class AdminManagePlaystationsView extends StatefulWidget {
  const AdminManagePlaystationsView({super.key});

  @override
  State<AdminManagePlaystationsView> createState() =>
      _AdminManagePlaystationsViewState();
}

class _AdminManagePlaystationsViewState
    extends State<AdminManagePlaystationsView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _typeController = TextEditingController(text: 'Slim');
  final _conditionController = TextEditingController(text: 'Sangat Baik');
  final _priceController = TextEditingController(text: '10000');
  String _status = 'available';

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _typeController.dispose();
    _conditionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showFormDialog([PlaystationModel? ps]) {
    if (ps != null) {
      _nameController.text = ps.name;
      _numberController.text = ps.number;
      _typeController.text = ps.type;
      _conditionController.text = ps.condition;
      _priceController.text = ps.pricePerHour.toInt().toString();
      _status = ps.status;
    } else {
      _nameController.clear();
      _numberController.clear();
      _typeController.text = 'Slim';
      _conditionController.text = 'Sangat Baik';
      _priceController.text = '10000';
      _status = 'available';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(ps == null ? 'Tambah PlayStation' : 'Ubah PlayStation'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama PlayStation',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _numberController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor PS4 (contoh: PS-09)',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nomor wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _typeController,
                    decoration: const InputDecoration(
                      labelText: 'Tipe (Slim/Pro/Fat)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _conditionController,
                    decoration: const InputDecoration(labelText: 'Kondisi'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga per Jam (Rp)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: 'available',
                        child: Text('Tersedia (Available)'),
                      ),
                      DropdownMenuItem(
                        value: 'rented',
                        child: Text('Dipinjam (Rented)'),
                      ),
                      DropdownMenuItem(
                        value: 'maintenance',
                        child: Text('Maintenance'),
                      ),
                    ],
                    onChanged: (val) => setState(() => _status = val!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final data = {
                  'name': _nameController.text.trim(),
                  'number': _numberController.text.trim(),
                  'type': _typeController.text.trim(),
                  'condition': _conditionController.text.trim(),
                  'price_per_hour':
                      double.tryParse(_priceController.text) ?? 10000.00,
                  'status': _status,
                };

                final psProvider = context.read<PlaystationProvider>();
                bool success = false;
                if (ps == null) {
                  success = await psProvider.addPlaystation(data);
                } else {
                  success = await psProvider.editPlaystation(ps.id, data);
                }

                if (success && context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data PlayStation berhasil disimpan.'),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final psProvider = Provider.of<PlaystationProvider>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: psProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : psProvider.playstations.isEmpty
          ? const Center(child: Text('Belum ada data PlayStation.'))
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
                    title: Text('${ps.name} (${ps.number})'),
                    subtitle: Text(
                      'Status: ${ps.status.toUpperCase()} • Rp ${ps.pricePerHour.toInt()}/jam',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blueAccent,
                          ),
                          onPressed: () => _showFormDialog(ps),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Hapus Data'),
                                content: const Text(
                                  'Apakah Anda yakin ingin menghapus PlayStation ini?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await psProvider.removePlaystation(ps.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ====================== VIEW 3: MANAGE GAMES ======================
class AdminManageGamesView extends StatefulWidget {
  const AdminManageGamesView({super.key});

  @override
  State<AdminManageGamesView> createState() => _AdminManageGamesViewState();
}

class _AdminManageGamesViewState extends State<AdminManageGamesView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _genreController = TextEditingController();
  final _priceController = TextEditingController(text: '0');
  String _status = 'active';

  @override
  void dispose() {
    _nameController.dispose();
    _genreController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showFormDialog([GameModel? game]) {
    if (game != null) {
      _nameController.text = game.name;
      _genreController.text = game.genre;
      _priceController.text = game.additionalPrice.toInt().toString();
      _status = game.status;
    } else {
      _nameController.clear();
      _genreController.clear();
      _priceController.text = '0';
      _status = 'active';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(game == null ? 'Tambah Game' : 'Ubah Game'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nama Game'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _genreController,
                    decoration: const InputDecoration(labelText: 'Genre'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Genre wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga Tambahan (Rp)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(
                        value: 'active',
                        child: Text('Aktif (Active)'),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Nonaktif (Inactive)'),
                      ),
                    ],
                    onChanged: (val) => setState(() => _status = val!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final data = {
                  'name': _nameController.text.trim(),
                  'genre': _genreController.text.trim(),
                  'cover': game?.cover ?? 'covers/default.jpg',
                  'additional_price':
                      double.tryParse(_priceController.text) ?? 0.00,
                  'status': _status,
                };

                final gameProvider = context.read<GameProvider>();
                bool success = false;
                if (game == null) {
                  success = await gameProvider.addGame(data);
                } else {
                  success = await gameProvider.editGame(game.id, data);
                }

                if (success && context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data game berhasil disimpan.'),
                    ),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: gameProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : gameProvider.games.isEmpty
          ? const Center(child: Text('Belum ada data game.'))
          : ListView.builder(
              itemCount: gameProvider.games.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final game = gameProvider.games[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.sports_esports,
                      color: Colors.blueAccent,
                    ),
                    title: Text(game.name),
                    subtitle: Text(
                      'Genre: ${game.genre} • Tarif: Rp ${game.additionalPrice.toInt()}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blueAccent,
                          ),
                          onPressed: () => _showFormDialog(game),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Hapus Data'),
                                content: const Text(
                                  'Apakah Anda yakin ingin menghapus game ini?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await gameProvider.removeGame(game.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ====================== VIEW 4: MANAGE USERS (CRUD) ======================
class AdminManageUsersView extends StatefulWidget {
  const AdminManageUsersView({super.key});

  @override
  State<AdminManageUsersView> createState() => _AdminManageUsersViewState();
}

class _AdminManageUsersViewState extends State<AdminManageUsersView> {
  List<UserModel> _users = [];
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = 'customer'; // admin, cashier, customer

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    try {
      final apiClient = ApiClient();
      final response = await apiClient.dio.get('/users');
      if (response.data['success'] == true) {
        final list = response.data['data'] as List;
        setState(() {
          _users = list.map((i) => UserModel.fromJson(i)).toList();
        });
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  void _showFormDialog([UserModel? user]) {
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone ?? '';
      _addressController.text = user.address ?? '';
      _passwordController.clear(); // Keep empty for no change
      _role = user.role;
    } else {
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _addressController.clear();
      _passwordController.text = 'password'; // Default seeding
      _role = 'customer';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(user == null ? 'Tambah Akun' : 'Ubah Akun'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Email wajib diisi.'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Password (isi jika ubah)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(labelText: 'Nomor HP'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Alamat'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _role,
                    decoration: const InputDecoration(labelText: 'Role Akun'),
                    items: const [
                      DropdownMenuItem(
                        value: 'customer',
                        child: Text('Pelanggan (Customer)'),
                      ),
                      DropdownMenuItem(
                        value: 'cashier',
                        child: Text('Kasir (Cashier)'),
                      ),
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                    ],
                    onChanged: (val) => setState(() => _role = val!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;

                final data = {
                  'name': _nameController.text.trim(),
                  'email': _emailController.text.trim(),
                  'phone': _phoneController.text.trim(),
                  'address': _addressController.text.trim(),
                  'role': _role,
                };

                if (_passwordController.text.isNotEmpty) {
                  data['password'] = _passwordController.text;
                }

                try {
                  final apiClient = ApiClient();
                  bool success = false;
                  if (user == null) {
                    final res = await apiClient.dio.post('/users', data: data);
                    success = res.data['success'] == true;
                  } else {
                    final res = await apiClient.dio.put(
                      '/users/${user.id}',
                      data: data,
                    );
                    success = res.data['success'] == true;
                  }

                  if (success && context.mounted) {
                    Navigator.of(context).pop();
                    _fetchUsers();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data akun berhasil disimpan.'),
                      ),
                    );
                  }
                } catch (_) {}
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
          ? const Center(child: Text('Belum ada data akun.'))
          : ListView.builder(
              itemCount: _users.length,
              padding: const EdgeInsets.all(12),
              itemBuilder: (context, index) {
                final u = _users[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        u.isAdmin
                            ? Icons.shield
                            : (u.isCashier
                                  ? Icons.point_of_sale
                                  : Icons.person),
                      ),
                    ),
                    title: Text('${u.name} [${u.role.toUpperCase()}]'),
                    subtitle: Text('${u.email} • HP: ${u.phone ?? "-"}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blueAccent,
                          ),
                          onPressed: () => _showFormDialog(u),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Hapus Akun'),
                                content: const Text(
                                  'Apakah Anda yakin ingin menghapus akun ini?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Batal'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              try {
                                final apiClient = ApiClient();
                                await apiClient.dio.delete('/users/${u.id}');
                                _fetchUsers();
                              } catch (_) {}
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ====================== VIEW 5: MANAGE RENTALS ======================
class AdminManageRentalsView extends StatelessWidget {
  const AdminManageRentalsView({super.key});

  @override
  Widget build(BuildContext context) {
    final rentalProvider = Provider.of<RentalProvider>(context);

    return rentalProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : rentalProvider.rentals.isEmpty
        ? const Center(child: Text('Belum ada transaksi.'))
        : ListView.builder(
            itemCount: rentalProvider.rentals.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final rental = rentalProvider.rentals[index];
              return Card(
                child: ListTile(
                  title: Text(
                    '${rental.transactionNumber} (${rental.customer?.name ?? "Guest"})',
                  ),
                  subtitle: Text(
                    'PS: ${rental.playstation?.name ?? "-"} • Total: Rp ${rental.totalPrice.toInt()}\nStatus: ${rental.status.toUpperCase()}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Hapus Transaksi'),
                          content: const Text(
                            'Apakah Anda yakin ingin menghapus catatan rental ini?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await rentalProvider.cancel(rental.id);
                      }
                    },
                  ),
                ),
              );
            },
          );
  }
}
