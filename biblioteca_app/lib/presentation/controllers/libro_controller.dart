
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/libro.dart';
import '../../domain/repository/libro_repository.dart';

class LibroController extends ChangeNotifier {
  LibroController(this.repo);

  final LibroRepository repo;

  List<Libro> items = [];
  bool loading = false;
  String? error;

  // Variables para búsqueda
  List<Libro> resultadosBusqueda = [];
  bool buscando = false;

  // Buscar libro por ID
  Libro? buscarPorId(int id) {
    for (final l in items) {
      if (l.id == id) {
        return l;
      }
    }
    return null;
  }

  // GET: cargar todos los libros
  Future<void> cargar() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      items = await repo.getLibros();
    } on DioException catch (e) {
      error = 'No se pudo conectar con la API (${e.type.name}).\n'
          '¿Está corriendo Spring Boot en el puerto 8080?';
    } catch (e) {
      error = 'Error inesperado: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // GET: buscar libros por título o autor
  Future<void> buscarLibros(String texto) async {
    if (texto.trim().isEmpty) {
      resultadosBusqueda = [];
      buscando = false;
      error = null;
      notifyListeners();
      return;
    }

    buscando = true;
    notifyListeners();

    try {
      resultadosBusqueda =
          await repo.buscarLibros(texto.trim());
      error = null;
    } on DioException catch (e) {
      error = _mensaje(e);
      resultadosBusqueda = [];
    } catch (e) {
      error = 'Error al buscar libros: $e';
      resultadosBusqueda = [];
    } finally {
      buscando = false;
      notifyListeners();
    }
  }

  // POST: crear libro
  Future<String?> crear(Libro libro) async {
    try {
      await repo.crear(libro);
      await cargar();
      return null;
    } on DioException catch (e) {
      return _mensaje(e);
    } catch (e) {
      return '$e';
    }
  }

  // PUT: actualizar libro
  Future<String?> actualizar(Libro libro) async {
    try {
      await repo.actualizar(libro);
      await cargar();
      return null;
    } on DioException catch (e) {
      return _mensaje(e);
    } catch (e) {
      return '$e';
    }
  }

  // DELETE: eliminar libro
  Future<String?> eliminar(int id) async {
    try {
      await repo.eliminar(id);
      await cargar();
      return null;
    } on DioException catch (e) {
      return _mensaje(e);
    } catch (e) {
      return '$e';
    }
  }

  // Mensajes de error
  String _mensaje(DioException e) {
    final code = e.response?.statusCode;

    switch (code) {
      case 400:
        return 'Datos inválidos (400): título y autor son obligatorios';
      case 404:
        return 'El libro no existe (404)';
      case 500:
        return 'Error del servidor (500)';
      default:
        return code != null
            ? 'Error $code'
            : 'Sin conexión con la API (${e.type.name})';
    }
  }
}
