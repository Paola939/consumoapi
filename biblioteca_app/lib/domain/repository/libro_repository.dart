import '../../services/libro_service.dart';
import '../models/libro.dart';

class LibroRepository {
  LibroRepository(this.service);
  final LibroService service;

  // GET: obtener todos los libros
  Future<List<Libro>> getLibros() async {
  final data = await service.getLibros();

  if (data is! List) {
    throw const FormatException(
      'La respuesta de la API no contiene una lista de libros',
    );
  }

  return data.map((json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Formato de libro incorrecto');
    }

    return Libro.fromJson(json);
  }).toList();
}

  // GET: obtener un libro por ID
  Future<Libro> getLibroPorId(int id) async {
    final data = await service.getLibroPorId(id);
    return Libro.fromJson(data);
  }

  // POST
  Future<Libro> crear(Libro libro) async {
    final data = await service.crear(libro.toJson());
    return Libro.fromJson(data);
  }

  // PUT
  Future<Libro> actualizar(Libro libro) async {
    final data = await service.actualizar(
      libro.id!,
      libro.toJson(),
    );

    return Libro.fromJson(data);
  }

  // DELETE
  Future<void> eliminar(int id) async {
    await service.eliminar(id);
  }
}