import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/shared_service.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({Key? key}) : super(key: key);

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final Color deepGreen = const Color(0xFF1B4332);
  final Color forestGreen = const Color(0xFF2D6A4F);
  final Color leafGreen = const Color(0xFF52B788);
  final Color sunlightOrange = const Color(0xFFF48C06);

  bool isLoading = true;
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    final token = await SharedService.getToken();
    setState(() => isLoading = true);

    try {
      final res = await ApiService.getUsers(token ?? "");
      print("DEBUG FLASK RESPONSE: $res"); // Lihat di Debug Console Flutter!

      if (res["status"] == true) {
        final List rawUsers = res["users"] ?? [];
        setState(() {
          // Kita pastikan datanya benar-benar dikonversi ke Map
          users = rawUsers.map((e) => Map<String, dynamic>.from(e)).toList();
          isLoading = false;
        });
        print("Berhasil load ${users.length} user");
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("CATCH ERROR: $e");
      setState(() => isLoading = false);
    }
  }

 Future<void> toggleUserStatus(int index) async {
  print("--- DEBUG START ---");
  
  try {
    final user = users[index];
    final token = await SharedService.getToken();
    
    // Gunakan try-catch lokal untuk parsing ID agar kita tahu kalau ini penyebabnya
    int userId;
    try {
      userId = int.parse(user['id'].toString());
    } catch (e) {
      print("ERROR PARSING ID: ${user['id']} bukan angka valid. Error: $e");
      return;
    }

    final String newStatus = user['status'] == "active" ? "inactive" : "active";
    
    print("Mencoba POST ke ID: $userId dengan status baru: $newStatus");

    final res = await ApiService.updateUserStatus(userId, newStatus, token ?? "");
    
    if (res['status'] == true) {
      setState(() {
        users[index]['status'] = newStatus;
      });
      print("BERHASIL UPDATE DI UI");
    } else {
      print("GAGAL DARI SERVER: ${res['message']}");
    }
  } catch (globalError) {
    print("CRITICAL ERROR: $globalError");
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER =====
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [deepGreen, forestGreen],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
                boxShadow: [
                  BoxShadow(
                    color: deepGreen.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            "assets/images/logo-putih.png",
                            width: 40,
                            height: 40,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "User Management",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 24,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            "Control user activation",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ),

            // ===== TABLE HEADER =====
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: leafGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: const [
                  Expanded(flex: 2, child: Text("Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Email", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Role", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Register Date", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Status", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            // ===== USER LIST =====
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : users.isEmpty
                      ? const Center(child: Text("No users found"))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            final isActive = user['status'] == "active";

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                              decoration: BoxDecoration(
                                color: isActive ? Colors.green[50] : Colors.red[50],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Expanded(flex: 2, child: Text(user['name'] ?? "", style: const TextStyle(fontWeight: FontWeight.w600))),
                                  Expanded(flex: 3, child: Text(user['email'] ?? "", style: TextStyle(color: Colors.grey[700]))),
                                  Expanded(flex: 2, child: Text(user['role'] ?? "", style: TextStyle(color: Colors.grey[800]))),
                                  Expanded(flex: 2, child: Text(user['create_at'] ?? "-", style: TextStyle(color: Colors.grey[800]))),
                                  
                                  // --- BAGIAN TOMBOL STATUS YANG DIPERBAIKI ---
                                  Expanded(
                                    flex: 2,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque, // <--- 1. Tambahkan ini agar area klik luas
                                      onTap: () {
                                        print("Klik tombol status untuk: ${user['name']}"); // Debug log
                                        toggleUserStatus(index);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                        decoration: BoxDecoration(
                                          color: isActive ? leafGreen.withOpacity(0.2) : sunlightOrange.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(30),
                                          border: Border.all(
                                            color: isActive ? leafGreen : sunlightOrange,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: isActive ? leafGreen : sunlightOrange,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible( // Gunakan Flexible agar teks tidak overflow
                                              child: Text(
                                                isActive ? "Aktif" : "Nonaktif",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isActive ? leafGreen : sunlightOrange,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                        },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
