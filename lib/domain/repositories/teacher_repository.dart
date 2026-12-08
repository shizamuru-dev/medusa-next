import '../entities/teacher.dart';

abstract class TeacherRepository {
  Future<int> getTeacherId(String name);
  Future<List<Teacher>> searchTeachers(String query);
}
