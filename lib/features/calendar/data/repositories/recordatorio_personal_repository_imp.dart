import 'package:eco_ushuaia/features/calendar/data/models/recordatorio_personal_dto.dart';
import 'package:eco_ushuaia/features/calendar/data/sources/recordatorio_personal_remote_data_source.dart';
import 'package:eco_ushuaia/features/calendar/domain/entities/recordatorio_personal.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/recordatorio_personal_repository.dart';

class RecordatorioPersonalRepositoryImp
    implements RecordatorioPersonalRepository {
  final RecordatorioPersonalRemoteDataSource remote;

  RecordatorioPersonalRepositoryImp(this.remote);

  @override
  Future<List<RecordatorioPersonal>> listByUsuario(int idUsuario) async {
    final dtos = await remote.listByUsuario(idUsuario);
    return dtos.map((dto) => dto.toEntity()).toList(growable: false);
  }

  @override
  Future<RecordatorioPersonal> create(RecordatorioPersonal recordatorio) async {
    final dto = await remote.create(
      RecordatorioPersonalDto.fromEntity(recordatorio),
    );
    return dto.toEntity();
  }

  @override
  Future<RecordatorioPersonal> update(
    RecordatorioPersonal original,
    RecordatorioPersonal edited,
  ) async {
    final changes = RecordatorioPersonalDto.fromEntity(
      edited,
    ).changesFrom(original);
    if (changes.isEmpty) return original;
    final dto = await remote.update(original.idRecordatorioPersonal!, changes);
    return dto.toEntity();
  }

  @override
  Future<void> delete(int id) => remote.delete(id);
}
