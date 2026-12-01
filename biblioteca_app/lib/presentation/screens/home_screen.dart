
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../controllers/libro_controller.dart';
import '../widgets/libro_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String textoBusqueda = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<LibroController>();

    // Filtrar libros por título o autor.
    final librosFiltrados = c.items.where((libro) {
      final busqueda = textoBusqueda.trim().toLowerCase();

      final titulo = libro.titulo.toLowerCase();
      final autor = libro.autor.toLowerCase();

      return titulo.contains(busqueda) ||
          autor.contains(busqueda);
    }).toList();

    Widget cuerpo;

    if (c.loading && c.items.isEmpty) {
      cuerpo = const Center(
        child: CircularProgressIndicator(),
      );
    } else if (c.error != null && c.items.isEmpty) {
      cuerpo = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48),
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
    } else {
      cuerpo = Column(
        children: [
          if (c.error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                c.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por título o autor',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      textoBusqueda = '';
                    });
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (valor) {
                setState(() {
                  textoBusqueda = valor;
                });
              },
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () => c.cargar(),
              child: librosFiltrados.isEmpty
                  ? ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 250,
                          child: Center(
                            child: Text(
                              c.items.isEmpty
                                  ? 'No hay libros registrados'
                                  : 'No se encontraron libros',
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      itemCount: librosFiltrados.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final libro = librosFiltrados[index];

                        return LibroTile(
                          libro: libro,
                        );
                      },
                    ),
            ),
          ),
        ],
      );
    }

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
      body: cuerpo,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo (POST)'),
      ),
    );
  }
}
