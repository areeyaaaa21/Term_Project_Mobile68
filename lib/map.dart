import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'search_page.dart'; // หน้าค้นหา
import 'station.dart'; // หน้า Bookmark
import 'notice.dart'; // หน้าแจ้งเตือน

// --- ใส่ API Key ของคุณตรงนี้ ---
const String googleMapsApiKey = "AIzaSyCXOO4Mn9RW5HgzYSO85jj24FHcR8Yd3xQ";

class MapDetailPage extends StatefulWidget {
  final String round;
  final String time;

  const MapDetailPage({super.key, required this.round, required this.time});

  @override
  State<MapDetailPage> createState() => _MapDetailPageState();
}

class _MapDetailPageState extends State<MapDetailPage> {
  final Completer<GoogleMapController> _controller = Completer();

  // พิกัด: บ้านโป่ง - นครปฐม
  static const LatLng sourceLocation = LatLng(13.8140, 99.8781);
  static const LatLng destLocation = LatLng(13.8196, 100.0373);

  List<LatLng> polylineCoordinates = [];
  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      _setMarkers();
      _getPolyline();
    }
  }

  void _setMarkers() {
    markers.add(
      const Marker(
        markerId: MarkerId("source"),
        position: sourceLocation,
        infoWindow: InfoWindow(title: "Ban Pong (Start)"),
        icon: BitmapDescriptor.defaultMarker,
      ),
    );

    markers.add(
      Marker(
        markerId: const MarkerId("destination"),
        position: destLocation,
        infoWindow: const InfoWindow(
          title: "Nakhon Pathom (30 min)",
          snippet: "Distance: 22 km",
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
    );
    if (mounted) setState(() {});
  }

  void _getPolyline() async {
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: googleMapsApiKey,
      request: PolylineRequest(
        origin: PointLatLng(sourceLocation.latitude, sourceLocation.longitude),
        destination: PointLatLng(destLocation.latitude, destLocation.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.status == 'OK' && result.points.isNotEmpty) {
      for (var point in result.points) {
        polylineCoordinates.add(LatLng(point.latitude, point.longitude));
      }
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      appBar: AppBar(
        title: const Text('BusWay', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFFFF9838),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          _buildHeaderInfo(),
          _buildTicketCard(),
          const SizedBox(height: 10),

          // --- ส่วนแสดงแผนที่ ---
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey, width: 1)),
              ),
              child:
                  (kIsWeb ||
                      defaultTargetPlatform == TargetPlatform.android ||
                      defaultTargetPlatform == TargetPlatform.iOS)
                  ? GoogleMap(
                      mapType: MapType.normal,
                      initialCameraPosition: const CameraPosition(
                        target: sourceLocation,
                        zoom: 11.5,
                      ),
                      markers: markers,
                      polylines: {
                        Polyline(
                          polylineId: const PolylineId("route"),
                          points: polylineCoordinates,
                          color: Colors.blue,
                          width: 6,
                        ),
                      },
                      onMapCreated: (GoogleMapController controller) {
                        _controller.complete(controller);
                        controller.showMarkerInfoWindow(
                          const MarkerId("destination"),
                        );
                      },
                    )
                  : Image.network(
                      'https://i.imgur.com/XyZ1kM8.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                            child: Text("Map not supported on Desktop"),
                          ),
                    ),
            ),
          ),
        ],
      ),
      // ใน build...
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // ให้ highlight ที่รูปรถ (Bus) เพราะแผนที่คือส่วนของรถ
        onTap: (index) {
          if (index == 0) {
            // ถ้าอยู่หน้า Map แล้วกดรูปรถซ้ำ ให้กลับไปหน้าค้นหา (SearchPage)
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchPage()),
            );
          } else if (index == 1) {
            // ไปหน้า Saved
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SavedStationsPage(),
              ),
            );
          } else if (index == 2) {
            // ไปหน้า Notifications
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

  // --- แก้ไขส่วนนี้: จัด Layout ให้เหมือนหน้า Search ---
  Widget _buildHeaderInfo() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Icon (เหมือนหน้า Search)
          Column(
            children: [
              const SizedBox(height: 15),
              const Icon(Icons.my_location, color: Colors.blueAccent, size: 24),
              Container(width: 2, height: 40, color: Colors.grey[300]),
              const Icon(Icons.location_on, color: Colors.red, size: 24),
            ],
          ),
          const SizedBox(width: 15),

          // Input Fields (ปรับให้เหมือนหน้า Search เป๊ะๆ)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end, // จัดปุ่มชิดขวา
              children: [
                // กล่อง 1: Current location
                _buildStaticInputBox("Current location"),

                const SizedBox(height: 15),

                // กล่อง 2: Ban Pong (ไม่มีปุ่ม Search มาเบียดแล้ว)
                _buildStaticInputBox("Ban Pong, Ratchaburi"),

                const SizedBox(height: 15),

                // ปุ่ม Search (ย้ายลงมาข้างล่าง เพื่อให้กล่องบนขนาดเท่ากัน)
                Container(
                  width: 120, // ความกว้างเท่าหน้า Search
                  height: 45, // ความสูงเท่าหน้า Search
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9838),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "search",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFFF9838), width: 2),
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

  Widget _buildStaticInputBox(String text) {
    return Container(
      height: 50, // แก้ไขความสูงเป็น 50 ให้เท่ากับหน้า Search (เดิม 45)
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      alignment: Alignment.centerLeft,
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
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
      ),
    );
  }
}
