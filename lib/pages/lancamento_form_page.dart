import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/categoria.dart';
import '../models/lancamento.dart';

class LancamentoFormPage extends StatefulWidget {
  final AppDatabase database;
  final Lancamento? lancamento;

  const LancamentoFormPage({Key? key, required this.database, this.lancamento}) : super(key: key);

  @override
  State<LancamentoFormPage> createState() => _LancamentoFormPageState();
}

class _LancamentoFormPageState extends State<LancamentoFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _descricao = '';
  double _valor = 0;
  String _tipo = 'despesa';
  String _data = DateTime.now().toString().split(' ')[0];
  int? _categoriaId;
  List<Categoria> categorias = [];

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
    if (widget.lancamento != null) {
      _descricao = widget.lancamento!.descricao;
      _valor = widget.lancamento!.valor;
      _tipo = widget.lancamento!.tipo;
      _data = widget.lancamento!.data;
      _categoriaId = widget.lancamento!.categoriaId;
    }
  }

  Future<void> _carregarCategorias() async {
    final cat = await widget.database.categoriaDao.findAll();
    setState(() { 
      categorias = cat; 
      if(categorias.isNotEmpty && _categoriaId == null) _categoriaId = categorias.first.id; 
    });
  }

  void _salvar() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final novo = Lancamento(
        id: widget.lancamento?.id,
        descricao: _descricao,
        valor: _valor,
        tipo: _tipo,
        data: _data,
        categoriaId: _categoriaId,
      );
      
      if (widget.lancamento == null) {
        await widget.database.lancamentoDao.insertLancamento(novo);
      } else {
        await widget.database.lancamentoDao.updateLancamento(novo);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lancamento == null ? 'Novo Lançamento' : 'Editar')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: _descricao,
                decoration: const InputDecoration(labelText: 'Descrição'),
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                onSaved: (v) => _descricao = v!,
              ),
              TextFormField(
                initialValue: _valor == 0 ? '' : _valor.toString(),
                decoration: const InputDecoration(labelText: 'Valor'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                onSaved: (v) => _valor = double.parse(v!),
              ),
              DropdownButtonFormField<String>(
                initialValue: _tipo,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: const [
                  DropdownMenuItem(value: 'receita', child: Text('Receita')),
                  DropdownMenuItem(value: 'despesa', child: Text('Despesa')),
                ],
                onChanged: (v) => setState(() => _tipo = v!),
              ),
              if (categorias.isNotEmpty)
                DropdownButtonFormField<int>(
                  initialValue: _categoriaId,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                  items: categorias.map((c) => DropdownMenuItem(value: c.id, child: Text(c.nome))).toList(),
                  onChanged: (v) => setState(() => _categoriaId = v),
                ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _salvar, 
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text('Salvar', style: TextStyle(fontSize: 16)),
                )
              )
            ],
          ),
        ),
      ),
    );
  }
}