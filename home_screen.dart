import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import 'location_service.dart';
import 'totalpoint_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();

  Position? _currentPosition;
  String _currentAddress = "Fetching location data...";
  int _totalPoints = 0;
  double _distanceToFair = 0.0;
  bool _isAtFair = false;

  final String fairName = "Education Fair @ Southern UC";
  final LatLng fairLocation = const LatLng(1.5342, 103.6811);
  final int fairPoints = 50;
  final double fairRadius = 300.0; 

  @override
  void initState() {
    super.initState();
    _loadTotalPoints();
    _initializeLocation();
  }

  Future<void> _loadTotalPoints() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalPoints = prefs.getInt('total_points') ?? 0;
    });
  }

  Future<void> _initializeLocation() async {
    setState(() {
      _currentAddress = "Locating...";
    });

    try {
      Position? position = await _locationService.getCurrentLocation().timeout(
        const Duration(seconds: 3),
      );

      if (position != null) {
        String address = await _locationService.getAddressFromLatLng(
            position.latitude, position.longitude);

        double distance = _locationService.calculateDistance(
            position.latitude, position.longitude,
            fairLocation.latitude, fairLocation.longitude);

        setState(() {
          _currentPosition = position;
          _currentAddress = address;
          _distanceToFair = distance;
          _isAtFair = distance <= fairRadius;
        });

        _mapController.move(LatLng(position.latitude, position.longitude), 16.0);
      } else {
        _setMockLocation(); 
      }
    } catch (e) {
      _setMockLocation(); 
    }
  }

  void _setMockLocation() {
    setState(() {
      _currentPosition = Position(
        latitude: 1.5342, 
        longitude: 103.6811, 
        timestamp: DateTime.now(),
        accuracy: 1, altitude: 1, heading: 1, speed: 1, speedAccuracy: 1, altitudeAccuracy: 1, headingAccuracy: 1,
      );
      _currentAddress = "Southern University College (Mock)";
      _distanceToFair = 0.0;
      _isAtFair = true; 
    });
    
    _mapController.move(LatLng(_currentPosition!.latitude, _currentPosition!.longitude), 16.0);
  }

  Future<void> _joinFair() async {
    if (!_isAtFair) return;

    final prefs = await SharedPreferences.getInstance();
    
    int newTotal = _totalPoints + fairPoints;
    await prefs.setInt('total_points', newTotal);

    List<String> history = prefs.getStringList('fair_history') ?? [];
    String timestamp = DateFormat('yyyy-MM-dd – kk:mm').format(DateTime.now());
    history.add("$fairName|$fairPoints|$timestamp");
    await prefs.setStringList('fair_history', history);

    setState(() {
      _totalPoints = newTotal;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Center(child: Text("Successfully joined the fair! Points added."))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EduFair Tracker'),
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: fairLocation,
              initialZoom: 16.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.edufair',
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: fairLocation,
                    radius: fairRadius,
                    useRadiusInMeter: true, 
                    color: Colors.blue.withOpacity(0.15), 
                    borderStrokeWidth: 1.5,
                    borderColor: Colors.blue,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: fairLocation,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.school, color: Colors.red, size: 30),
                  ),

                  if (_currentPosition != null)
                    Marker(
                      point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                      width: 30, 
                      height: 30,
                      child: Center(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white, 
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12, 
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          padding: const EdgeInsets.all(4), 
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.blue, 
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _currentAddress,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 20),
                  
                  Text('Nearest Fair: $fairName', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Distance: ${_distanceToFair.toStringAsFixed(2)} meters'),
                  
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        _isAtFair ? 'At Fair' : 'Not At Fair',
                        style: TextStyle(
                          color: _isAtFair ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  Text(
                    'Total Points Earned: $_totalPoints',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),

                  SizedBox(
                    height: 45,
                    child: MaterialButton(
                      onPressed: _isAtFair ? _joinFair : null,
                      color: Colors.lightBlue,
                      disabledColor: Colors.grey.shade400,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: const Text('Join Fair', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 45,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const TotalPointScreen()),
                        ).then((_) => _loadTotalPoints());
                      },
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Colors.lightBlue),
                      ),
                      child: const Text('View History', style: TextStyle(color: Colors.lightBlue, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
