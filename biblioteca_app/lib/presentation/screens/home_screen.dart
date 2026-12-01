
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
                  onPressed: () {
                    _busqueda.clear();
                    c.buscarLibros('');
                    setState(() {});
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: c.buscarLibros,
            ),
          ),

          // CONTENIDO PRINCIPAL
          Expanded(
            child: c.loading || c.buscando
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : c.error != null
                    ? Center(
                        child: Text(c.error!),
                      )
                    : librosMostrados.isEmpty
                        ? Center(
                            child: Text(
                              _busqueda.text.trim().isNotEmpty
                                  ? 'No se encontraron libros'
                                  : 'No hay libros registrados',
                            ),
                          )
                        : ListView.separated(
                            itemCount: librosMostrados.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (_, i) =>
                                LibroTile(
                              libro: librosMostrados[i],
                            ),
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
