import 'package:flutter/material.dart';
import 'search_page.dart'; // หน้าค้นหา
import 'notice.dart'; // หน้าแจ้งเตือน // import เพื่อให้กดกลับไปหน้าแรก (Search) ได้

class SavedStationsPage extends StatefulWidget {
  const SavedStationsPage({super.key});

  @override
  State<SavedStationsPage> createState() => _SavedStationsPageState();
}

class _SavedStationsPageState extends State<SavedStationsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        title: const Text('BusWay', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFFF9838),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // หัวข้อ "Bus Stations"
          const Text(
            "Bus Stations",
            style: TextStyle(
              fontSize: 28,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(
                  blurRadius: 2.0,
                  color: Colors.black12,
                  offset: Offset(1.0, 1.0),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // รายการป้ายรถ
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                _buildStationCard("Soy Bang Tan", "120 m."),
                _buildStationCard("Wat ChanTharam", "200 m."),
                _buildStationCard("Pattana College", "1.100 km."),
                _buildStationCard("Nong Dindang", "3 km."),
                _buildStationCard("Silpakorn University", "10 km."),
              ],
            ),
          ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1, // หน้านี้คือ Saved ให้เป็น 1
        onTap: (index) {
          if (index == 0) {
            // ไปหน้า Bus (SearchPage)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchPage()),
            );
          } else if (index == 2) {
            // ไปหน้า Notifications (NoticePage)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NoticePage()),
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

  Widget _buildStationCard(String placeName, String distance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.lightBlueAccent.withValues(alpha: 0.3),
            ),
            padding: const EdgeInsets.all(10),
            child: Image.asset(
              'station.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.directions_bus,
                size: 40,
                color: Colors.orange,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Station : Ban Pong - Nakhon Pathom",
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(
                  "Place : $placeName",
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "Distance : $distance",
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
