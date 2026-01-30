import 'package:flutter/material.dart';
import 'package:campus_portal/api_service.dart';
import 'package:campus_portal/session_service.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<dynamic> _messages = [];
  List<dynamic> _contacts = [];
  bool _isLoading = true;
  Map<String, dynamic>? _userData;
  int? _selectedContactId;
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchContactsAndMessages();
  }

  Future<void> _loadUserData() async {
    final user = await SessionService().getUser();
    setState(() {
      _userData = user;
    });
  }

  Future<void> _fetchContactsAndMessages() async {
    setState(() => _isLoading = true);

    // Load dummy contacts
    _loadContacts();

    if (_userData != null) {
      // Load messages
      final result = await ApiService.getMessages(_userData!['id']);

      setState(() {
        _isLoading = false;
        if (result['status'] == 'success') {
          _messages = result['data'] ?? [];
        } else {
          _showMessage('Gagal memuat pesan: ${result['message']}');
          _messages = [];
        }
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _loadContacts() {
    // Dummy contacts data
    setState(() {
      _contacts = [
        {'id': 2, 'name': 'Admin Kampus', 'nim': 'ADM001', 'last_seen': 'Online'},
        {'id': 3, 'name': 'Dosen Matematika', 'nim': 'DSN001', 'last_seen': '2 jam lalu'},
        {'id': 4, 'name': 'Budi Santoso', 'nim': '202401001', 'last_seen': 'Kemarin'},
        {'id': 5, 'name': 'Siti Aminah', 'nim': '202401002', 'last_seen': 'Online'},
      ];
    });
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

  // ========== SEND MESSAGE ==========
  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty || _selectedContactId == null) {
      _showMessage('Pilih kontak dan tulis pesan');
      return;
    }

    final message = _messageController.text.trim();
    _messageController.clear();

    // Add message to UI immediately (optimistic update)
    final newMessage = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'sender_id': _userData!['id'],
      'receiver_id': _selectedContactId,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
      'sender_name': _userData!['full_name'] ?? 'Anda',
      'is_read': false,
    };

    setState(() {
      _messages.add(newMessage);
    });

    // Send to server
    try {
      final result = await ApiService.sendMessage(
        _userData!['id'],
        _selectedContactId!,
        message,
      );

      if (result['status'] != 'success') {
        _showMessage('Gagal mengirim pesan: ${result['message']}');
        // Remove failed message
        setState(() {
          _messages.removeWhere((msg) => msg['id'] == newMessage['id']);
        });
      }
    } catch (e) {
      _showMessage('Error: $e');
      // Remove failed message
      setState(() {
        _messages.removeWhere((msg) => msg['id'] == newMessage['id']);
      });
    }
  }

  // ========== EDIT MESSAGE ==========
  void _showEditMessageDialog(Map<String, dynamic> message) {
    final messageController = TextEditingController(text: message['message']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Pesan'),
        content: TextField(
          controller: messageController,
          decoration: const InputDecoration(
            labelText: 'Pesan',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (messageController.text.isEmpty) {
                _showMessage('Pesan tidak boleh kosong');
                return;
              }

              Navigator.pop(context);
              _showMessage('Memperbarui pesan...', isError: false);

              // Update in UI immediately
              setState(() {
                final index = _messages.indexWhere((msg) => msg['id'] == message['id']);
                if (index != -1) {
                  _messages[index]['message'] = messageController.text.trim();
                  _messages[index]['is_edited'] = true;
                }
              });

              _showMessage('Pesan diperbarui (UI only)', isError: false);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ========== DELETE MESSAGE ==========
  void _showDeleteMessageDialog(Map<String, dynamic> message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pesan'),
        content: Text('Hapus pesan "${message['message']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              _showMessage('Menghapus pesan...', isError: false);

              // Remove from UI immediately
              setState(() {
                _messages.removeWhere((msg) => msg['id'] == message['id']);
              });

              // Try to delete from server
              try {
                final result = await ApiService.deleteMessage(message['id']);
                if (result['status'] != 'success') {
                  _showMessage('Gagal menghapus pesan dari server');
                } else {
                  _showMessage('Pesan dihapus', isError: false);
                }
              } catch (e) {
                _showMessage('Error server: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ========== FORWARD MESSAGE ==========
  void _showForwardMessageDialog(Map<String, dynamic> message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Teruskan Pesan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Pilih kontak untuk meneruskan pesan:'),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: _contacts.length,
                itemBuilder: (context, index) {
                  final contact = _contacts[index];
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(contact['name'][0]),
                    ),
                    title: Text(contact['name']),
                    subtitle: Text(contact['nim']),
                    onTap: () {
                      Navigator.pop(context);
                      _forwardMessageToContact(message, contact['id']);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  void _forwardMessageToContact(Map<String, dynamic> message, int contactId) {
    _selectedContactId = contactId;
    _messageController.text = 'Diteruskan: ${message['message']}';
    _showMessage('Pesan siap untuk diteruskan ke kontak', isError: false);
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isMe = message['sender_id'] == _userData?['id'];

    return Padding(
      padding: EdgeInsets.only(
        bottom: 8,
        left: isMe ? 50 : 8,
        right: isMe ? 8 : 50,
      ),
      child: GestureDetector(
        onLongPress: () {
          _showMessageOptions(context, message);
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isMe ? const Color(0xFFE3F2FD) : const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isMe ? Colors.blue.shade200 : Colors.grey.shade300,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMe)
                Text(
                  message['sender_name'] ?? 'Pengirim',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),

              Text(
                message['message'] ?? '',
                style: const TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatTime(message['timestamp']),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (message['is_edited'] == true)
                    Text(
                      'diedit',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessageOptions(BuildContext context, Map<String, dynamic> message) {
    final isMe = message['sender_id'] == _userData?['id'];

    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit Pesan'),
            onTap: () {
              Navigator.pop(context);
              if (isMe) {
                _showEditMessageDialog(message);
              } else {
                _showMessage('Hanya bisa edit pesan sendiri');
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Hapus Pesan'),
            onTap: () {
              Navigator.pop(context);
              _showDeleteMessageDialog(message);
            },
          ),
          ListTile(
            leading: const Icon(Icons.forward),
            title: const Text('Teruskan Pesan'),
            onTap: () {
              Navigator.pop(context);
              _showForwardMessageDialog(message);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text('Salin Pesan'),
            onTap: () {
              Navigator.pop(context);
              // Copy to clipboard
              // Clipboard.setData(ClipboardData(text: message['message']));
              _showMessage('Pesan disalin', isError: false);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(Map<String, dynamic> contact) {
    final isSelected = _selectedContactId == contact['id'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedContactId = contact['id'];
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE3F2FD) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.shade100,
              child: Text(
                contact['name'][0],
                style: const TextStyle(color: Colors.blue),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact['name'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.blue : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'NIM: ${contact['nim']} • ${contact['last_seen']}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String? timestamp) {
    if (timestamp == null) return '';
    try {
      final date = DateTime.parse(timestamp);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return timestamp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesan'),
        centerTitle: true,
        backgroundColor: Colors.purple[700],
        elevation: 4,
        actions: [
          IconButton(
            onPressed: _fetchContactsAndMessages,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF3E5F5)],
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Row(
          children: [
            // Contacts panel
            Container(
              width: 250,
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: Colors.grey, width: 0.5)),
              ),
              child: Column(
                children: [
                  // Contacts header
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: const Color(0xFFF3E5F5),
                    child: const Row(
                      children: [
                        Icon(Icons.contacts, color: Colors.purple),
                        SizedBox(width: 10),
                        Text(
                          'Kontak',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Contacts list
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _contacts.length,
                      itemBuilder: (context, index) =>
                          _buildContactItem(_contacts[index]),
                    ),
                  ),
                ],
              ),
            ),

            // Main chat area
            Expanded(
              child: Column(
                children: [
                  // Chat header
                  if (_selectedContactId != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.purple,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _contacts.firstWhere(
                                      (c) => c['id'] == _selectedContactId,
                                  orElse: () => {'name': 'Kontak'},
                                )['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                _contacts.firstWhere(
                                      (c) => c['id'] == _selectedContactId,
                                  orElse: () => {'last_seen': ''},
                                )['last_seen'],
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // Messages area
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      child: _selectedContactId == null
                          ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.chat, size: 60, color: Colors.grey),
                            SizedBox(height: 15),
                            Text(
                              'Pilih kontak untuk memulai percakapan',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                          : RefreshIndicator(
                        onRefresh: _fetchContactsAndMessages,
                        child: ListView.builder(
                          reverse: false,
                          itemCount: _messages.length,
                          itemBuilder: (context, index) =>
                              _buildMessageBubble(_messages[index]),
                        ),
                      ),
                    ),
                  ),

                  // Message input
                  if (_selectedContactId != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: Colors.grey.shade300)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              decoration: InputDecoration(
                                hintText: 'Ketik pesan...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              maxLines: 3,
                              minLines: 1,
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),

                          const SizedBox(width: 10),

                          // Send button
                          ElevatedButton(
                            onPressed: _sendMessage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple,
                              foregroundColor: Colors.white,
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(14),
                            ),
                            child: const Icon(Icons.send),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}