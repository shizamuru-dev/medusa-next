import '../../domain/entities/teacher.dart';
import '../../domain/repositories/teacher_repository.dart';
import '../datasources/remote/remote_data_source.dart';

class TeacherRepositoryImpl implements TeacherRepository {
  final RemoteDataSource remoteDataSource;

  TeacherRepositoryImpl(this.remoteDataSource);

  @override
  Future<int> getTeacherId(String name) async {
    return await remoteDataSource.getTeacherId(name);
  }

  @override
  Future<List<Teacher>> searchTeachers(String query) async {
    final models = await remoteDataSource.searchTeachers(query);
    return models.map((model) => model.toEntity()).toList();
  }
}
