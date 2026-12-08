import '../entities/auditorium.dart';

abstract class AuditoriumRepository {
  Future<List<Auditorium>> getAuditoriums();
}
