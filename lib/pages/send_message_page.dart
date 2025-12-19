import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/shared_service.dart';
import '../models/user_model.dart';
import 'chat_detail_page.dart'; // Pastikan path ini benar

class SendMessagePage extends StatefulWidget {
  const SendMessagePage({Key? key}) : super(key: key);

  @override
  State<SendMessagePage> createState() => _SendMessagePageState();
}

class _SendMessagePageState extends State<SendMessagePage> {
  // Tema warna yang senada dengan UserManagementPage kamu
  final Color deepGreen = const Color(0xFF1B4332);
  final Color forestGreen = const Color(0xFF2D6A4F);
  final Color leafGreen = const Color(0xFF52B788);

  bool _isLoading = true;
  List<Map<String, dynamic>> _users = [];

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final token = await SharedService.getToken();
    setState(() => _isLoading = true);

    try {
      final res = await ApiService.getUsers(token ?? "");
      debugPrint("DEBUG SEND MESSAGE: $res");

      if (res["status"] == true) {
        final List rawUsers = res["users"] ?? [];
        setState(() {
          _users = rawUsers.map((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    } catch (e) {
      debugPrint("ERROR FETCH USERS: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F1), // Background abu kehijauan tipis
      appBar: AppBar(
        title: const Text(
          "Pilih User untuk Chat",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: forestGreen,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: forestGreen))
          : _users.isEmpty
              ? const Center(child: Text("Tidak ada user ditemukan"))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final userMap = _users[index];
                    final String name = userMap['name'] ?? "User";
                    final String email = userMap['email'] ?? "-";
                    final String firstLetter = name.isNotEmpty ? name[0].toUpperCase() : "?";

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          radius: 25,
                          backgroundColor: leafGreen,
                          child: Text(
                            firstLetter,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Text(email),
                        trailing: Icon(Icons.chat_bubble_outline, color: forestGreen),
                        onTap: () {
                          // 🔑 KONVERSI KE MODEL USER & NAVIGASI KE DETAIL
                          final userObject = User(
                            id: userMap['id'].toString(),
                            name: name,
                            email: email,
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatDetailPage(user: userObject),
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