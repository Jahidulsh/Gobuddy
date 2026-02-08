import 'package:flutter/material.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // Logic: User kichu likhche kina track rakhar jonno variable
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1CB5D1), Color(0xFF4CAF50)], // Gradient based on Search Global.jpg
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- SEARCH BAR SECTION ---
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: TextField(
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value; // Type korle value update hobe
                            });
                          },
                          decoration: const InputDecoration(
                            icon: Icon(Icons.search, color: Colors.black54),
                            hintText: "Search District",
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- DYNAMIC CONTENT SECTION ---
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _searchQuery.isEmpty
                      ? _buildDefaultView() // Search bar khali thakle ager UI dekhabe
                      : _buildTrendySearchView(), // Type korle trendy search dekhabe
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 1. DEFAULT VIEW: Pic-e mark dewa jinish gulo (Nearby, Recent, Recommended)
  Widget _buildDefaultView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nearby
        ListTile(
          leading: const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.location_on, color: Colors.black)),
          title: const Text("Search places nearby", style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text("Current location - Matara", style: TextStyle(color: Colors.black54)),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 30),
        const Text("Recently Search", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        _buildItemRow("Sri Dalada Maligawa, Kandy", Icons.access_time),
        _buildItemRow("Sigiriya, Dambulla", Icons.access_time),

        const SizedBox(height: 30),
        const Text("Recommended", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Row(
          children: [
            _buildCard("Nine Arches Bridge", "assets/bridge.jpg"),
            const SizedBox(width: 15),
            _buildCard("Ambuluwawa", "assets/tower.jpg"),
          ],
        ),
      ],
    );
  }

  // 2. TRENDY SEARCH VIEW: Shudhu type korle eita dekhabe
  Widget _buildTrendySearchView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Trendy Search", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        // Trendy result list
        _buildItemRow("Ella Rock", Icons.trending_up),
        _buildItemRow("Mirissa Beach", Icons.trending_up),
        _buildItemRow("Nuwara Eliya Tea Garden", Icons.trending_up),
        _buildItemRow("Galle Fort", Icons.trending_up),
      ],
    );
  }

  // --- Helper Widgets ---
  Widget _buildItemRow(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: Colors.black54),
          const SizedBox(width: 15),
          Text(title, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          const Icon(Icons.north_west, color: Colors.black54, size: 18),
        ],
      ),
    );
  }

  Widget _buildCard(String title, String img) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.asset(img, height: 120, width: double.infinity, fit: BoxFit.cover)),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}