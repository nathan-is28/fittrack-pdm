
import 'package:material_ui/material_ui.dart';
import 'exercicio_page.dart';
import 'rotinas_salvas_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int paginaAtual = 0;
  void mudarPagina(int index) {
  setState(() {
    paginaAtual = index;
  });
}

  final List<Widget> paginas = const [
    InicioConteudo(),
    ExerciciosPage(),
    RotinasSalvasPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FitTrack',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),

      body: IndexedStack(
        index: paginaAtual,
        children: paginas,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: paginaAtual,
        backgroundColor: const Color(0xFF1B241F),
        selectedItemColor: const Color(0xFFB7F36B),
        unselectedItemColor: Colors.white54,

        onTap: (index) {
          setState(() {
            paginaAtual = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'Exercícios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_outline),
            label: 'Rotinas',
          ),
        ],
      ),
    );
  }
}

class InicioConteudo extends StatelessWidget {
  const InicioConteudo({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Olá!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Organize seus exercícios e suas rotinas.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 30),
          const Text(
            'Explore o FitTrack',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.fitness_center,
                color: Color(0xFFB7F36B),
              ),
              title: const Text('Biblioteca de exercícios'),
              subtitle: const Text('Explore diferentes exercícios.'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
  final estado = context.findAncestorStateOfType<_HomePageState>();
  estado?.mudarPagina(1);
},
            ),
          ),

          const SizedBox(height: 15),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.list_alt,
                color: Color(0xFFB7F36B),
              ),
              title: const Text('Minhas rotinas'),
              subtitle: const Text('Consulte suas rotinas salvas.'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
  final estado = context.findAncestorStateOfType<_HomePageState>();
  estado?.mudarPagina(2);
},
            ),
          ),
        ],
      ),
    );
  }
}
