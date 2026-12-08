import '../../domain/entities/auditorium.dart';
import '../../domain/repositories/auditorium_repository.dart';
import '../datasources/remote/remote_data_source.dart';

class AuditoriumRepositoryImpl implements AuditoriumRepository {
  final RemoteDataSource remoteDataSource;

  AuditoriumRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Auditorium>> getAuditoriums() async {
    final models = await remoteDataSource.getAuditoriums();
    return models.map((model) => model.toEntity()).toList();
  }
}
