import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'search_screen.dart';
import 'trip_planning_screen.dart';
import 'budget_planner_screen.dart'; // Budget Planner import kora hoyeche
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _currentBottomIndex = 0;
  final DateTime tripDate = DateTime(2026, 2, 15);

  // Dummy Wallet Amount (Eita My Wallet theke dynamically asha dorkar)
  double myTotalWalletBudget = 5000.0;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  int get daysLeft => tripDate.difference(DateTime.now()).inDays;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: const Color(0xFF1CB5D1),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Column(
            children: [
              // 🔵 HEADER
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      backgroundImage: AssetImage("assets/profile.jpg"),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hello, ${user?.email?.split('@')[0] ?? "Traveler"} 👋",
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        const Text(
                          "Explore The World",
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchScreen()));
                      },
                      child: const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.search, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // 🔵 MAIN SECTION
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 30, left: 20, right: 20),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.teal : const Color(0xFFF3F5F9),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoCard(Icons.timer, "Trip Countdown", "$daysLeft Days Left", Colors.orange, () {}),
                        const SizedBox(height: 15),
                        _infoCard(Icons.cloud, "Current Weather", "28°C - Sunny", Colors.blue, () {}),
                        const SizedBox(height: 15),

                        // 💰 Budget Preview Card - Navigation Added
                        _infoCard(
                          Icons.account_balance_wallet,
                          "Remaining Budget",
                          "\$$myTotalWalletBudget", // Dynamic total budget
                          Colors.green,
                              () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BudgetPlannerScreen(walletBudget: myTotalWalletBudget),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 30),
                        _buildHeaderWithButton("Category", () {}),
                        const SizedBox(height: 15),
                        _buildCategoryRow(),

                        const SizedBox(height: 30),
                        _buildHeaderWithButton("Popular Destination", () {}),
                        const SizedBox(height: 15),
                        _buildPopularCard("Sigiriya", "Matale", "assets/sigiriya.png"),
                        _buildPopularCard("Sri Dalada Maligawa", "Kandy", "assets/kandy.jpg"),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // 🔵 BOTTOM NAVIGATION - All connections updated
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentBottomIndex,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const TripPlanningScreen()));
          } else if (index == 2) {
            // Index 2 Navigator - Budget Planner-e pathabe
            Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BudgetPlannerScreen(walletBudget: myTotalWalletBudget))
            );
          } else if (index == 4) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          } else {
            setState(() => _currentBottomIndex = index);
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF00AFA0),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Plan Trip"),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Budget"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Notifications"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  // 🔹 Updated Info Card with OnTap function
  Widget _infoCard(IconData icon, String title, String value, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap, // Click korle navigate korbe
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black12.withOpacity(0.05), blurRadius: 10)
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderWithButton(String title, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        TextButton(onPressed: onAction, child: const Text("View all →")),
      ],
    );
  }

  Widget _buildCategoryRow() {
    return Row(
      children: [
        _categoryChip("Mountain", Icons.terrain),
        _categoryChip("Waterfall", Icons.waterfall_chart),
        _categoryChip("River", Icons.water),
      ],
    );
  }

  Widget _categoryChip(String label, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Row(children: [Icon(icon, size: 18, color: Colors.teal), const SizedBox(width: 8), Text(label)]),
    );
  }

  Widget _buildPopularCard(String title, String loc, String img) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(img, width: 80, height: 80, fit: BoxFit.cover)),
          const SizedBox(width: 15),
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(loc, style: const TextStyle(color: Colors.blue)),
              ]),
        ],
      ),
    );
  }
}