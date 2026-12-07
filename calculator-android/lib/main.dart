import 'package:flutter/material.dart';
import 'screens/standard_screen.dart';
import 'screens/scientific_screen.dart';
import 'screens/programmer_screen.dart';
import 'screens/date_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/history_screen.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A5F), brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A5F), brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _titles = ['Standard', 'Scientific', 'Programmer', 'Tanggal', 'Konverter', 'Riwayat'];
  static const _pages = [
    StandardScreen(),
    ScientificScreen(),
    ProgrammerScreen(),
    DateScreen(),
    ConverterScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E3A5F)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.calculate, color: Colors.white, size: 36),
                  SizedBox(height: 8),
                  Text('Kalkulator', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  Text('Tiruan Windows Calculator (MIT)', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            for (var i = 0; i < _titles.length; i++)
              ListTile(
                leading: Icon([Icons.calculate, Icons.science, Icons.code, Icons.calendar_today, Icons.swap_horiz, Icons.history][i]),
                title: Text(_titles[i]),
                selected: _index == i,
                onTap: () { setState(() => _index = i); Navigator.pop(context); },
              ),
            const Divider(),
            const ListTile(
              title: Text('Versi 1.0.0', style: TextStyle(fontSize: 12)),
              subtitle: Text('Konverter mata uang tidak tersedia — butuh API kurs live.\nGrafik tidak tersedia — engine grafik Microsoft proprietary.', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
      ),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index > 3 ? 0 : _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calculate), label: 'Standard'),
          NavigationDestination(icon: Icon(Icons.science), label: 'Scientific'),
          NavigationDestination(icon: Icon(Icons.code), label: 'Programmer'),
          NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'Konverter'),
        ],
      ),
    );
  }
}
