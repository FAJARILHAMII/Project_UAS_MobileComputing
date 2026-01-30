import 'package:flutter/material.dart';
import 'session_service.dart';

class StatsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Statistik'),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.analytics, size: 60, color: Colors.blue),
                    SizedBox(height: 10),
                    Text(
                      'Statistik Pengguna',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _statCard(
                  icon: Icons.article,
                  value: '5',
                  label: 'Artikel',
                  color: Colors.blue,
                ),
                _statCard(
                  icon: Icons.message,
                  value: '12',
                  label: 'Pesan Dikirim',
                  color: Colors.green,
                ),
                _statCard(
                  icon: Icons.download,
                  value: '8',
                  label: 'Pesan Diterima',
                  color: Colors.orange,
                ),
                _statCard(
                  icon: Icons.person,
                  value: '1',
                  label: 'Akun Aktif',
                  color: Colors.purple,
                ),
              ],
            ),
            SizedBox(height: 20),

            // Recent Activity
            Text(
              'Aktivitas Terakhir',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  _activityItem(
                    icon: Icons.add,
                    title: 'Buat Artikel Baru',
                    time: '2 jam yang lalu',
                  ),
                  _activityItem(
                    icon: Icons.message,
                    title: 'Mengirim Pesan',
                    time: '1 hari yang lalu',
                  ),
                  _activityItem(
                    icon: Icons.login,
                    title: 'Login ke Sistem',
                    time: '1 hari yang lalu',
                  ),
                  _activityItem(
                    icon: Icons.edit,
                    title: 'Edit Profil',
                    time: '3 hari yang lalu',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(label, style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _activityItem({
    required IconData icon,
    required String title,
    required String time,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: Text(time, style: TextStyle(fontSize: 12, color: Colors.grey)),
      ),
    );
  }
}