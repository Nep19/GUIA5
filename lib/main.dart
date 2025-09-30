import 'package:flutter/material.dart';
import 'package:guia5/libros.dart'; // Importa la clase Libro
import 'package:guia5/database_helper.dart'; // Importa la clase DatabaseHelper

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter CRUD Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final DatabaseHelper _dHelper =
      DatabaseHelper(); // Instancia de la clase DatabaseHelper
  final TextEditingController _editTituloLibro =
      TextEditingController(); // Controlador para el campo de texto
  List<Libro> _items = []; // Lista de libros

  @override
  void initState() {
    super.initState();
    _cargarListaLibros(); // Carga los libros cuando se inicia la app
  }

  // Cargar los libros desde la base de datos
  Future<void> _cargarListaLibros() async {
    final items = await _dHelper
        .getItems(); // Llama al método getItems() de DatabaseHelper
    setState(() {
      _items = items; // Actualiza la lista de libros
    });
  }

  // Agregar un nuevo libro a la base de datos
  void _agregarNuevoLibro(String tituloLibro) async {
    if (tituloLibro.isNotEmpty) {
      // Verificar que el título no esté vacío
      final nuevoLibro = Libro(
        null,
        tituloLibro: tituloLibro,
      ); // Crear el objeto Libro
      await _dHelper.insertLibro(
        nuevoLibro,
      ); // Insertar el libro en la base de datos
      _cargarListaLibros(); // Recargar la lista de libros
      _editTituloLibro
          .clear(); // Limpiar el campo de texto después de agregar el libro
    }
  }

  // Mostrar formulario para agregar un libro
  void _mostrarFormularioAgregar() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Agregar Titulo del Libro"),
          content: Column(
            mainAxisSize: MainAxisSize
                .min, // Ajusta el tamaño del contenido según el texto
            crossAxisAlignment:
                CrossAxisAlignment.start, // Alinea el contenido a la izquierda
            children: [
              const Text(
                "Por favor, ingrese el título del libro",
              ), // Instrucción al usuario
              TextField(
                controller:
                    _editTituloLibro, // Vincula el controlador al campo de texto
                decoration: const InputDecoration(
                  hintText: "Ingrese el titulo",
                ),
              ),
            ],
          ),
          actions: [
            // Botón "Agregar"
            TextButton(
              onPressed: () {
                _agregarNuevoLibro(
                  _editTituloLibro.text,
                ); // Llama a la función para agregar el libro
                Navigator.of(context).pop(); // Cierra la ventana emergente
              },
              child: const Text("Agregar"),
            ),
            // Botón "Cancelar"
            TextButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(); // Cierra la ventana emergente sin agregar el libro
              },
              child: const Text("Cancelar"),
            ),
          ],
        );
      },
    );
  }

  // Eliminar un libro de la base de datos
  void _eliminarLibro(int id) async {
    await _dHelper.eliminar('libros', 'id = ?', [
      id,
    ]); // Llama al método eliminar() de DatabaseHelper
    _cargarListaLibros(); // Recarga la lista de libros
  }

  // Mostrar mensaje de confirmación para eliminar un libro
  void _mostrarMensajeModificar(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmar eliminación"),
          content: const Text(
            "¿Estás seguro de que quieres eliminar este libro?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                _eliminarLibro(id); // Llama a la función para eliminar el libro
                Navigator.of(context).pop();
              },
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  // Actualizar el título de un libro
  void _actualizarLibro(int id, String nuevoTitulo) async {
    await _dHelper.actualizar(
      'libros',
      {'tituloLibro': nuevoTitulo},
      'id = ?',
      [id],
    );
    _cargarListaLibros(); // Recarga la lista de libros
  }

  // Mostrar ventana de edición para actualizar el libro
  void _ventanaEditar(int id, String tituloActual) {
    TextEditingController _tituloController = TextEditingController(
      text: tituloActual,
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Modificar Titulo del Libro"),
          content: TextField(
            controller: _tituloController,
            decoration: const InputDecoration(
              hintText: "Escribe el nuevo titulo",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                if (_tituloController.text.isNotEmpty) {
                  _actualizarLibro(
                    id,
                    _tituloController.text,
                  ); // Llama a la función para actualizar el libro
                  Navigator.of(context).pop();
                }
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD con SQLite en Flutter'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: ListView.separated(
        itemCount: _items.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final libro = _items[index];
          return ListTile(
            title: Text(libro.tituloLibro),
            subtitle: Text('ID: ${libro.id}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () {
                _mostrarMensajeModificar(libro.id!);
              },
            ),
            onTap: () {
              _ventanaEditar(libro.id!, libro.tituloLibro);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            _mostrarFormularioAgregar, // Muestra el formulario al presionar el botón flotante
        child: const Icon(Icons.add),
      ),
    );
  }
}
