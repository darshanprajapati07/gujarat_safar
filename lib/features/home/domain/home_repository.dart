import 'home_content.dart';

abstract interface class HomeRepository {
  Future<HomeContent> load();
}
