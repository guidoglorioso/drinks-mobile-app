import 'package:drinks_mobile_app/domain/navigation_drawer.dart';
import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:drinks_mobile_app/presentation/providers/drinks_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DetailScreen extends ConsumerStatefulWidget {
  Drink drink;

  DetailScreen({super.key, required this.drink});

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
      body: Container(
        color: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: drink.imageUrl.isEmpty
                    ? Container(width: 300, height: 500, color: Colors.white)
                    : Image.network(
                        drink.imageUrl,
                        height: 500,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) {
                            return child;
                          }
                          return SizedBox(
                            width: 60,
                            height: 60,
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
              ),
              SizedBox(height: 30),

              _InformationDrink(drink: drink),

              FilledButton.icon(
                icon: Icon(Icons.edit),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(300, 50),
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
    );
  }
}

class _InformationDrink extends StatelessWidget {
  final Drink drink;
  const _InformationDrink({required this.drink});

  @override
  Widget build(BuildContext context) {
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
      height: 160,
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
              child: SizedBox(width: 330, child: items[index]),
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
              const SizedBox(height: 8.0),
              Text(description, style: styleTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
