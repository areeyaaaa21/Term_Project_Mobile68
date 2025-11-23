import 'dart:convert'; // สำหรับแปลงข้อมูลเป็น JSON
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // สำหรับยิง API
import 'search_page.dart';
import 'station.dart';

class NoticePage extends StatefulWidget {
  const NoticePage({super.key});

  @override
  State<NoticePage> createState() => _NoticePageState();
}

class _NoticePageState extends State<NoticePage> {
  int _selectedIndex = 2;

  // 1. สร้าง Controller สำหรับดึงข้อความที่ผู้ใช้พิมพ์
  final TextEditingController _reportController = TextEditingController();

  // 2. ฟังก์ชันแสดงกล่อง Dialog
  void _showReportDialog() {
    _reportController.clear(); // ล้างข้อความเก่าก่อนเปิด

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Report Issue"),
          content: TextField(
            controller: _reportController, // เชื่อม Controller
            decoration: const InputDecoration(
              hintText: "เช่น รถมาช้า, ขับรถโดยประมาท...",
              border: OutlineInputBorder(),
            ),
            maxLines: 3, // ให้พิมพ์ได้ 3 บรรทัด
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // ปิดกล่อง
              child: const Text(
                "cancle",
                style: TextStyle(color: Color.fromARGB(255, 119, 119, 119)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF9838),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context); // ปิดกล่องก่อน
                if (_reportController.text.isNotEmpty) {
                  // ถ้ามีข้อความ ให้ส่งข้อมูลไปฟังก์ชัน POST
                  _sendReport(_reportController.text);
                }
              },
              child: const Text("report"),
            ),
          ],
        );
      },
    );
  }

  // 3. ฟังก์ชัน POST (รับข้อความมาส่ง)
  Future<void> _sendReport(String userMessage) async {
    final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');

    try {
      // โชว์ Loading หมุนๆ
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // ยิงข้อมูลไป Server (POST)
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "title": "Report from BusWay User",
          "body": userMessage, // <--- เอาข้อความที่ผู้ใช้พิมพ์ใส่ตรงนี้
          "userId": 1,
        }),
      );

      if (mounted) Navigator.pop(context); // ปิด Loading

      if (response.statusCode == 201) {
        // ส่งสำเร็จ
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Report Sent : '$userMessage'"),
              backgroundColor: Colors.green,
            ),
          );
        }
        print("Server Response: ${response.body}");
      } else {
        throw Exception('Failed to post data');
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // ปิด Loading ถ้า Error
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Error")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        title: const Text('BusWay', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFFF9838),
        automaticallyImplyLeading: false,
        actions: [
          // ปุ่มแจ้งปัญหา (มุมขวาบน)
          IconButton(
            icon: const Icon(Icons.report_problem, color: Colors.white),
            tooltip: "Report Issue",
            onPressed: _showReportDialog, // <--- กดแล้วเรียก Dialog ขึ้นมา
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionHeader("12 Nov 25 , Wed 7.00"),
          _buildNoticeCard(
            "Round : 1 , Ban Pong - Nakhon Pathom",
            "Will reach you in 10 minutes\ntraffic jams",
          ),
          _buildNoticeCard(
            "Round : 1 , Ban Pong - Nakhon Pathom",
            "Will reach you in 15 minutes\ntraffic jams",
          ),
          _buildNoticeCard(
            "Round : 1 , Ban Pong - Nakhon Pathom",
            "Will reach you in 20 minutes.",
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey[400])),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Complete",
                  style: TextStyle(color: Colors.grey[400]),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey[400])),
            ],
          ),
          const SizedBox(height: 10),
          _buildSectionHeader("10 Nov 25 , Mon 16.00"),
          _buildNoticeCard(
            "Round : 6 , Ban Pong - Nakhon Pathom",
            "Will reach you in 5 minutes.",
          ),
          _buildNoticeCard(
            "Round : 1 , Ban Pong - Nakhon Pathom",
            "Will reach you in 10 minutes.\ntraffic jams",
          ),
          _buildNoticeCard(
            "Round : 1 , Ban Pong - Nakhon Pathom",
            "Will reach you in 15 minutes.\ntraffic jams",
          ),
          _buildSectionHeader("8.30"),
          _buildNoticeCard(
            "Round : 2 , Ban Pong - Nakhon Pathom",
            "Will reach you in 12 minutes.",
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const SearchPage()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const SavedStationsPage(),
              ),
            );
          }
        },
        backgroundColor: Colors.grey[300],
        selectedItemColor: const Color(0xFFFF9838),
        unselectedItemColor: Colors.grey[600],
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus, size: 30),
            label: 'Bus',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark, size: 30),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications, size: 30),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(
        text,
        style: TextStyle(color: Colors.grey[700], fontSize: 16),
      ),
    );
  }

  Widget _buildNoticeCard(String title, String detail) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[800], fontSize: 14)),
          const SizedBox(height: 4),
          Text(detail, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
        ],
      ),
    );
  }
}
