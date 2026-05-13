import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:adopcionesdb/model/mascota.dart';
import 'package:adopcionesdb/model/class/formscreen.dart';
import 'package:adopcionesdb/model/class/homescreen.dart';

class MascotaCard extends StatelessWidget {
  final Mascota mascota;

  const MascotaCard({super.key, required this.mascota});

  //Delete
  Future<void> _eliminarMascota(BuildContext context) async {
    //preguntamos antes de eliminar por completo
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar mascota?'),
        content: Text('¿Seguro que deseas eliminar a ${mascota.nombre}? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final supabase = Supabase.instance.client;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      //primero: eliminamos imagen del Storage si existe
      if (mascota.imagen.isNotEmpty) {
        try {
          final uri = Uri.parse(mascota.imagen);
          final segments = uri.pathSegments;
          final bucketIndex = segments.indexOf('Imagenes_mascota');
          if (bucketIndex != -1 && bucketIndex + 1 < segments.length) {
            final filePath = segments.sublist(bucketIndex + 1).join('/');
            await supabase.storage
                .from('Imagenes_mascota')
                .remove([filePath]);
          }
        } catch (_) {
        }
      }

      //segundo: eliminamos registro de la tabla
      await supabase
          .from('mascotas')
          .delete()
          .eq('id', mascota.id!);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('🗑️ Mascota eliminada'),
          backgroundColor: Colors.red,
        ),
      );

      //reload HomeScreen
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Error al eliminar: $e')),
      );
    }
  }

  //Edit (Editar, no Edith, mi novia de primaria :c)
  void _editarMascota(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormScreen(
          mascota: mascota,
          urlImagen: mascota.imagen, //imagen precargada
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //imagen con botón eliminar
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    mascota.imagen,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, _) =>
                    const Center(child: Icon(Icons.image_not_supported)),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.red.withOpacity(0.85),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.delete, color: Colors.white, size: 16),
                      onPressed: () => _eliminarMascota(context),
                    ),
                  ),
                ),
              ],
            ),
          ),

          //botón editar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mascota.nombre,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text('${mascota.tipo} · ${mascota.edad} años',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF6C63FF)),
                  onPressed: () => _editarMascota(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}