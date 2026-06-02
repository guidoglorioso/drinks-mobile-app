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

  Future<void> loadDrinks(int userId) async {
    _drinksRepository = RepositoryDrinks(userId);
    await _drinksRepository.loadDrinksFromDb();
    state = [..._drinksRepository.drinks];
  }

  Future<void> addDrink(Drink newDrink) async {
    await _drinksRepository.addDrinkDB(newDrink);
    state = [..._drinksRepository.drinks];
  }

  Future<void> editDrink(Drink newDrink) async {
    final List<Drink> idSearch = _drinksRepository.searchById(newDrink.id);

    if (idSearch.isEmpty) throw Exception("No existe ese ID");

    _drinksRepository.editDrinkDB(newDrink);

    state = _drinksRepository.drinks;
  }

  Future<void> removeDrink(int idDrink) async {
    try {
      await _drinksRepository.deleteDrink(idDrink);
      state = [..._drinksRepository.drinks];
    } catch (e) {
      throw Exception("Remove Action invalid.");
    }
  }

  void filterByName(String name) {
    state = [..._drinksRepository.searchByName(name)];
  }

  Future<void> likeDrink(bool likeDislike, int id) async {
    try {
      await _drinksRepository.likeDrink(likeDislike, id);
      // refresh state from repository
      state = [..._drinksRepository.drinks];
    } catch (e) {
      throw Exception('Like action failed: ${e.toString()}');
    }
  }

  void filterByLike() {
    try {
      state = [..._drinksRepository.drinks.where((d) => d.isFav)];
    } catch (e) {
      throw Exception('Filter by like failed: ${e.toString()}');
    }
  }

  void getAllDrinks() {
    state = _drinksRepository.drinks;
  }
}
