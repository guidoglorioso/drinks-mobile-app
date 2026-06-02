import 'package:cached_network_image/cached_network_image.dart';
import 'package:drinks_mobile_app/domain/navigation_drawer.dart';
import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:drinks_mobile_app/presentation/providers/drinks_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DetailScreen extends ConsumerStatefulWidget {
  final Drink drink;

  const DetailScreen({super.key, required this.drink});

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  late bool setFav;
  late Drink drink;

  @override
  void initState() {
    super.initState();
    drink = widget.drink;
    setFav = drink.isFav;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    final double screenWidth = screenSize.width; // Ancho total (100%)
    final double screenHeight = screenSize.height; // Alto total (100%)
    final theme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(drink.name, style: TextStyle(fontSize: 30))),
        backgroundColor: theme.surface,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20.0),
          child: IconButton(
            onPressed: () => MainContainerScreen.openDrawer(),
            icon: Icon(Icons.menu),
            iconSize: 35,
            highlightColor: Colors.grey[300],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: IconButton(
              onPressed: () async {
                // Optimistic UI update
                setState(() => setFav = !setFav);
                try {
                  await ref
                      .read(appDrinksProvider.notifier)
                      .likeDrink(setFav, drink.id);
                } catch (e) {
                  // Revert on failure and show error
                  setState(() => setFav = !setFav);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Like action failed: ${e.toString()}'),
                    ),
                  );
                }
              },
              icon: Icon(Icons.star),
              color: setFav ? Colors.yellowAccent : Colors.grey,
              iconSize: 35,
              highlightColor: Colors.grey[300],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.all(25.0),
          child: Center(
            child: Column(
              children: [
                SizedBox(height: screenHeight * 0.012), // 1
                ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: drink.imageUrl.isEmpty
                      ? Container(
                          width: 300,
                          height: screenHeight * 0.500,
                          color: Colors.white,
                        )
                      : CachedNetworkImage(
                          imageUrl: drink.imageUrl,
                          height: screenHeight * 0.500,
                          width: 300,
                          fit: BoxFit.cover,
                          // Reemplaza al loadingBuilder
                          placeholder: (context, url) => const SizedBox(
                            width: 20,
                            height: 20,
                            child: Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          // Reemplaza al errorBuilder
                          errorWidget: (context, url, error) => Container(
                            width: 300,
                            height: screenHeight * 0.500,
                            color: Colors.white,
                            child: const Icon(
                              Icons.broken_image,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                ),
                SizedBox(height: screenHeight * 0.012),

                _InformationDrink(drink: drink),

                SizedBox(height: screenHeight * 0.012),
                FilledButton.icon(
                  // 5
                  icon: Icon(Icons.edit),
                  style: FilledButton.styleFrom(
                    minimumSize: Size(screenWidth * 0.78, screenHeight * 0.06),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        30.0,
                      ), // A mayor número, más redondeado
                    ),
                  ),
                  onPressed: () async {
                    final bebida = await context.push<Drink>(
                      '/edit-drink',
                      extra: drink,
                    );
                    if (bebida != null && mounted) {
                      setState(() {
                        drink = bebida;
                      });
                    }
                  },
                  label: Text("Edit drink"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InformationDrink extends StatelessWidget {
  final Drink drink;
  const _InformationDrink({required this.drink});

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    final double screenWidth = screenSize.width; // Ancho total (100%)
    final double screenHeight = screenSize.height; // Alto total (100%)
    // Lista horizontal con altura fija para evitar problemas de medida
    final items = [
      _ItemInformationDrink(
        title: 'Ingredients',
        description: drink.ingredients,
      ),
      _ItemInformationDrink(title: 'Method', description: drink.method),
      _ItemInformationDrink(title: 'Garnish', description: drink.garnish),
    ];

    return SizedBox(
      height: (screenHeight * 0.2),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 12.0,
            ),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(width: screenWidth * 0.73, child: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _ItemInformationDrink extends StatelessWidget {
  const _ItemInformationDrink({required this.title, required this.description});

  final String title;

  final String description;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    final double screenWidth = screenSize.width; // Ancho total (100%)
    final double screenHeight = screenSize.height; // Alto total (100%)

    var styleTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Scrollbar(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: styleTheme.headlineSmall),
              SizedBox(height: screenHeight * 0.01),
              Text(description, style: styleTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
