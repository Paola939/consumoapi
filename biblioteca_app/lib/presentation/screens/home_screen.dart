
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../controllers/libro_controller.dart';
import '../widgets/libro_tile.dart';

/// Lista de libros y búsqueda por título o autor.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // Controlador del campo de búsqueda
  final TextEditingController _busqueda = TextEditingController();

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<LibroController>();

    // Determinar qué libros mostrar
    final librosMostrados = _busqueda.text.trim().isEmpty
        ? c.items
        : c.resultadosBusqueda;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca ITT'),
        actions: [
          IconButton(
            tooltip: 'Recargar libros',
            icon: const Icon(Icons.refresh),
            onPressed: () => c.cargar(),
          ),
        ],
      ),

      body: Column(
        children: [

          // CAMPO DE BÚSQUEDA
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _busqueda,
              decoration: InputDecoration(
                hintText: 'Buscar por título o autor',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Limpiar búsqueda',
                  onPressed: () {
                    _busqueda.clear();
                    c.buscarLibros('');
                    setState(() {});
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (texto) {
                c.buscarLibros(texto);
              },
            ),
          ),

          // CONTENIDO PRINCIPAL
          Expanded(
            child: Builder(
              builder: (context) {

                // Indicador de carga
                if (c.loading || c.buscando) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Mostrar errores
                if (c.error != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            c.error!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => c.cargar(),
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Lista vacía
                if (librosMostrados.isEmpty) {
                  return Center(
                    child: Text(
                      _busqueda.text.trim().isNotEmpty
                          ? 'No se encontraron libros'
                          : 'No hay libros registrados',
                    ),
                  );
                }

                // Mostrar libros
                return RefreshIndicator(
                  onRefresh: () async {
                    await c.cargar();

                    if (_busqueda.text.trim().isNotEmpty) {
                      await c.buscarLibros(_busqueda.text);
                    }
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: librosMostrados.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                    itemBuilder: (_, i) {
                      return LibroTile(
                        libro: librosMostrados[i],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // BOTÓN PARA REGISTRAR LIBRO
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo (POST)'),
      ),
    );
  }
}
