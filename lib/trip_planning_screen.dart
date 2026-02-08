import 'package:flutter/material.dart';
import 'itinerary_screen.dart';

class TripPlanningScreen extends StatefulWidget {
  const TripPlanningScreen({super.key});

  @override
  State<TripPlanningScreen> createState() => _TripPlanningScreenState();
}

class _TripPlanningScreenState extends State<TripPlanningScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  double _currentBudget = 3000;
  String _selectedTravelType = "Solo";

  // --- UPDATED SAVED PLANS DATA STRUCTURE ---
  // Eikhane DateTime object gulo rakha hoyeche jeno ItineraryScreen e pathano jay
  List<Map<String, dynamic>> savedPlans = [
    {
      "destination": "Cox's Bazar",
      "start": DateTime(2026, 2, 12),
      "end": DateTime(2026, 2, 15),
    },
    {
      "destination": "Sylhet",
      "start": DateTime(2026, 3, 20),
      "end": DateTime(2026, 3, 25),
    },
  ];

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) _startDate = picked;
        else _endDate = picked;
      });
    }
  }

  // --- SAVED PLANS BOTTOM SHEET WITH VIEW LOGIC ---
  void _showSavedPlans(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Your Saved Plans", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Divider(),
                  savedPlans.isEmpty
                      ? const Padding(padding: EdgeInsets.all(20), child: Text("No saved plans yet!"))
                      : Expanded(
                    child: ListView.builder(
                      itemCount: savedPlans.length,
                      itemBuilder: (context, index) {
                        final plan = savedPlans[index];
                        return ListTile(
                          leading: const Icon(Icons.map_outlined, color: Color(0xFF1CB5D1)),
                          title: Text(plan["destination"], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("${plan["start"].toString().split(' ')[0]} to ${plan["end"].toString().split(' ')[0]}"),

                          // --- CLICK TO VIEW DAY BY DAY PLAN ---
                          onTap: () {
                            Navigator.pop(context); // Close Bottom Sheet
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ItineraryScreen(
                                  startDate: plan["start"],
                                  endDate: plan["end"],
                                ),
                              ),
                            );
                          },

                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () {
                              setState(() => savedPlans.removeAt(index));
                              setModalState(() {});
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350.0,
            pinned: true,
            leading: IconButton(
              icon: const CircleAvatar(backgroundColor: Colors.white70, child: Icon(Icons.arrow_back, color: Colors.black)),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                onPressed: () => _showSavedPlans(context),
                icon: const CircleAvatar(
                  backgroundColor: Colors.white70,
                  child: Icon(Icons.bookmark, color: Color(0xFF1CB5D1)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset("assets/trip_banner.jpg", fit: BoxFit.cover),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text("Plan Your Next Adventure",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1CB5D1))),
                  ),
                  const SizedBox(height: 25),

                  _buildInputBox(
                    label: "Destination",
                    child: const TextField(decoration: InputDecoration(hintText: "Your choice", border: InputBorder.none)),
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: _buildInputBox(
                          label: "Start Date",
                          onTap: () => _selectDate(context, true),
                          child: Text(_startDate == null ? "Select Date" : "${_startDate!.toLocal()}".split(' ')[0]),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildInputBox(
                          label: "End Date",
                          onTap: () => _selectDate(context, false),
                          child: Text(_endDate == null ? "Select Date" : "${_endDate!.toLocal()}".split(' ')[0]),
                        ),
                      ),
                    ],
                  ),

                  _buildInputBox(
                    label: "Budget Range",
                    child: Column(
                      children: [
                        Text("\$500 - ${_currentBudget.toInt()}"),
                        Slider(
                          value: _currentBudget,
                          min: 500, max: 10000,
                          activeColor: const Color(0xFF1CB5D1),
                          onChanged: (val) => setState(() => _currentBudget = val),
                        ),
                      ],
                    ),
                  ),

                  const Text("Travel Type", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTravelTypeButton("Solo", Icons.person_outline),
                      _buildTravelTypeButton("Family", Icons.family_restroom),
                      _buildTravelTypeButton("Friends", Icons.group),
                    ],
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (_startDate != null && _endDate != null) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ItineraryScreen(startDate: _startDate!, endDate: _endDate!)));
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1CB5D1), padding: const EdgeInsets.symmetric(vertical: 15)),
                      icon: const Text("Generate Itinerary", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      label: const Icon(Icons.airplanemode_active, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---
  Widget _buildInputBox({required String label, required Widget child, VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(15),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
            child: child,
          ),
        ),
      ],
    );
  }

  Widget _buildTravelTypeButton(String type, IconData icon) {
    bool isSelected = _selectedTravelType == type;
    return InkWell(
      onTap: () => setState(() => _selectedTravelType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1CB5D1) : Colors.transparent,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 18),
            const SizedBox(width: 5),
            Text(type, style: TextStyle(color: isSelected ? Colors.white : Colors.black)),
          ],
        ),
      ),
    );
  }
}