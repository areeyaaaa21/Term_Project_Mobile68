import 'package:flutter/material.dart';
import 'map.dart';
import 'station.dart';
import 'notice.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  bool _showResults = false;

  final TextEditingController _originController = TextEditingController(
    text: "Current location",
  );
  final TextEditingController _destinationController = TextEditingController();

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
          //กล่องค้นหา
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 13),
                    const Icon(
                      Icons.my_location,
                      color: Colors.blueAccent,
                      size: 24,
                    ),
                    Container(width: 2, height: 40, color: Colors.grey[300]),
                    const Icon(Icons.location_on, color: Colors.red, size: 24),
                  ],
                ),
                const SizedBox(width: 15),

                //Input Fields
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildInputBox(
                        controller: _originController,
                        hint: "Enter origin",
                      ),

                      const SizedBox(height: 15),

                      //ปลายทาง
                      MouseRegion(
                        onEnter: (_) {
                          if (_destinationController.text.isEmpty) {
                            setState(() {
                              _destinationController.text =
                                  "Ban Pong, Ratchaburi";
                            });
                          }
                        },
                        child: _buildInputBox(
                          controller: _destinationController,
                          hint: "Where to go?",
                        ),
                      ),

                      const SizedBox(height: 15),

                      //ปุ่ม Search รายการรถ
                      SizedBox(
                        width: 120,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_destinationController.text.isNotEmpty) {
                              setState(() {
                                _showResults = true;
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9838),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          child: const Text(
                            "search",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          //รายการรถ
          Expanded(
            child: _showResults
                ? ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    children: [
                      _buildClickableCard("1", "7.00 - 7.30"),
                      _buildClickableCard("2", "8.30 - 9.00"),
                      _buildClickableCard("3", "10.00 - 11.30"),
                      _buildClickableCard("4", "12.30 - 13.30"),
                    ],
                  )
                : Container(),
          ),
        ],
      ),

      //Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SavedStationsPage(),
              ),
            );
          } else if (index == 2) {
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

  //ฟังก์ชันสร้าง Card ที่กดแล้วไปหน้า Map
  Widget _buildClickableCard(String round, String time) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MapDetailPage(round: round, time: time),
          ),
        );
      },
      child: BusTicketCard(round: round, time: time),
    );
  }

  Widget _buildInputBox({
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      height: 50,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
        ),
      ),
    );
  }
}

class BusTicketCard extends StatefulWidget {
  final String round;
  final String time;

  const BusTicketCard({super.key, required this.round, required this.time});

  @override
  State<BusTicketCard> createState() => _BusTicketCardState();
}

class _BusTicketCardState extends State<BusTicketCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: _isHovering
              ? Border.all(color: const Color(0xFFFF9838), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              'bus-school.png',
              width: 80,
              height: 80,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.directions_bus,
                size: 80,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Round : ${widget.round}",
                    style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Station : Ban Pong - Nakhon Pathom",
                    style: TextStyle(color: Colors.grey[700], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Time : ${widget.time}",
                    style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Price : 20 Bath",
                    style: TextStyle(color: Colors.grey[700], fontSize: 14),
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
