import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:flutter_riverpod/legacy.dart';

final appDrinksProvider = StateNotifierProvider<AppDrinksNotifier, List<Drink>>(
  (ref) {
    return AppDrinksNotifier();
  },
);

class AppDrinksNotifier extends StateNotifier<List<Drink>> {
  AppDrinksNotifier() : super(List<Drink>.empty());

  late RepositoryDrinks _drinksRepository;

  Future<void> loadDrinks(userId) async {
    _drinksRepository = RepositoryDrinks(userId);
    await _drinksRepository.loadDrinksFromDb();
    state = _drinksRepository.drinks;
  }

  Future<void> removeDrink(int idDrink) async {
    try {
      await _drinksRepository.deleteDrink(idDrink);

      List<Drink> buff = _drinksRepository.drinks;

      state = buff;
    } catch (e) {
      throw Exception("Remove Action invalid.");
    }
  }

  void filterByName(String name) {
    final buff = _drinksRepository.searchByName(name);
    state = buff;
  }

  Future<void> likeDrink(bool likeDislike, int id) async {
    try {
      await _drinksRepository.likeDrink(likeDislike, id);
      // refresh state from repository
      state = _drinksRepository.drinks;
    } catch (e) {
      throw Exception('Like action failed: ${e.toString()}');
    }
  }

  void filterByLike() {
    try {
      final buff = _drinksRepository.drinks.where((d) => d.isFav).toList();
      state = buff;
    } catch (e) {
      throw Exception('Filter by like failed: ${e.toString()}');
    }
  }

  void getAllDrinks() {
    state = _drinksRepository.drinks;
  }
}
