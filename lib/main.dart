import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TodoListScreen(),
    );
  }
}

class Tarefa {
  final String id;
  String titulo;
  bool concluida;

  Tarefa({required this.titulo, this.concluida = false}) : id = UniqueKey().toString();
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<Tarefa> _tarefas = [];
  final TextEditingController _controller = TextEditingController();
  String _filtro = 'Todas';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _adicionar() {
    if (_controller.text.trim().isEmpty) return;
    setState(() {
      _tarefas.insert(0, Tarefa(titulo: _controller.text.trim()));
      _controller.clear();
    });
  }

  void _remover(Tarefa tarefa) {
    setState(() {
      _tarefas.remove(tarefa);
    });
  }

  void _alternar(Tarefa tarefa) {
    setState(() {
      tarefa.concluida = !tarefa.concluida;
    });
  }

  void _limparConcluidas() {
    setState(() {
      _tarefas.removeWhere((t) => t.concluida);
    });
  }

  void _editar(Tarefa tarefa) {
    final editController = TextEditingController(text: tarefa.titulo);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Tarefa'),
        content: TextField(
          controller: editController,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (editController.text.trim().isNotEmpty) {
                  tarefa.titulo = editController.text.trim();
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  List<Tarefa> get _tarefasExibidas {
    if (_filtro == 'Pendentes') return _tarefas.where((t) => !t.concluida).toList();
    if (_filtro == 'Concluídas') return _tarefas.where((t) => t.concluida).toList();
    return _tarefas;
  }

  @override
  Widget build(BuildContext context) {
    final total = _tarefas.length;
    final concluidas = _tarefas.where((t) => t.concluida).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('To-Do List'),
            Text(
              '$total tarefas | $concluidas concluídas',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (valor) => setState(() => _filtro = valor),
            itemBuilder: (context) => ['Todas', 'Pendentes', 'Concluídas']
                .map((f) => PopupMenuItem(value: f, child: Text(f)))
                .toList(),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _limparConcluidas,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Nova Tarefa',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _adicionar(),
                  ),
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  onPressed: _adicionar,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tarefasExibidas.isEmpty
                ? const Center(child: Text('Nenhuma tarefa encontrada.'))
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: ListView.builder(
                      key: ValueKey<int>(_tarefasExibidas.length),
                      itemCount: _tarefasExibidas.length,
                      itemBuilder: (context, index) {
                        final tarefa = _tarefasExibidas[index];
                        return Dismissible(
                          key: Key(tarefa.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => _remover(tarefa),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            color: tarefa.concluida ? Colors.green.shade50 : Colors.transparent,
                            child: ListTile(
                              leading: Checkbox(
                                value: tarefa.concluida,
                                onChanged: (_) => _alternar(tarefa),
                              ),
                              title: Text(
                                tarefa.titulo,
                                style: TextStyle(
                                  decoration: tarefa.concluida
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: tarefa.concluida ? Colors.grey : Colors.black,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editar(tarefa),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _remover(tarefa),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}