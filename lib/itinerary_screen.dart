import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'search_screen.dart'; // Import SearchScreen to use Discover feature

// Activity Model to store name and cost
class Activity {
  String name;
  double cost;
  Activity({required this.name, required this.cost});
}

class ItineraryScreen extends StatefulWidget {
  final DateTime startDate;
  final DateTime endDate;

  const ItineraryScreen({super.key, required this.startDate, required this.endDate});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  // Map to store list of activities for each day
  final Map<int, List<Activity>> _dayPlans = {};

  // Animated Background Variables
  List<Color> _colorList = [const Color(0xFF1CB5D1), const Color(0xFF4CAF50)];
  Alignment _begin = Alignment.topLeft;
  Alignment _end = Alignment.bottomRight;

  @override
  void initState() {
    super.initState();
    _initializeData();
    // Background Animation Timer
    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _colorList = _colorList.reversed.toList();
          _begin = _begin == Alignment.topLeft ? Alignment.bottomLeft : Alignment.topLeft;
          _end = _end == Alignment.bottomRight ? Alignment.topRight : Alignment.bottomRight;
        });
      }
    });
  }

  void _initializeData() {
    int dayCount = widget.endDate.difference(widget.startDate).inDays + 1;
    for (int i = 1; i <= dayCount; i++) {
      _dayPlans[i] = [];
    }
  }

  // Calculate total cost for a specific day
  double _calculateDayTotal(int dayNumber) {
    return _dayPlans[dayNumber]!.fold(0, (sum, item) => sum + item.cost);
  }

  // --- LOGIC: DISCOVER/SEARCH AND ADD ---
  void _searchAndAddActivity(int dayNumber) async {
    // Navigate to SearchScreen and wait for result
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchScreen()),
    );

    // If SearchScreen returns a Map with 'name' and 'price'
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _dayPlans[dayNumber]!.add(Activity(
          name: result['name'],
          cost: double.parse(result['price'].toString()),
        ));
      });
    }
  }

  // --- LOGIC: MANUAL ADD ---
  void _manualAddActivity(int dayNumber) {
    TextEditingController _nameController = TextEditingController();
    TextEditingController _costController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Add Activity - Day $dayNumber"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(hintText: "What are you planning?")),
            const SizedBox(height: 10),
            TextField(
              controller: _costController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: "Estimated Cost", prefixText: "\$ "),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty && _costController.text.isNotEmpty) {
                setState(() {
                  _dayPlans[dayNumber]!.add(Activity(
                    name: _nameController.text,
                    cost: double.parse(_costController.text),
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  // --- LOGIC: SAVE TRIP ---
  void _saveFullTrip() {
    double grandTotal = 0;
    _dayPlans.forEach((key, value) => grandTotal += _calculateDayTotal(key));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [Icon(Icons.stars, color: Colors.orange), SizedBox(width: 10), Text("Trip Saved!")],
        ),
        content: Text("Your itinerary is ready!\nTotal estimated cost: \$${grandTotal.toStringAsFixed(0)}"),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Return to Home
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1CB5D1)),
            child: const Text("Awesome!", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int dayCount = widget.endDate.difference(widget.startDate).inDays + 1;
    String formattedRange = "${DateFormat('MMM d').format(widget.startDate)} - ${DateFormat('MMM d, y').format(widget.endDate)}";

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(seconds: 3),
        decoration: BoxDecoration(gradient: LinearGradient(begin: _begin, end: _end, colors: _colorList)),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, formattedRange),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: dayCount,
                  itemBuilder: (context, index) => _buildDayCard(index + 1),
                ),
              ),
              // Main Save Button
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _saveFullTrip,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: const Text("SAVE FULL ITINERARY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1CB5D1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String dateRange) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.arrow_back, color: Colors.white)),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 15),
              const Text("Plan Your Days", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 60),
            child: Text(dateRange, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(int dayNumber) {
    double total = _calculateDayTotal(dayNumber);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Day $dayNumber", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1CB5D1))),
              Text("Total: \$${total.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
            ],
          ),
          const Divider(height: 25),
          ..._dayPlans[dayNumber]!.map((act) => ListTile(
            leading: const Icon(Icons.check_circle, color: Colors.green, size: 20),
            title: Text(act.name),
            trailing: Text("\$${act.cost.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          )),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _manualAddActivity(dayNumber),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text("Manual"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _searchAndAddActivity(dayNumber),
                  icon: const Icon(Icons.search, size: 16),
                  label: const Text("Discover"),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D2A0), foregroundColor: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}