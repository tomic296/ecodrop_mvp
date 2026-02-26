import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Flasomat {
  final String id;
  final String naslov;
  final String adresa;
  final String status;
  final String opis;
  final String slikaUrl;
  final LatLng koordinate;

  Flasomat({
    required this.id, required this.naslov, required this.adresa, required this.status, required this.opis, required this.slikaUrl, required this.koordinate,});
}

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController mapController;
  final CameraPosition _kInitialPosition = const CameraPosition(
    target: LatLng(44.77289210469923, 20.475173150293696),
    zoom: 14.5,
  );

  final List<Flasomat> lokacije = [
    Flasomat(id: "fon", naslov: "Flašomat FON", adresa: "Jove Ilića 154",status: "Aktivan", opis: 'Nalazi se kod glavnog ulaza u fakultet, pored automata za kafu.', slikaUrl: 'assets/fon.png', koordinate: const LatLng(44.77289210469923, 20.475173150293696),),
    Flasomat(id: "4april", naslov: "Flašomat 4. April", adresa: "Vojvode Stepe 320", status: "Skoro pun", opis: 'Smešten unutar dvorišta studentskog doma, odmah pored sportskih terena.', slikaUrl: 'assets/4april.png', koordinate: const LatLng(44.763418356860164, 20.483126278617974),),
    Flasomat(id: "maxi44", naslov: "Flašomat Maxi 44", adresa: "Bulevar Oslobođenja 44", status: "Aktivan", opis: 'Nalazi se ispred glavnog ulaza u Maxi objekat.', slikaUrl: 'assets/maxi.png', koordinate: const LatLng(44.78459844887596, 20.465496286860873),),
  ];

  Set<Marker> _generisiMarkere() {
    return lokacije.map((f) {
      return Marker(
        markerId: MarkerId(f.id),
        position: f.koordinate,
        icon: BitmapDescriptor.defaultMarkerWithHue(f.status == "Aktivan" ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueOrange,),
        onTap: () => _prikaziInfo(context, f),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        initialCameraPosition: _kInitialPosition,
        onMapCreated: (GoogleMapController controller) {
          mapController = controller;
        },
        markers: _generisiMarkere(),
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        mapType: MapType.normal,
        zoomControlsEnabled: false,
      ),
    );
  }

  void _prikaziInfo(BuildContext context, Flasomat f) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              height: 5, width: 50,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  f.slikaUrl,
                  height: 180, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 180, color: Colors.green[50],
                    child: const Icon(Icons.image_not_supported, size: 50, color: Colors.green),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(f.naslov, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color.fromRGBO(21, 110, 12, 1))),
                        _statusBadge(f.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 5),
                        Text(f.adresa, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text("O lokaciji", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text(f.opis, style: TextStyle(color: Colors.grey[700], height: 1.4)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(21, 110, 12, 1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _prikaziDialogZaReciklazu(context);
                        },
                        child: const Text("ZAPOČNI RECIKLAŽU", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    bool isAktivan = status == "Aktivan";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAktivan ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status, 
        style: TextStyle(color: isAktivan ? Colors.green : Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)
      ),
    );
  }

  void _prikaziDialogZaReciklazu(BuildContext context) {
    final TextEditingController petController = TextEditingController();
    final TextEditingController limenkeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Unesite ambalažu", 
          style: TextStyle(color: Color.fromRGBO(21, 110, 12, 1), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: limenkeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Broj limenki",
                prefixIcon: Padding(padding: EdgeInsets.all(12.0),
                child: FaIcon(FontAwesomeIcons.whiskeyGlass, color: Colors.grey, size: 20)),
              ),
            ),
            TextField(
              controller: petController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Broj PET boca",
                prefixIcon: Padding(
                padding: EdgeInsets.all(12.0),
                child: FaIcon(FontAwesomeIcons.bottleWater, color: Colors.blue, size: 20)),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Odustani", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromRGBO(21, 110, 12, 1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            onPressed: () async {
              int pet = int.tryParse(petController.text) ?? 0;
              int limenke = int.tryParse(limenkeController.text) ?? 0;
              
              if (pet > 0 || limenke > 0) {
                await _azurirajPoeneUBazi(pet, limenke);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Uspešno ste reciklirali! Dobili ste ${(pet * 1.5 + limenke * 2)} eko-poena."),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("Potvrdi", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _azurirajPoeneUBazi(int pet, int limenke) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final docRef = FirebaseFirestore.instance.collection('korisnici').doc(user.uid);
      
      double noviPoeni = (pet * 1.5) + (limenke * 2);

      await docRef.update({
        'poeni': FieldValue.increment(noviPoeni),
        'reciklirano_ambalaza': FieldValue.increment(1),
        'broj_pet': FieldValue.increment(pet),
        'broj_limenki': FieldValue.increment(limenke),
      });
    }
  }
}