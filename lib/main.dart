// pubspec.yaml (tambahkan dependencies ini)
/*
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^2.25.4
  firebase_database: ^10.4.0
*/

// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cat Temperature Monitor',
      theme: ThemeData(primarySwatch: Colors.orange),
      home: CatTemperatureScreen(),
    );
  }
}

class CatTemperatureScreen extends StatefulWidget {
  @override
  _CatTemperatureScreenState createState() => _CatTemperatureScreenState();
}

class _CatTemperatureScreenState extends State<CatTemperatureScreen> {
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref("kucing");

  String catName = "Loading...";
  double temperature = 0.0;

  @override
  void initState() {
    super.initState();

    dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        setState(() {
          catName = data['nama'] ?? "No Name";
          temperature = (data['suhu'] ?? 0).toDouble();
        });
      }
    });
  }

  Color getTempColor(double temp) {
    if (temp < 38) return Colors.blue;
    if (temp <= 39.2) return Colors.green;
    return Colors.red;
  }

  String getTempStatus(double temp) {
    if (temp < 37.5) return "Dingin 🥶";
    if (temp <= 39.2) return "Normal 😺";
    return "Panas 😿";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[50],
      appBar: AppBar(
        title: Text("🐾Cat Temperature Monitor"),
        centerTitle: true,
      ),
      body: Center(
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "🐱 $catName",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 20),
                Icon(Icons.pets, size: 80, color: Colors.orange),
                SizedBox(height: 20),
                Text(
                  "${temperature.toStringAsFixed(1)} °C",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: getTempColor(temperature),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  getTempStatus(temperature),
                  style: TextStyle(fontSize: 18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/*
Struktur Firebase Realtime Database:

kucing:
  nama: "Milo"
  suhu: 38.5

*/
