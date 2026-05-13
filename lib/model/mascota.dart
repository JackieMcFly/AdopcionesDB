class Mascota {
  final int? id;
  final String nombre;
  final String tipo;
  final int edad;
  final String imagen;
  final String descripcion;
  final String estado; //agregado nuevo de estado

  Mascota({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.edad,
    required this.imagen,
    required this.descripcion,
    this.estado = 'adopcion', //default
  });

  factory Mascota.fromMap(Map<String, dynamic> map) {
    return Mascota(
      id: map['id'],
      nombre: map['nombre'],
      tipo: map['tipo'],
      edad: map['edad'],
      imagen: map['imagen'],
      descripcion: map['descripcion'],
      estado: map['estado'] ?? 'adopcion',
    );
  }

  //envio de datos a bd en Update
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'tipo': tipo,
      'edad': edad,
      'imagen': imagen,
      'descripcion': descripcion,
      'estado': estado,
    };
  }
}