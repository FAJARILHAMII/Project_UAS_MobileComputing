import 'package:flutter/material.dart';
import 'package:campus_portal/api_service.dart';
import 'package:campus_portal/session_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await SessionService().getUser();
    setState(() {
      _userData = user;
      _isLoading = false;
      if (user != null) {
        _nameController.text = user['full_name'] ?? '';
        _emailController.text = user['email'] ?? '';
        _phoneController.text = user['phone'] ?? '';
      }
    });
  }

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _updateProfile() async {
    if (_userData == null) return;

    setState(() => _isLoading = true);

    // PERBAIKAN: Panggil API dengan parameter yang benar
    final result = await ApiService().updateProfile(
      _userData!['id'],           // Parameter 1: userId
      _nameController.text.trim(), // Parameter 2: fullName
      _emailController.text.trim(), // Parameter 3: email
      _phoneController.text.trim(), // Parameter 4: phone
    );

    setState(() {
      _isLoading = false;
      _isEditing = false;
    });

    if (result['status'] == 'success') {
      // Update session dengan data baru
      await SessionService().saveUser({
        ..._userData!,
        'full_name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
      });

      _showMessage('Profil berhasil diperbarui!', isError: false);
      await _loadUserData(); // Reload data
    } else {
      _showMessage('Gagal memperbarui profil: ${result['message']}');
    }
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        centerTitle: true,
        backgroundColor: Colors.deepOrange[700],
        elevation: 4,
        actions: [
          if (!_isEditing && _userData != null)
            IconButton(
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit),
            ),
          if (_isEditing)
            IconButton(
              onPressed: _updateProfile,
              icon: const Icon(Icons.save),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Color(0xFFFFF3E0), // Orange muda
            ],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _userData == null
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 60, color: Colors.grey),
              SizedBox(height: 15),
              Text(
                'Tidak dapat memuat data profil',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Foto profil
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.deepOrange.shade100,
                      child: _userData!['profile_picture'] != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Image.network(
                          _userData!['profile_picture'],
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      )
                          : Text(
                        _userData!['full_name'][0],
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _userData!['full_name'],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'NIM: ${_userData!['nim']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Aksi upload foto
                        _showMessage('Fitur upload foto akan segera hadir');
                      },
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Ubah Foto'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange[50],
                        foregroundColor: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Informasi profil
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Profil',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Nama
                    _buildProfileField(
                      label: 'Nama Lengkap',
                      value: _nameController.text,
                      isEditing: _isEditing,
                      controller: _nameController,
                      icon: Icons.person,
                    ),

                    const Divider(height: 30),

                    // Email
                    _buildProfileField(
                      label: 'Email',
                      value: _emailController.text,
                      isEditing: _isEditing,
                      controller: _emailController,
                      icon: Icons.email,
                    ),

                    const Divider(height: 30),

                    // Telepon
                    _buildProfileField(
                      label: 'Telepon',
                      value: _phoneController.text,
                      isEditing: _isEditing,
                      controller: _phoneController,
                      icon: Icons.phone,
                    ),

                    const Divider(height: 30),

                    // NIM (readonly)
                    _buildReadOnlyField(
                      label: 'NIM/NIP',
                      value: _userData!['nim'] ?? '-',
                      icon: Icons.school,
                    ),

                    const Divider(height: 30),

                    // Tanggal Bergabung
                    _buildReadOnlyField(
                      label: 'Bergabung Sejak',
                      value: _formatDate(_userData!['created_at']),
                      icon: Icons.date_range,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Statistik
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.deepOrange[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.deepOrange.shade100),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.analytics, color: Colors.deepOrange),
                        SizedBox(width: 10),
                        Text(
                          'Statistik Aktivitas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard('Artikel', '12', Icons.article),
                        _buildStatCard('Pesan', '24', Icons.message),
                        _buildStatCard('Event', '3', Icons.event),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileField({
    required String label,
    required String value,
    required bool isEditing,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.deepOrange),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              isEditing
                  ? TextField(
                controller: controller,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.all(10),
                ),
              )
                  : Text(
                value.isNotEmpty ? value : '-',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 5,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.deepOrange, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.deepOrange,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '-';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}