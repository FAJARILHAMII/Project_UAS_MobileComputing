import 'package:flutter/material.dart';

class AnnouncementsPage extends StatelessWidget {
  final List<Map<String, dynamic>> announcements = [
    {
      'id': 1,
      'title': 'Ujian Akhir Semester',
      'content': 'Ujian akhir semester akan dilaksanakan mulai tanggal 15 Januari 2024. Silakan cek jadwal di portal akademik.',
      'date': '5 Jan 2024',
      'category': 'Akademik',
      'important': true,
    },
    {
      'id': 2,
      'title': 'Pembayaran UKT',
      'content': 'Batas akhir pembayaran UKT semester genap adalah tanggal 20 Januari 2024.',
      'date': '4 Jan 2024',
      'category': 'Keuangan',
      'important': true,
    },
    {
      'id': 3,
      'title': 'Workshop Flutter',
      'content': 'Workshop pengembangan aplikasi mobile dengan Flutter akan diadakan pada tanggal 25 Januari 2024.',
      'date': '3 Jan 2024',
      'category': 'Event',
      'important': false,
    },
    {
      'id': 4,
      'title': 'Pemeliharaan Sistem',
      'content': 'Portal kampus akan offline pada hari Minggu, 7 Januari 2024 pukul 00:00-06:00 untuk pemeliharaan sistem.',
      'date': '2 Jan 2024',
      'category': 'Teknis',
      'important': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pengumuman'),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(10),
        itemCount: announcements.length,
        itemBuilder: (context, index) {
          final ann = announcements[index];
          return Card(
            margin: EdgeInsets.all(8),
            color: ann['important'] ? Colors.red[50] : null,
            child: ListTile(
              title: Text(
                ann['title'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ann['important'] ? Colors.red : null,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 5),
                  Text(
                    ann['content'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(ann['category']),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          ann['category'],
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        ann['date'],
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: ann['important']
                  ? Icon(Icons.priority_high, color: Colors.red)
                  : null,
              onTap: () {
                _showAnnouncementDetail(context, ann);
              },
            ),
          );
        },
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Akademik':
        return Colors.blue;
      case 'Keuangan':
        return Colors.green;
      case 'Event':
        return Colors.orange;
      case 'Teknis':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  void _showAnnouncementDetail(BuildContext context, Map<String, dynamic> announcement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(announcement['title']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(announcement['content']),
              SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(announcement['category']),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      announcement['category'],
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Tanggal: ${announcement['date']}',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              if (announcement['important'])
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Icon(Icons.priority_high, color: Colors.red, size: 16),
                      SizedBox(width: 5),
                      Text(
                        'Penting',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup'),
          ),
        ],
      ),
    );
  }
}