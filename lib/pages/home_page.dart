import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/lancamento.dart';
import 'lancamento_form_page.dart';

class HomePage extends StatefulWidget {
  final AppDatabase database;
  const HomePage({Key? key, required this.database}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String filtro = 'Todos'; 
  double saldo = 0;
  double receitas = 0;
  double despesas = 0;

  @override
  void initState() {
    super.initState();
    _calcularSaldo();
  }

  Future<void> _calcularSaldo() async {
    final result = await widget.database.database.rawQuery('''
      SELECT
        SUM(CASE WHEN tipo = 'receita' THEN valor ELSE 0 END) AS total_receitas,
        SUM(CASE WHEN tipo = 'despesa' THEN valor ELSE 0 END) AS total_despesas
      FROM Lancamento
    ''');

    if (result.isNotEmpty) {
      setState(() {
        receitas = (result.first['total_receitas'] as num?)?.toDouble() ?? 0.0;
        despesas = (result.first['total_despesas'] as num?)?.toDouble() ?? 0.0;
        saldo = receitas - despesas;
      });
    }
  }

  void _confirmarExclusao(Lancamento l) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir'),
        content: const Text('Tem certeza que deseja excluir?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              await widget.database.lancamentoDao.deleteLancamento(l);
              Navigator.pop(ctx);
              _calcularSaldo();
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Stream<List<Lancamento>> stream = filtro == 'Todos'
        ? widget.database.lancamentoDao.watchAll()
        : widget.database.lancamentoDao.watchByType(filtro);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finanças'),
        actions: [
          DropdownButton<String>(
            value: filtro,
            dropdownColor: Colors.white,
            underline: Container(),
            items: const [
              DropdownMenuItem(value: 'Todos', child: Text('Todos')),
              DropdownMenuItem(value: 'receita', child: Text('Receitas')),
              DropdownMenuItem(value: 'despesa', child: Text('Despesas')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => filtro = val);
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.indigo.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [const Text('Receitas'), Text('R\$ $receitas', style: const TextStyle(color: Colors.green))]),
                Column(children: [const Text('Despesas'), Text('R\$ $despesas', style: const TextStyle(color: Colors.red))]),
                Column(children: [const Text('Saldo', style: const TextStyle(fontWeight: FontWeight.bold)), Text('R\$ $saldo', style: const TextStyle(fontWeight: FontWeight.bold))]),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Lancamento>>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final lancamentos = snapshot.data!;
                if (lancamentos.isEmpty) return const Center(child: Text('Nenhum lançamento.'));

                return ListView.builder(
                  itemCount: lancamentos.length,
                  itemBuilder: (context, index) {
                    final l = lancamentos[index];
                    return ListTile(
                      title: Text(l.descricao),
                      subtitle: Text('${l.data} - ${l.tipo.toUpperCase()}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('R\$ ${l.valor.toStringAsFixed(2)}', 
                               style: TextStyle(color: l.tipo == 'receita' ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => _confirmarExclusao(l),
                          )
                        ],
                      ),
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => LancamentoFormPage(database: widget.database, lancamento: l)
                      )).then((_) => _calcularSaldo()),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => LancamentoFormPage(database: widget.database)
        )).then((_) => _calcularSaldo()),
      ),
    );
  }
}