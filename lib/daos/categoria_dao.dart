import 'package:floor/floor.dart';
import '../models/categoria.dart';

@dao
abstract class CategoriaDao {
  @Query('SELECT * FROM Categoria')
  Future<List<Categoria>> findAll();

  @insert
  Future<void> insertCategoria(Categoria categoria);
}