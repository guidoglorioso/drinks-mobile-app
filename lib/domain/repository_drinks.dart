import 'package:drinks_mobile_app/domain/db_helper_drinks.dart';

class Drink {
  int id;
  String name;
  String method;
  String imageUrl;
  String garnish;
  String ingredients;
  bool isFav;

  Drink({
    required this.id,
    required this.name,
    required this.method,
    required this.imageUrl,
    required this.garnish,
    required this.ingredients,
    this.isFav = false,
  });

  Drink copyWith({
    int? id,
    String? name,
    String? method,
    String? imageUrl,
    String? garnish,
    String? ingredients,
    bool? isFav,
  }) {
    return Drink(
      id: id ?? this.id,
      name: name ?? this.name,
      method: method ?? this.method,
      imageUrl: imageUrl ?? this.imageUrl,
      garnish: garnish ?? this.garnish,
      // Si te pasan una nueva lista la usa; de lo contrario, clona la lista actual
      // usando List.from() para romper también la referencia de la lista interna.
      ingredients: ingredients ?? this.ingredients,
      isFav: isFav ?? this.isFav,
    );
  }
}

class RepositoryDrinks {
  List<Drink> _drinks = List<Drink>.empty(growable: true);
  final int _idUser;
  final DbHelperDrinks db;

  RepositoryDrinks(this._idUser) : db = DbHelperDrinks.instance;

  List<Drink> get drinks {
    return _drinks;
  }

  Future<void> loadDrinksFromDb() async {
    _drinks = await db.getDrinksByUser(_idUser);
    if (_drinks.isEmpty) {
      await _loadCommonDrinks();
      _drinks = await db.getDrinksByUser(_idUser);
    }
  }

  Future<void> editDrinkDB(Drink newDrink) async {
    final succes = await db.updateDrink(newDrink.id, newDrink);
    if (!succes) {
      throw Exception("Error al editar la bebida");
    }
    final int index = _getIndexById(newDrink.id);
    if (index == -1) {
      await loadDrinksFromDb();
      throw Exception("Inconsistencia entre db y repositorio local");
    }
    _drinks[index] = newDrink;
  }

  Future<void> deleteDrink(int id) async {
    if (_drinks.isEmpty) {
      throw Exception("Not connected to database");
    }
    final exists = _drinks.any((item) => item.id == id);
    if (!exists) throw Exception("Wrong id of drink");

    final bool deletedFromDb = await db.deleteDrinkDB(id);
    if (deletedFromDb) {
      _drinks.removeWhere((item) => item.id == id);
    }
  }

  Future<void> likeDrink(bool likeDislike, int id) async {
    if (_drinks.isEmpty) {
      throw Exception("Not connected to database");
    }
    final idx = _getIndexById(id);
    if (idx == -1) throw Exception("Wrong id of drink");

    final int val = likeDislike ? 1 : 0;
    final bool updated = await db.changeSetting('isFav', val, id);
    if (updated) {
      _drinks[idx].isFav = likeDislike;
    }
  }

  Future<void> addDrinkDB(Drink newDrink) async {
    int newId = await db.pushDrinkDB(newDrink, _idUser);
    final addDrink = newDrink.copyWith(id: newId);
    _drinks.add(addDrink);
  }

  List<Drink> searchByName(String name) {
    String nameLowerCase = name.toLowerCase();
    List<Drink> drinksBuff = _drinks;
    return drinksBuff
        .where((ret) => ret.name.toLowerCase().contains(nameLowerCase))
        .toList();
  }

  List<Drink> searchById(int id) {
    List<Drink> drinksBuff = _drinks;
    return drinksBuff
        .where((ret) => ret.id == id)
        .map((drink) => drink.copyWith())
        .toList();
  }

  int _getIndexById(int id) {
    return _drinks.indexWhere((drink) => drink.id == id);
  }

  Future<void> _loadCommonDrinks() async {
    for (int i = 0; i < bdDrinks.length; i++) {
      await db.pushDrinkDB(bdDrinks[i], _idUser);
    }
  }
}

final List<Drink> bdDrinks = [
  Drink(
    id: 1,
    name: 'Alexander',
    method:
        'Pour all ingredients into cocktail shaker filled with ice cubes. Shake and strain into a chilled cocktail glass.',
    imageUrl: '',
    garnish: 'Sprinkle fresh ground nutmeg on top',
    ingredients:
        '30 ml Cognac, 30 ml Crème de Cacao (Brown), 30 ml Fresh Cream',
    isFav: true,
  ),
  Drink(
    id: 2,
    name: 'Americano',
    method:
        'Mix the ingredients directly in an old fashioned glass filled with ice cubes. Add a splash of Soda Water. Stir gently.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-americano-669490fe3cb42.webp',
    garnish: 'Half orange slice and a lemon zest',
    ingredients:
        '30 ml Bitter Campari, 30 ml Sweet Red Vermouth, A splash of Soda Water',
  ),
  Drink(
    id: 3,
    name: 'Angel Face',
    method:
        'Pour all ingredients into cocktail shaker filled with ice cubes. Shake and strain into a chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-angel-face-669490fe6df67.webp',
    garnish: 'N/A',
    ingredients: '30 ml Gin, 30 ml Apricot Brandy, 30 ml Calvados',
  ),
  Drink(
    id: 4,
    name: 'Aviation',
    method:
        'Add all ingredients into a cocktail shaker. Shake with cracked ice and strain into a chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-aviation-66949102296a4.webp',
    garnish: 'Optional Maraschino Cherry',
    ingredients:
        '45 ml Gin, 15 ml Maraschino Luxardo, 15 ml Fresh Lemon Juice, 1 Bar Spoon Crème de Violette',
  ),
  Drink(
    id: 5,
    name: 'Bee\'s Knees',
    method:
        'Stir honey with lemon and orange juices until it dissolves, add gin and shake with ice. Strain into a chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-bees-knees-6695d397e26c1.webp',
    garnish: 'Optionally garnish with a lemon or orange zest',
    ingredients:
        '52.5 ml Dry Gin, 2 teaspoons Honey Syrup, 22.5 ml Fresh Lemon Juice, 22.5 ml Fresh Orange Juice',
  ),
  Drink(
    id: 6,
    name: 'Bellini',
    method:
        'Pour peach puree into the mixing glass with ice, add the Prosecco wine. Stir gently and pour in a chilled flute glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-bellini-6695cda4217da.webp',
    garnish: 'N/A',
    ingredients: '100 ml Prosecco, 50 ml White Peach Puree',
  ),
  Drink(
    id: 7,
    name: 'Between the Sheets',
    method:
        'Add all ingredients into a cocktail shaker. Shake with ice and strain into a chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-between-the-sheets-669491023d7af.webp',
    garnish: 'N/A',
    ingredients:
        '30 ml White Rum, 30 ml Cognac, 30 ml Triple Sec, 20 ml Fresh Lemon Juice',
  ),
  Drink(
    id: 8,
    name: 'Black Russian',
    method:
        'Pour the ingredients into the old fashioned glass filled with ice cubes. Stir gently.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-black-russian-6695cda4183dc.webp',
    garnish: 'N/A',
    ingredients: '50 ml Vodka, 20 ml Coffee Liqueur',
  ),
  Drink(
    id: 9,
    name: 'Bloody Mary',
    method:
        'Stir gently all the ingredients in a mixing glass with ice, pour into rocks glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-bloody-mary-6695cda72fe0f.webp',
    garnish: 'Celery, lemon wedge (Optional)',
    ingredients:
        '45 ml Vodka, 90 ml Tomato Juice, 15 ml Fresh Lemon Juice, 2 dashes Worcestershire Sauce, Tabasco, Celery Salt, Pepper (Up to taste)',
  ),
  Drink(
    id: 10,
    name: 'Boulevardier',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-boulevardier-6694910552acd.webp',
    garnish: 'Orange zest (optionally lemon zest)',
    ingredients:
        '45 ml Bourbon or Rye Whiskey, 30 ml Bitter Campari, 30 ml Sweet Red Vermouth',
  ),
  Drink(
    id: 11,
    name: 'Bramble',
    method:
        'Pour all ingredients into cocktail shaker except the Crème de Mûre, shake well with ice, strain into chilled old fashioned glass filled with crushed ice, then pour the blackberry liqueur over the top.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-bramble-6695d398036e1.webp',
    garnish: 'Lemon slice and blackberries (optional)',
    ingredients:
        '50 ml Gin, 25 ml Fresh Lemon Juice, 12.5 ml Sugar Syrup, 15 ml Crème de Mûre',
  ),
  Drink(
    id: 12,
    name: 'Brandy Crusta',
    method:
        'Mix together all ingredients with ice cubes in a mixing glass and strain into a prepared slim cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-brandy-crusta-6694910571bcb.webp',
    garnish: 'Orange or lemon peel rimmed with sugar',
    ingredients:
        '52.5 ml Brandy, 7.5 ml Maraschino Luxardo, 1 Bar Spoon Curacao, 15 ml Fresh Lemon Juice, 1 Bar Spoon Simple Syrup, 2 Dashes Aromatic Bitters',
  ),
  Drink(
    id: 13,
    name: 'Caipirinha',
    method:
        'Place lime and sugar into a double old fashioned glass and muddle gently. Fill the glass with cracked ice and add Cachaça. Stir gently to involve ingredients.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-caipirinha-6695cda74b13a.webp',
    garnish: 'N/A',
    ingredients:
        '60 ml Cachaça, 1 Lime cut into small wedges, 4 Teaspoons White Cane Sugar',
  ),
  Drink(
    id: 14,
    name: 'Canchanchara',
    method:
        'Mix honey with water and lime juice and spread the mixture on the bottom and sides of the glass. Add cracked ice, then the rum. Stir energetically from bottom to top.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-canchanchara-6695d39b24d7e.webp',
    garnish: 'Lime wedge',
    ingredients:
        '60 ml Cuban Aguardiente, 15 ml Fresh Lime Juice, 15 ml Raw Honey, 50 ml Water',
  ),
  Drink(
    id: 15,
    name: 'Cardinale',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-cardinale-6695cdaa5f0d8.webp',
    garnish: 'Lemon zest',
    ingredients: '40 ml Gin, 20 ml Dry Vermouth, 10 ml Bitter Campari',
  ),
  Drink(
    id: 16,
    name: 'Casino',
    method:
        'Pour all ingredients into cocktails shaker, shake well with ice, strain into chilled rocks glass with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-casino-6694910882cd6.webp',
    garnish: 'Lemon zest and a maraschino cherry',
    ingredients:
        '40 ml Old Tom Gin, 10 ml Maraschino Luxardo, 10 ml Fresh Lemon Juice, 2 Dashes Orange Bitters',
  ),
  Drink(
    id: 17,
    name: 'Champagne Cocktail',
    method:
        'Place the sugar cube with 2 dashes of bitters in a large Champagne glass, add the cognac. Pour gently chilled Champagne.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-champagne-cocktail-6695cdaa71bb2.webp',
    garnish: 'Orange zest and maraschino cherry',
    ingredients:
        '90 ml Chilled Champagne, 10 ml Cognac, 2 dashes Angostura bitters, Few drops of Grand Marnier (optional), 1 sugar cube',
  ),
  Drink(
    id: 18,
    name: 'Chartreuse Swizzle',
    method:
        'Pour all ingredients into a tall glass, add pebble ice. Mix vigorously with a swizzle stick and fill with more pebble ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-chartreuse-swizzle-6695d39b326e0.webp',
    garnish: 'Mint leaves and grated nutmeg',
    ingredients:
        '45 ml Green Chartreuse, 30 ml Fresh Pineapple Juice, 22.5 ml Fresh Lime Juice, 15 ml Falernum',
  ),
  Drink(
    id: 19,
    name: 'Clover Club',
    method:
        'Pour all ingredients into cocktails shaker, shake well with ice, strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-clover-club-66949108a3e54.webp',
    garnish: 'Fresh raspberries',
    ingredients:
        '45 ml Gin, 15 ml Raspberry Syrup, 15 ml Fresh Lemon Juice, Few Drops of Egg White',
  ),
  Drink(
    id: 20,
    name: 'Corpse Reviver #2',
    method:
        'Pour all ingredients into shaker with ice. Shake well and strain in chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-corpse-reviver-2-6695cdad6da15.webp',
    garnish: 'Orange zest',
    ingredients:
        '30 ml Gin, 30 ml Cointreau, 30 ml Lillet Blanc, 30 ml Fresh Lemon Juice, 1 dash Absinthe',
  ),
  Drink(
    id: 21,
    name: 'Cosmopolitan',
    method:
        'Add all ingredients into cocktail shaker filled with ice. Shake well and strain into large cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-cosmopolitan-6695cdae389dc.webp',
    garnish: 'Lemon twist',
    ingredients:
        '40 ml Vodka Citron, 15 ml Cointreau, 15 ml Fresh Lime Juice, 30 ml Cranberry Juice',
  ),
  Drink(
    id: 22,
    name: 'Cuba Libre',
    method: 'Build all ingredients in a highball glass filled with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-cuba-libre-6695cdb0a6f80.webp',
    garnish: 'Lime wedge',
    ingredients: '50 ml White Rum, 120 ml Cola, 10 ml Fresh Lime Juice',
  ),
  Drink(
    id: 23,
    name: 'Daiquiri',
    method:
        'In a cocktail shaker add all ingredients. Stir well to dissolve the sugar. Add ice and shake. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-daiquiri-6694910c5866e.webp',
    garnish: 'N/A',
    ingredients:
        '60 ml White Cuban Ron, 20 ml Fresh Lime Juice, 2 Bar Spoons Superfine Sugar',
  ),
  Drink(
    id: 24,
    name: 'Dark \'N\' Stormy',
    method:
        'In a highball glass filled with ice pour the ginger beer and top floating with the Rum.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-dark-n-stormy-6695d3e2bd94.webp',
    garnish: 'Lime wedge or slice',
    ingredients: '60 ml Goslings Rum, 100 ml Ginger Beer',
  ),
  Drink(
    id: 25,
    name: 'Don\'s Special Daiquiri',
    method:
        'Blend for a few seconds in a milkshake mixer with crushed ice and pour into a footed copo glass. Fill the glass with more crushed ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-dons-special-daiquiri-6695d3e89fd7.webp',
    garnish: '1/2 passion fruit',
    ingredients:
        '30 ml Gold Jamaican Rum, 15 ml Cuban Rum, 15 ml Passion Fruit Syrup, 15 ml Fresh lime juice, 15 ml Honey Syrup',
  ),
  Drink(
    id: 26,
    name: 'Dry Martini',
    method: '',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-dry-martini-6694910fb500c.webp',
    garnish:
        'Squeeze oil from lemon peel onto the drink, or garnish with a green olives if requested',
    ingredients: '60 ml Gin, 10 ml Dry Vermouth',
  ),
  Drink(
    id: 27,
    name: 'Espresso Martini',
    method:
        'Pour all ingredients into cocktail shaker, shake well with ice, strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-espresso-martini-6695d3a172fd3.webp',
    garnish: '3 coffee beans',
    ingredients:
        '50 ml Vodka, 30 ml Kahlúa, 10 ml Sugar Syrup, 1 strong Espresso',
  ),
  Drink(
    id: 28,
    name: 'Fernandito',
    method:
        'Pour the Fernet Branca into a double old fashioned glass with ice, fill the glass up with Cola. Gently stir.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-fernandito-6695d3a1a3586.webp',
    garnish: 'N/A',
    ingredients: '50 ml Fernet Branca, Fill up with Cola',
  ),
  Drink(
    id: 29,
    name: 'French 75',
    method:
        'Pour all the ingredients, except Champagne, into a shaker. Shake well and strain into a Champagne flute. Top up with Champagne.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-french-75-6695cdb175e06.webp',
    garnish: 'N/A',
    ingredients:
        '30 ml Gin, 15 ml Fresh Lemon Juice, 15 ml Sugar Syrup, 60 ml Champagne',
  ),
  Drink(
    id: 30,
    name: 'French Connection',
    method:
        'Pour all ingredients directly into old fashioned glass filled with ice cubes. Stir gently.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-french-connection-6695cdb3cc15f.webp',
    garnish: 'N/A',
    ingredients: '35 ml Cognac, 35 ml Amaretto',
  ),
  Drink(
    id: 31,
    name: 'French Martini',
    method:
        'Pour all ingredients into cocktail shaker, shake well with ice, strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-french-martini-6695d3a4acf5f.webp',
    garnish: 'Squeeze oil from lemon peel onto the drink',
    ingredients:
        '45 ml Vodka, 15 ml Raspberry Liqueur, 15 ml Fresh Pineapple Juice',
  ),
  Drink(
    id: 32,
    name: 'Garibaldi',
    method: 'Build all ingredients in a highball glass filled with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-garibaldi-6695cdb4cbf81.webp',
    garnish: 'Orange wedge',
    ingredients: '45 ml Bitter Campari, 120 ml Freshly Squeezed Orange Juice',
  ),
  Drink(
    id: 33,
    name: 'Gin Basil Smash',
    method:
        'Add all ingredients into shaker with ice. Shake vigorously and pour into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-gin-basil-smash-6695d3a4c0967.webp',
    garnish: 'N/A',
    ingredients:
        '60 ml Gin, 22.5 ml Freshly Squeezed Lemon Juice, 22.5 ml Sugar Syrup, 10 pcs Italian Basil leaves',
  ),
  Drink(
    id: 34,
    name: 'Gin Fizz',
    method:
        'Shake all ingredients with ice except soda water. Pour into thin tall Tumbler glass, top with a splash soda water.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-gin-fizz-6694910fc2eab.webp',
    garnish: 'Lemon slice, optional lemon zest',
    ingredients:
        '45 ml Gin, 30 ml Fresh Lemon Juice, 10 ml Simple Syrup, Splash of Soda Water',
  ),
  Drink(
    id: 35,
    name: 'Grand Margarita',
    method:
        'Rim the rock glass with good quality sea salt. Pour the ingredients into the shaker. Add ice to both glass and shaker. Shake hard for 10 seconds. Strain the drink into the glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-tommys-margarita-6695d3c7171ef.webp',
    garnish: 'Lime slice',
    ingredients:
        '45 ml Tequila 100% agave, 30 ml Grand Marnier, 15 ml Fresh Lime Juice',
  ),
  Drink(
    id: 36,
    name: 'Grasshopper',
    method:
        'Pour all ingredients into shaker filled with ice. Shake briskly for few seconds. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-grasshopper-6695cdb737498.webp',
    garnish: 'N/A',
    ingredients:
        '20 ml Crème de Cacao (White), 20 ml Crème de Menthe (Green), 20 ml Fresh Cream',
  ),
  Drink(
    id: 37,
    name: 'Hanky Panky',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-hanky-panky-66949112edbf5.webp',
    garnish: 'Orange zest',
    ingredients:
        '45 ml London Dry Gin, 45 ml Sweet Red Vermouth, 7.5 ml Fernet',
  ),
  Drink(
    id: 38,
    name: 'Hemingway Special',
    method:
        'Pour all ingredients into a shaker with ice. Shake well and strain into a large cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-hemingway-special-6695cdb814e5a.webp',
    garnish: 'N/A',
    ingredients:
        '60 ml Rum, 40 ml Grapefruit Juice, 15 ml Maraschino Luxardo, 15 ml Fresh Lime',
  ),
  Drink(
    id: 39,
    name: 'Horse\'s Neck',
    method:
        'Pour Cognac and ginger ale directly into highball glass with ice cubes. Stir gently.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-horses-neck-6695cdba5fadc.webp',
    garnish: 'Rind of one lemon spiral',
    ingredients:
        '40 ml Cognac, 120 ml Ginger Ale, Dash of Angostura Bitters (optional)',
  ),
  Drink(
    id: 40,
    name: 'IBA Tiki',
    method:
        'In a cocktail shaker muddle a thin slice of Gengibre, pour all other ingredients. Shake vigorously with ice. Strain into a chilled Tiki glass filled with pebbled ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-iba-tiki-6695d3a7e33fd.webp',
    garnish: 'Citruses and dehydrated pineapple slice',
    ingredients:
        '30 ml Ron Profundo Havana Club, 30 ml Ron Smoky Havana Club, 15 ml Licor Amaretto, 5 ml Licor Frangelico, 5 drops Maraschino Luxardo, 30 ml Passion Fruit Puree, 90 ml Fresh Pineapple Juice, 30 ml Fresh Lime Juice, 1 pc Ginger Slice',
  ),
  Drink(
    id: 41,
    name: 'Sea Breeze',
    method: 'Build all ingredients in a highball glass filled with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-sea-breeze-6695cdce015a8.webp',
    garnish: 'Orange zest and cherry',
    ingredients: '40 ml Vodka, 120 ml Cranberry Juice, 30 ml Grapefruit Juice',
  ),
  Drink(
    id: 42,
    name: 'Sex on the Beach',
    method: 'Build all ingredients in a highball glass filled with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-sex-on-the-beach-6695cdd0aecf3.webp',
    garnish: 'Half orange slice',
    ingredients:
        '40 ml Vodka, 20 ml Peach Schnapps, 40 ml Fresh Orange Juice, 40 ml Cranberry Juice',
  ),
  Drink(
    id: 43,
    name: 'Sherry Cobbler',
    method:
        'Combine sherry, sugar and orange and lemon wheels in a shaker with ice, shake briskly, strain into a Julep cup filled with crushed ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-sherry-cobbler-6695d3ba8bdb7.webp',
    garnish: 'Fresh berries, orange and lemon wheels',
    ingredients:
        '45 ml Amontillado sherry, 45 ml Palo Cortado, 1 tsp Superfine Sugar, 1/2 Orange Wheel, 1/2 Lemon Wheel',
  ),
  Drink(
    id: 44,
    name: 'Sidecar',
    method:
        'Pour all ingredients into cocktail shaker, shake well with ice, strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-sidecar-6694912cb8aa9.webp',
    garnish: 'N/A',
    ingredients: '50 ml Cognac, 20 ml Triple Sec, 20 ml Fresh Lemon Juice',
  ),
  Drink(
    id: 45,
    name: 'Singapore Sling',
    method:
        'Pour all ingredients into cocktail shaker filled with ice cubes. Shake well. Strain into Hurricane glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-singapore-sling-6695cdd136426.webp',
    garnish: 'Pineapple and maraschino cherry',
    ingredients:
        '30 ml Gin, 15 ml Cherry Sangue Morlacco, 7.5 ml Cointreau, 7.5 ml DOM Bénédictine, 120 ml Fresh Pineapple Juice, 15 ml Fresh Lime Juice, 10 ml Grenadine Syrup, A dash of Angostura bitters',
  ),
  Drink(
    id: 46,
    name: 'South Side',
    method:
        'Pour all ingredients into a cocktail shaker, shake well with ice, double-strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-south-side-6695d3bdcc9fe.webp',
    garnish: 'Mint sprigs',
    ingredients:
        '60 ml London dry Gin, 30 ml Fresh Lemon Juice, 15 ml Simple syrup, 5/6 Mint leaves, Few drops Egg white (Optional)',
  ),
  Drink(
    id: 47,
    name: 'Spicy Fifty',
    method:
        'Pour all ingredients into a cocktail shaker, shake well with ice, double-strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-spicy-fifty-6695d3bdd14b1.webp',
    garnish: 'Red chili pepper',
    ingredients:
        '50 ml Vodka Vanilla, 15 ml Elderflower Cordial, 15 ml Fresh Lime Juice, 10 ml Monin Honey Syrup, 2 thin Slices Red Chili Pepper',
  ),
  Drink(
    id: 48,
    name: 'Spritz',
    method:
        'Build all ingredients into a wine glass filled with ice. Stir gently.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-spritz-6695d3c0f113f.webp',
    garnish: 'Slice of orange',
    ingredients: '90 ml Prosecco, 60 ml Aperol, Splash of Soda water',
  ),
  Drink(
    id: 49,
    name: 'Stinger',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled martini cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-stinger-6694912ce0b8d.webp',
    garnish: 'Optional mint leaf',
    ingredients: '50 ml Cognac, 20 ml White Crème de Menthe',
  ),
  Drink(
    id: 50,
    name: 'Suffering Bastard',
    method:
        'Pour all ingredients into cocktail shaker except the ginger beer, shake well with ice. Pour unstrained into a Collins glass and top up with ginger beer.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-suffering-bastard-6695d3c1081c4.webp',
    garnish: 'Mint sprig and optionally an orange slice',
    ingredients:
        '30 ml Cognac or Brandy, 30 ml Gin, 15 ml Fresh Lime Juice, 2 Dashes Angostura Bitters, Top up Ginger beer',
  ),
  Drink(
    id: 51,
    name: 'Tequila Sunrise',
    method:
        'Pour tequila and orange juice into highball glass with ice. Add grenadine to create chromatic effect, do not stir.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-tequila-sunrise-6695cdd3da10a.webp',
    garnish: 'Half orange slice or an orange zest',
    ingredients:
        '45 ml Tequila, 90 ml Fresh Orange Juice, 15 ml Grenadine Syrup',
  ),
  Drink(
    id: 52,
    name: 'Three Dots and a Dash',
    method:
        'Pour all ingredients in a Blender with 12 ounces of crushed ice. Flash blend, pour into a footed copo glass and fill with more crushed ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-three-dots-and-a-dash-6695d3c3e2d24.webp',
    garnish: 'Three cherries and a rectangular chunk of pineapple',
    ingredients:
        '45 ml Rhum Martinique Agricole, 15 ml Blended Aged Rum, 7.5 ml Falernum, 7.5 ml Allspice Saint Elizabeth, 15 ml Fresh Lime Juice, 15 ml Fresh Orange juice, 15 ml Honey Syrup, 2 Dashes Angostura Bitters',
  ),
  Drink(
    id: 53,
    name: 'Tipperary',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled martini cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-tipperary-6695d3c453fd3.webp',
    garnish: 'Slice of orange',
    ingredients:
        '50 ml Irish Whiskey, 25 ml Sweet Red Vermouth, 15 ml Green Chartreuse, 2 Dashes Angostura Bitters',
  ),
  Drink(
    id: 54,
    name: 'Tommy\'s Margarita',
    method:
        'Pour all ingredients into a cocktail shaker, shake well with ice, strain into chilled rocks glass filled with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-tommys-margarita-6695d3c7171ef.webp',
    garnish: 'Lime slice',
    ingredients:
        '60 ml Tequila 100% agave, 30 ml Fresh Lime Juice, 30 ml Agave Nectar',
  ),
  Drink(
    id: 55,
    name: 'Trinidad Sour',
    method:
        'Pour all ingredients into a cocktail shaker, shake well with ice. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-trinidad-sour-6695d3c794a43.webp',
    garnish: 'N/A',
    ingredients:
        '45 ml Angostura Bitters, 30 ml Orgeat Syrup, 22.5 ml Fresh Lemon Juice, 15 ml Rye Whiskey',
  ),
  Drink(
    id: 56,
    name: 'Tuxedo',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled martini cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-tuxedo-6694912fd3b8f.webp',
    garnish: 'Cherry and lemon zest',
    ingredients:
        '30 ml Old Tom Gin, 30 ml Dry Vermouth, 1/2 Bar Spoon Maraschino Luxardo, 1/4 Bar Spoon Absinthe, 3 Dashes Orange Bitters',
  ),
  Drink(
    id: 57,
    name: 'Ve.N.To',
    method:
        'Pour all ingredients into the shaker. Shake vigorously with ice. Strain into a chilled small tumbler glass filled with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-new-era-vento-6695d3ca45bc2.webp',
    garnish: 'Lemon zest and white grapes',
    ingredients:
        '45 ml White Smooth Grappa, 22.5 ml Fresh lemon Juice, 15 ml Honey mix (replace water with chamomile), 15 ml Chamomile cordial, Few Drops of Egg White (Optional)',
  ),
  Drink(
    id: 58,
    name: 'Vesper',
    method:
        'Pour all ingredients into cocktail shaker filled with ice cubes. Shake and strain into a chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-vesper-6695cdd43284b.webp',
    garnish: 'Lemon zest',
    ingredients: '45 ml Gin, 15 ml Vodka, 7.5 ml Lillet Blanc',
  ),
  Drink(
    id: 59,
    name: 'Vieux Carré',
    method:
        'Pour all ingredients into mixing glass with ice cubes. Stir well. Strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-vieux-carre-6694913015248.webp',
    garnish: 'Orange zest and maraschino cherry',
    ingredients:
        '30 ml Rye Whiskey, 30 ml Cognac, 30 ml Sweet Vermouth, 1 Bar Spoon Bénédictine, 2 Dashes Peychaud’s Bitters',
  ),
  Drink(
    id: 60,
    name: 'Whiskey Sour',
    method:
        'Pour all ingredients into cocktail shaker filled with ice. Shake well. Strain into cobbler glass. If served “On the rocks”, strain into old fashioned glass with ice.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-whiskey-sour-66949132e6ae9.webp',
    garnish: 'Half orange slice and maraschino cherry (optionally orange zest)',
    ingredients:
        '45 ml Bourbon Whiskey, 25 ml Fresh Lemon Juice, 20 ml Sugar Syrup, Few Drops of Egg White (Optional)',
  ),
  Drink(
    id: 61,
    name: 'White Lady',
    method:
        'Pour all ingredients into cocktail shaker, shake well with ice, strain into chilled cocktail glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-the-unforgettables-white-lady-6694913318105.webp',
    garnish: 'N/A',
    ingredients: '40 ml Gin, 30 ml Triple Sec, 20 ml Fresh Lemon Juice',
  ),
  Drink(
    id: 62,
    name: 'Zombie',
    method:
        'Add all ingredients into an electric blender with 170 grams of cracked ice. Pulse/blend for a few seconds. Serve in a tall tumbler glass.',
    imageUrl:
        'https://iba-world.com/wp-content/uploads/2024/07/iba-cocktail-contemporary-classics-zombie-6695cdd6cef05.webp',
    garnish: 'Mint leaves',
    ingredients:
        '45 ml Jamaican dark rum, 45 ml Gold Puerto Rican rum, 30 ml Demerara Rum, 20 ml Fresh lime juice, 15 ml Falernum, 15 ml Donn\'s Mix, 1 tsp Grenadine syrup, 1 dash Angostura bitters, 6 drops Pernod',
  ),
];
