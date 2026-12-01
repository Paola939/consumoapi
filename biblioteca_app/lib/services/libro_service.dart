
import 'package:dio/dio.dart';

import '../core/constants/api_config.dart';

class LibroService {
  LibroService(this.dio);

  final Dio dio;

  // GET: obtener todos los libros
  Future<List<dynamic>> getLibros() async {
    final res = await dio.get(ApiConfig.libros);
    return res.data as List<dynamic>;
  }

  // GET: buscar libros por título o autor
  Future<List<dynamic>> buscarLibros(String texto) async {
    final res = await dio.get(
      '${ApiConfig.libros}/buscar',
      queryParameters: {
        'texto': texto,
      },
    );

    return res.data as List<dynamic>;
  }

  // GET: obtener un libro por ID
  Future<Map<String, dynamic>> getLibroPorId(int id) async {
    final ruta = '${ApiConfig.libros}/$id';
    final res = await dio.get(ruta);
    return res.data as Map<String, dynamic>;
  }

  // POST: crear libro
  Future<Map<String, dynamic>> crear(
    Map<String, dynamic> body,
  ) async {
    final res = await dio.post(
      ApiConfig.libros,
      data: body,
    );

    return res.data as Map<String, dynamic>;
  }

  // PUT: actualizar libro
  Future<Map<String, dynamic>> actualizar(
    int id,
    Map<String, dynamic> body,
  ) async {
    final ruta = '${ApiConfig.libros}/$id';

    final res = await dio.put(
      ruta,
      data: body,
    );

    return res.data as Map<String, dynamic>;
  }

  // DELETE: eliminar libro
  Future<void> eliminar(int id) async {
    final ruta = '${ApiConfig.libros}/$id';
    await dio.delete(ruta);
  }
}
