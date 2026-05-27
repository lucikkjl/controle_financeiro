import 'package:floor/floor.dart';
import '../models/lancamento.dart';

@dao
abstract class LancamentoDao {
  @Query('SELECT * FROM Lancamento')
  Stream<List<Lancamento>> watchAll();

  @Query('SELECT * FROM Lancamento WHERE tipo = :tipo')
  Stream<List<Lancamento>> watchByType(String tipo);

  @insert
  Future<void> insertLancamento(Lancamento lancamento);

  @update
  Future<void> updateLancamento(Lancamento lancamento);

  @delete
  Future<void> deleteLancamento(Lancamento lancamento);
}