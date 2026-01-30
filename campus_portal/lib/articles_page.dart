import 'package:flutter/material.dart';
import 'package:campus_portal/api_service.dart';
import 'package:campus_portal/session_service.dart';

class ArticlesPage extends StatefulWidget {
  const ArticlesPage({super.key});

  @override
  State<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends State<ArticlesPage> {
  List<dynamic> _articles = [];
  bool _isLoading = true;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchArticles();
  }

  Future<void> _loadUserData() async {
    final user = await SessionService().getUser();
    setState(() {
      _userData = user;
    });
  }

  Future<void> _fetchArticles() async {
    setState(() => _isLoading = true);
    try {
      final result = await ApiService.getArticles();
      setState(() {
        _isLoading = false;
        if (result['status'] == 'success') {
          _articles = result['data'] ?? [];
        } else {
          _showMessage('Gagal memuat artikel: ${result['message']}');
          _articles = [];
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showMessage('Error: $e');
    }
  }

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ========== CREATE ARTICLE ==========
  void _showAddArticleDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Artikel Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Artikel',
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan judul artikel',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                  labelText: 'Konten Artikel',
                  border: OutlineInputBorder(),
                  hintText: 'Tulis konten artikel di sini...',
                ),
                maxLines: 5,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty || contentController.text.isEmpty) {
                _showMessage('Judul dan konten harus diisi');
                return;
              }

              Navigator.pop(context);

              // Tampilkan loading sederhana
              _showMessage('Menyimpan artikel...', isError: false);

              try {
                final result = await ApiService.createArticle(
                  _userData?['id'] ?? 0,
                  titleController.text.trim(),
                  contentController.text.trim(),
                );

                if (result['status'] == 'success') {
                  _showMessage('Artikel berhasil ditambahkan!', isError: false);
                  _fetchArticles();
                } else {
                  _showMessage('Gagal menambahkan artikel: ${result['message']}');
                }
              } catch (e) {
                _showMessage('Error: $e');
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ========== EDIT ARTICLE ==========
  void _showEditArticleDialog(Map<String, dynamic> article) {
    final titleController = TextEditingController(text: article['title']);
    final contentController = TextEditingController(text: article['content']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Artikel'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Artikel',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                  labelText: 'Konten Artikel',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty || contentController.text.isEmpty) {
                _showMessage('Judul dan konten harus diisi');
                return;
              }

              Navigator.pop(context);
              _showMessage('Memperbarui artikel...', isError: false);

              try {
                final apiService = ApiService();
                final result = await apiService.updateArticle(
                  article['id'],
                  titleController.text.trim(),
                  contentController.text.trim(),
                );

                if (result['status'] == 'success') {
                  _showMessage('Artikel berhasil diperbarui!', isError: false);
                  _fetchArticles();
                } else {
                  _showMessage('Gagal memperbarui artikel: ${result['message']}');
                }
              } catch (e) {
                _showMessage('Error: $e');
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ========== DELETE ARTICLE ==========
  void _showDeleteConfirmDialog(int articleId, String articleTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Artikel'),
        content: Text('Apakah Anda yakin ingin menghapus artikel "$articleTitle"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              _showMessage('Menghapus artikel...', isError: false);

              try {
                final result = await ApiService.deleteArticle(articleId);

                if (result['status'] == 'success') {
                  _showMessage('Artikel berhasil dihapus!', isError: false);
                  _fetchArticles();
                } else {
                  _showMessage('Gagal menghapus artikel: ${result['message']}');
                }
              } catch (e) {
                _showMessage('Error: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artikel Kampus'),
        centerTitle: true,
        backgroundColor: Colors.green[700],
        elevation: 4,
        actions: [
          IconButton(
            onPressed: _fetchArticles,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFE8F5E9)],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _articles.isEmpty
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.article, size: 60, color: Colors.grey),
              SizedBox(height: 15),
              Text(
                'Belum ada artikel',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              Text(
                'Tambahkan artikel pertama Anda!',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        )
            : RefreshIndicator(
          onRefresh: _fetchArticles,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _articles.length,
            itemBuilder: (context, index) {
              final article = _articles[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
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
                    // Gambar artikel
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        color: Colors.green.shade100,
                        image: article['image_url'] != null && article['image_url'].isNotEmpty
                            ? DecorationImage(
                          image: NetworkImage(article['image_url']),
                          fit: BoxFit.cover,
                        )
                            : null,
                      ),
                      child: article['image_url'] == null || article['image_url'].isEmpty
                          ? const Center(
                        child: Icon(
                          Icons.article,
                          size: 60,
                          color: Colors.green,
                        ),
                      )
                          : null,
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Judul artikel
                          Text(
                            article['title'] ?? 'Tanpa Judul',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 8),

                          // Informasi artikel
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  article['category'] ?? 'Umum',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(Icons.person, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                article['author_name'] ?? 'Penulis',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDate(article['created_at']),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Konten artikel
                          Text(
                            article['content'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              height: 1.5,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 16),

                          // TOMBOL EDIT & DELETE - SELALU TAMPIL
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Edit Button
                              ElevatedButton.icon(
                                onPressed: () => _showEditArticleDialog(article),
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text('Edit'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade50,
                                  foregroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Delete Button
                              ElevatedButton.icon(
                                onPressed: () => _showDeleteConfirmDialog(
                                  article['id'],
                                  article['title'],
                                ),
                                icon: const Icon(Icons.delete, size: 16),
                                label: const Text('Hapus'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade50,
                                  foregroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddArticleDialog,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}