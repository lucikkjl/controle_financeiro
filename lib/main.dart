import 'package:flutter/material.dart';
import 'package:floor/floor.dart'; // <-- ESTA É A LINHA QUE FALTAVA
import 'database/app_database.dart';
import 'models/categoria.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .addCallback(Callback(
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
      ))
      .build();

  final categorias = await database.categoriaDao.findAll();
  if (categorias.isEmpty) {
    await database.categoriaDao.insertCategoria(Categoria(nome: 'Alimentação', cor: '#FF0000'));
    await database.categoriaDao.insertCategoria(Categoria(nome: 'Salário', cor: '#00FF00'));
  }

  runApp(MyApp(database: database));
}

class MyApp extends StatelessWidget {
  final AppDatabase database;
  const MyApp({Key? key, required this.database}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle Financeiro',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: HomePage(database: database),
      debugShowCheckedModeBanner: false,
    );
  }
}