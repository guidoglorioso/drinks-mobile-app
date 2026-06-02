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
    state = sortByName(_drinksRepository.drinks);
  }

  Future<void> addDrink(Drink newDrink) async {
    await _drinksRepository.addDrinkDB(newDrink);
    state = sortByName(_drinksRepository.drinks);
  }

  Future<void> editDrink(Drink newDrink) async {
    final List<Drink> idSearch = _drinksRepository.searchById(newDrink.id);

    if (idSearch.isEmpty) throw Exception("No existe ese ID");

    _drinksRepository.editDrinkDB(newDrink);

    state = sortByName(_drinksRepository.drinks);
  }

  Future<void> removeDrink(int idDrink) async {
    try {
      await _drinksRepository.deleteDrink(idDrink);
      state = sortByName(_drinksRepository.drinks);
    } catch (e) {
      throw Exception("Remove Action invalid.");
    }
  }

  void filterByName(String name) {
    state = sortByName(_drinksRepository.searchByName(name));
  }

  List<Drink> sortByName(List<Drink> input) {
    final copy = [...input];

    copy.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return copy;
  }

  Future<void> likeDrink(bool likeDislike, int id) async {
    try {
      await _drinksRepository.likeDrink(likeDislike, id);
      // refresh state from repository
      state = sortByName(_drinksRepository.drinks);
    } catch (e) {
      throw Exception('Like action failed: ${e.toString()}');
    }
  }

  void filterByLike() {
    try {
      final buff = _drinksRepository.drinks.where((d) => d.isFav).toList();
      state = sortByName(buff);
    } catch (e) {
      throw Exception('Filter by like failed: ${e.toString()}');
    }
  }

  void getAllDrinks() {
    state = sortByName(_drinksRepository.drinks);
  }
}
