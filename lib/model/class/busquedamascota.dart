import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:adopcionesdb/model/mascota.dart';
import 'package:adopcionesdb/model/class/cards.dart';

class BusquedaMascota extends SearchDelegate<Mascota?> {
  BusquedaMascota() : super(searchFieldLabel: 'Buscar mascota...');

  Future<List<Mascota>> _buscar(String query) async {
    final supabase = Supabase.instance.client;
    final response = await supabase
        .from('mascotas')
        .select()
        .or('nombre.ilike.%$query%,tipo.ilike.%$query%');
    return (response as List).map((item) => Mascota.fromMap(item)).toList();
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildLista();

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('Escribe el nombre o tipo de mascota',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return _buildLista();
  }

  Widget _buildLista() {
    return FutureBuilder<List<Mascota>>(
      future: _buscar(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final resultados = snapshot.data ?? [];
        if (resultados.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pets, size: 64, color: Colors.grey),
                SizedBox(height: 12),
                Text('No se encontraron mascotas',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: resultados.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemBuilder: (context, index) {
            return MascotaCard(mascota: resultados[index]);
          },
        );
      },
    );
  }
}