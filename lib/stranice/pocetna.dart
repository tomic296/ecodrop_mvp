import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'mapa.dart'; 
import 'profil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeDashboard(),
    MapScreen(),     
    ProfileScreen(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(241, 255, 240, 1),
      appBar: AppBar(
        title: const Text("EcoDrop", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color.fromRGBO(226, 255, 224, 1),
        foregroundColor: const Color.fromRGBO(21, 110, 12, 1),
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),

      body: _screens[_currentIndex],

      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(25, 0, 25, 30),
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_rounded, "Početna"),
            _buildNavItem(1, Icons.map_rounded, "Mapa"),
            _buildNavItem(2, Icons.person_rounded, "Profil"),
          ],
        ),
      ),
    );
  }
  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _currentIndex == index;
    Color activeColor = const Color.fromRGBO(21, 110, 12, 1);

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? activeColor : Colors.grey[400],
            size: 28,
          ),
          if (isSelected)
            Text(
              label,
              style: TextStyle(
                color: activeColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}

class HomeDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('korisnici').doc(user?.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.green));
        }

        if (!snapshot.hasData || snapshot.data?.data() == null) {
          return const Center(child: Text("Greška pri učitavanju podataka"));
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;

        num poeni = data['poeni'] ?? 0;
        int ambalaze = data['reciklirano_ambalaza'] ?? 0;
        int brojLimenki = data['broj_limenki'] ?? 0;
        int brojPet = data['broj_pet'] ?? 0;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Zdravo, ${data['ime']}! 👋",
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Color.fromRGBO(21, 110, 12, 1),
                  ),
                ),
                const Text(
                  "Tvoj eko-učinak na jednom mestu",
                  style: TextStyle(fontSize: 16, color: Color.fromRGBO(123, 140, 101, 1)),
                ),
                const SizedBox(height: 40),

                Row(
                  children: [
                    _buildStatCard(
                      label: "Limenka",
                      value: brojLimenki.toString(),
                      icon: FontAwesomeIcons.whiskeyGlass,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 15),
                    _buildStatCard(
                      label: "PET boca",
                      value: brojPet.toString(),
                      icon: FontAwesomeIcons.bottleWater, 
                      color: Colors.blue,
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                _buildStatCard(
                  label: "Ukupan broj reciklaža",
                  value: ambalaze.toString(),
                  icon: Icons.recycling_rounded,
                  color: Colors.green,
                  isFullWidth: true,
                ),
                const SizedBox(height: 15),

                _buildStatCard(
                  label: "Ukupan broj poena",
                  value: poeni is int ? poeni.toString() : poeni.toStringAsFixed(1),
                  icon: Icons.stars_rounded,
                  color: Colors.orange,
                  isFullWidth: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    bool isFullWidth = false,
  }) {
    Widget card = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: isFullWidth ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: isFullWidth ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Text(
                value,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color),
              ),
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ],
      ),
    );

    return isFullWidth ? SizedBox(width: double.infinity, child: card) : Expanded(child: card);
  }
}