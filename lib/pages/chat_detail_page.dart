import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/shared_service.dart';

class ChatDetailPage extends StatefulWidget {
  final User user;

  const ChatDetailPage({Key? key, required this.user}) : super(key: key);

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  List<UserMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final token = await SharedService.getToken();
      if (token == null) {
        _showSnackBar("Token tidak ditemukan");
        return;
      }

      final response = await ApiService.getUserMessages(widget.user.id!, token);

      // 🔑 PERBAIKAN: Flask user_get_messages tidak mengirim key 'status'
      // Jadi kita cek saja apakah 'messages' ada di dalam response
      if (response['messages'] != null) {
        final List<dynamic> rawList = response['messages'];
        setState(() {
          _messages = rawList.map((m) => UserMessage.fromJson(m)).toList();
          // Urutkan: Pesan terbaru berada di bawah
          _messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        });
      }
    } catch (e) {
      debugPrint("Error loading chat: $e");
      _showSnackBar("Gagal memuat pesan: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    final token = await SharedService.getToken();
    if (token == null || widget.user.id == null) return;

    final int? targetUserId = int.tryParse(widget.user.id!);
    if (targetUserId == null) return;

    setState(() => _isSending = true);

    try {
      final res = await ApiService.sendAdminMessage(targetUserId, text, token);

      // Di Flask admin_send_message mengirim {"status": True}
      if (res['status'] == true) {
        setState(() {
          _messages.add(UserMessage(
            userId: targetUserId,
            message: text,
            timestamp: DateTime.now(),
          ));
        });
        _controller.clear();
        _scrollToBottom();
      } else {
        _showSnackBar("Gagal kirim: ${res['message'] ?? 'Error server'}");
      }
    } catch (e) {
      _showSnackBar("Koneksi gagal: $e");
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showSnackBar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    const forestGreen = Color(0xFF2D6A4F);
    const leafGreen = Color(0xFF52B788);

    return Scaffold(
      backgroundColor: const Color(0xFFE8F4EA),
      appBar: AppBar(
        backgroundColor: forestGreen,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.user.name, style: const TextStyle(fontSize: 16, color: Colors.white)),
            Text(widget.user.email, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: forestGreen))
                : _messages.isEmpty
                    ? const Center(child: Text("Belum ada pesan"))
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final m = _messages[index];
                          // Admin App: Semua pesan di detail chat user X dianggap kiriman Admin
                          bool isMe = true; 

                          return Align(
                            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                              decoration: BoxDecoration(
                                color: isMe ? leafGreen : Colors.white,
                                borderRadius: BorderRadius.circular(15).copyWith(
                                  bottomRight: isMe ? Radius.zero : const Radius.circular(15),
                                ),
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    m.message,
                                    style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${m.timestamp.hour.toString().padLeft(2,'0')}:${m.timestamp.minute.toString().padLeft(2,'0')}",
                                    style: TextStyle(fontSize: 9, color: isMe ? Colors.white70 : Colors.black45),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          
          // Input Field
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: "Kirim pesan...",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: forestGreen,
                    child: _isSending
                        ? const SizedBox(
                            width: 20, height: 20, 
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                          )
                        : IconButton(
                            icon: const Icon(Icons.send, color: Colors.white),
                            onPressed: _sendMessage,
                          ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}