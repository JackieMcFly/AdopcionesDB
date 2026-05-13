import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:adopcionesdb/model/mascota.dart';
import 'package:adopcionesdb/model/class/formscreen.dart';

class ImageScreen extends StatefulWidget {
  final Mascota? mascotaParaEditar;

  const ImageScreen({super.key, this.mascotaParaEditar});

  @override
  State<StatefulWidget> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  Uint8List? _imageBytes;
  bool _isUploading = false;

  final supabase = Supabase.instance.client;

  bool get _isEditing => widget.mascotaParaEditar != null;

  Future<void> pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() {
      _imageFile = image;
      _imageBytes = bytes;
    });
  }

  Future<void> uploadFile() async {
    if (_imageFile == null || _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero selecciona una imagen')),
      );
      return;
    }

    setState(() => _isUploading = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      //si editamos, primero borramos la imagen anterior del Storage
      if (_isEditing && widget.mascotaParaEditar!.imagen.isNotEmpty) {
        try {
          final uri = Uri.parse(widget.mascotaParaEditar!.imagen);
          final segments = uri.pathSegments;
          final bucketIndex = segments.indexOf('Imagenes_mascota');
          if (bucketIndex != -1 && bucketIndex + 1 < segments.length) {
            final oldPath = segments.sublist(bucketIndex + 1).join('/');
            await supabase.storage.from('Imagenes_mascota').remove([oldPath]);
          }
        } catch (_) {
          //si falla al borrar la anterior, continuamos con la nueva
        }
      }

      //subir nueva imagen
      final fileName = '${DateTime.now().microsecondsSinceEpoch}_${_imageFile!.name}';
      await supabase.storage
          .from('Imagenes_mascota')
          .uploadBinary(
        'imamascota/$fileName',
        _imageBytes!,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
      );

      final publicUrl = supabase.storage
          .from('Imagenes_mascota')
          .getPublicUrl('imamascota/$fileName');

      messenger.showSnackBar(
        const SnackBar(
          content: Text('✅ Imagen subida con éxito'),
          backgroundColor: Color(0xFF6C63FF),
          duration: Duration(seconds: 1),
        ),
      );

      await Future.delayed(const Duration(seconds: 1));

      //devuelve al FormScreen, manteniendo los datos si es edición
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => FormScreen(
            mascota: widget.mascotaParaEditar, // null = Create, objeto = Update
            urlImagen: publicUrl,
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('❌ Error al subir: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Cambiar imagen' : 'Registrar mascota'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Flexible(
              child: Center(
                child: _imageBytes == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    //en edición mostramos la imagen actual como referencia
                    if (_isEditing)
                      Column(
                        children: [
                          const Text('Imagen actual:',
                              style: TextStyle(color: Colors.grey)),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              widget.mascotaParaEditar!.imagen,
                              height: 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Selecciona una nueva imagen:',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      )
                    else ...[
                      const Icon(Icons.pets, size: 80, color: Color(0xFF6C63FF)),
                      const SizedBox(height: 12),
                      const Text('No hay imagen seleccionada',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ],
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_imageBytes!, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : () => pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('Galería'),
                ),
                ElevatedButton.icon(
                  onPressed: _isUploading ? null : () => pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Cámara'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : uploadFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                  ),
                  child: _isUploading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                      : const Text('Subir imagen'),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
