import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TotalPointScreen extends StatefulWidget {
  const TotalPointScreen({super.key});

  @override
  State<TotalPointScreen> createState() => _TotalPointScreenState();
}

class _TotalPointScreenState extends State<TotalPointScreen> {
  List<String> _historyList = [];
  int _totalPoints = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _historyList = prefs.getStringList('fair_history') ?? [];
      _totalPoints = prefs.getInt('total_points') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Participation History'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0),
            color: Colors.blue.shade100,
            child: Text(
              'Total Lifetime Points: $_totalPoints',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: _historyList.isEmpty
                ? const Center(child: Text('No participation history found.'))
                : ListView.builder(
                    itemCount: _historyList.length,
                    itemBuilder: (context, index) {
                      // Data is saved as "Name|Points|Timestamp"
                      List<String> data = _historyList[index].split('|');
                      if (data.length != 3) return const SizedBox();

                      String name = data[0];
                      String points = data[1];
                      String timestamp = data[2];

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Icon(Icons.event_available, color: Colors.white),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Joined on: $timestamp'),
                          trailing: Text('+$points pts', 
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}