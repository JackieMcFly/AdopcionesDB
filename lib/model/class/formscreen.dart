import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:adopcionesdb/model/mascota.dart';
import 'package:adopcionesdb/model/class/homescreen.dart';
import 'package:adopcionesdb/model/class/imagescreen.dart';

final supabase = Supabase.instance.client;

class FormScreen extends StatefulWidget {
  final Mascota? mascota;     // no valor = Create, con valor = Update
  final String? urlImagen;

  const FormScreen({super.key, this.mascota, this.urlImagen});

  @override
  State<FormScreen> createState() => _FormScreen();
}

class _FormScreen extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  final nombreController = TextEditingController();
  final tipoController = TextEditingController();
  final edadController = TextEditingController();
  final descripcionController = TextEditingController();

  String _estadoSeleccionado = 'adopcion';
  String? urlImagen;

  //lo declaramos true si estamos editando una mascota existente
  bool get _isEditing => widget.mascota != null;

  @override
  void initState() {
    super.initState();
    urlImagen = widget.urlImagen;

    //si editamos, rellenamos los campos con datos actuales
    if (_isEditing) {
      final m = widget.mascota!;
      nombreController.text = m.nombre;
      tipoController.text = m.tipo;
      edadController.text = m.edad.toString();
      descripcionController.text = m.descripcion;
      _estadoSeleccionado = m.estado;
    }
  }

  @override
  void dispose() {
    nombreController.dispose();
    tipoController.dispose();
    edadController.dispose();
    descripcionController.dispose();
    super.dispose();
  }

  //Create
  Future<void> _insertarMascota() async {
    await supabase.from('mascotas').insert({
      'nombre': nombreController.text,
      'tipo': tipoController.text,
      'edad': int.tryParse(edadController.text) ?? 0,
      'imagen': urlImagen,
      'descripcion': descripcionController.text,
      'estado': _estadoSeleccionado,
    });
  }

  //Update
  Future<void> _actualizarMascota() async {
    await supabase.from('mascotas').update({
      'nombre': nombreController.text,
      'tipo': tipoController.text,
      'edad': int.tryParse(edadController.text) ?? 0,
      'imagen': urlImagen,
      'descripcion': descripcionController.text,
      'estado': _estadoSeleccionado,
    }).eq('id', widget.mascota!.id!);
  }

  //manda a ImageScreen para cambiar imagen en edición de la mascota
  void _cambiarImagen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageScreen(mascotaParaEditar: widget.mascota),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar ${widget.mascota!.nombre}' : 'Registrar mascota'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                _isEditing ? 'Actualizar datos' : 'Datos de la mascota',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Imagen
              if (urlImagen != null)
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        urlImagen!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_isEditing)
                      TextButton.icon(
                        onPressed: _cambiarImagen,
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Cambiar imagen'),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),

              TextFormField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
                validator: validarNombre,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: tipoController,
                decoration: const InputDecoration(
                  labelText: 'Tipo (Perro / Gato)',
                  border: OutlineInputBorder(),
                ),
                validator: validarNombre,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: edadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Edad',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: _estadoSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Estado',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'adopcion', child: Text('En adopción')),
                  DropdownMenuItem(value: 'extraviado', child: Text('Extraviado')),
                ],
                onChanged: (value) => setState(() => _estadoSeleccionado = value!),
              ),
              const SizedBox(height: 30),

              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      try {
                        if (_isEditing) {
                          await _actualizarMascota();
                        } else {
                          await _insertarMascota();
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_isEditing
                                ? '✅ Mascota actualizada'
                                : '✅ Mascota registrada 🐾'),
                            backgroundColor: const Color(0xFF6C63FF),
                          ),
                        );
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => HomeScreen()),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  },
                  child: Text(_isEditing ? 'Guardar cambios' : 'Registrar mascota'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? validarNombre(String? value) {
  if (value == null || value.isEmpty) return 'Ingrese un valor';
  RegExp regex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ ]+$');
  if (!regex.hasMatch(value)) return 'Solo se permiten letras';
  return null;
}