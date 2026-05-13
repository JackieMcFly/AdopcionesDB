import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:adopcionesdb/model/mascota.dart';
import 'package:adopcionesdb/model/class/cards.dart';
import 'package:adopcionesdb/model/class/imagescreen.dart';
import 'package:adopcionesdb/model/class/busquedamascota.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  //datos
  Future<List<Mascota>> _consultarMascotas(String estado) async {
    final supabase = Supabase.instance.client;
    final response = await supabase
        .from('mascotas')
        .select()
        .eq('estado', estado);
    return (response as List).map((item) => Mascota.fromMap(item)).toList();
  }

  //navegación
  void _ejecutarBusqueda() {
    showSearch(
      context: context,
      delegate: BusquedaMascota(),
    );
  }

  void _irARegistrar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ImageScreen()),
    ).then((_) => setState(() {})); // refresca al volver
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      _ejecutarBusqueda();
      return;
    }
    if (index == 2) {
      _irARegistrar();
      return;
    }
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text('Adopta una huella 🐾',
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF8E85FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pets, size: 56, color: Colors.white),
                  SizedBox(height: 10),
                  Text('Adopta y deja huella',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home, color: Color(0xFF6C63FF)),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 0);
              },
            ),

            ListTile(
              leading: const Icon(Icons.search, color: Color(0xFF6C63FF)),
              title: const Text('Buscar mascota'),
              onTap: () {
                Navigator.pop(context);
                _ejecutarBusqueda();
              },
            ),

            ListTile(
              leading: const Icon(Icons.add_circle, color: Color(0xFF6C63FF)),
              title: const Text('Registrar mascota'),
              onTap: () {
                Navigator.pop(context);
                _irARegistrar();
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('PELIGRO, NO TOCAR! ⚠️'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Adopta una Huella',
                  applicationVersion: '777',
                  applicationLegalese: '21041430 - Juan Manuel Flores Alvarado',
                );
              },
            ),
          ],
        ),
      ),

      //body
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text('Mascotas en adopción',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: FutureBuilder<List<Mascota>>(
                future: _consultarMascotas('adopcion'),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final mascotas = snapshot.data ?? [];
                  if (mascotas.isEmpty) {
                    return const Center(
                        child: Text('No hay mascotas en adopción'));
                  }
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: mascotas.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 160,
                        margin: const EdgeInsets.only(right: 12),
                        child: MascotaCard(mascota: mascotas[index]),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            Text('Mascotas extraviadas',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Mascota>>(
                future: _consultarMascotas('extraviado'),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final mascotas = snapshot.data ?? [];
                  if (mascotas.isEmpty) {
                    return const Center(
                        child: Text('No hay mascotas extraviadas'));
                  }
                  return GridView.builder(
                    itemCount: mascotas.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, index) {
                      return MascotaCard(mascota: mascotas[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        indicatorColor: const Color(0xFF6C63FF).withOpacity(0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF6C63FF)),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search, color: Color(0xFF6C63FF)),
            label: 'Buscar',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle, color: Color(0xFF6C63FF)),
            label: 'Registrar',
          ),
        ],
      ),
    );
  }
}