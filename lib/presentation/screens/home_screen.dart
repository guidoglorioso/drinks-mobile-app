import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:drinks_mobile_app/domain/navigation_drawer.dart';
import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:drinks_mobile_app/presentation/providers/drinks_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// widget principal
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static bool activeFavs = false;
  final ScrollController _mainScrollController = ScrollController();
  @override
  Widget build(BuildContext context) {
    //final textStyle = Theme.of(context).textTheme;
    final drinks = ref.watch(appDrinksProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        ref.read(appDrinksProvider.notifier).getAllDrinks();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Drinks Menu'),
          centerTitle: true,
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
                onPressed: () {
                  setState(() {
                    activeFavs = !activeFavs;
                    if (activeFavs) {
                      ref.read(appDrinksProvider.notifier).filterByLike();
                    } else {
                      ref.read(appDrinksProvider.notifier).getAllDrinks();
                    }
                  });
                },
                icon: Icon(Icons.star),
                color: activeFavs ? Colors.yellowAccent : Colors.grey,
                iconSize: 35,
                highlightColor: Colors.grey[300],
              ),
            ),
          ],
        ),

        body: drinks.isNotEmpty
            ? _DrinkList(
                drinks: drinks,
                scrollController: _mainScrollController,
              )
            : _NotFoundSearch(),
        floatingActionButton: FloatingButtoms(
          floatingScrollControler: _mainScrollController,
        ),
      ),
    );
  }
}

class _NotFoundSearch extends StatelessWidget {
  const _NotFoundSearch();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          'Drinks not found',
          style: TextStyle(fontSize: 18),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class FloatingButtoms extends StatefulWidget {
  final ScrollController floatingScrollControler;
  const FloatingButtoms({super.key, required this.floatingScrollControler});

  @override
  State<FloatingButtoms> createState() => _FloatingButtomsState();
}

class _FloatingButtomsState extends State<FloatingButtoms> {
  bool _isFabVisible = true;

  @override
  void initState() {
    super.initState();
    // Escuchamos los movimientos del scroll
    widget.floatingScrollControler.addListener(_listenScroll);
  }

  @override
  void dispose() {
    widget.floatingScrollControler.removeListener(_listenScroll);
    widget.floatingScrollControler.dispose();
    super.dispose();
  }

  // Lógica para ocultar/mostrar según la dirección del scroll
  void _listenScroll() {
    // Si scrolea hacia abajo y el FAB está visible -> lo ocultamos
    if (widget.floatingScrollControler.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (_isFabVisible) {
        setState(() {
          _isFabVisible = false;
        });
      }
    }
    // Si scrolea hacia arriba y el FAB está oculto se muestra
    else if (widget.floatingScrollControler.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_isFabVisible) {
        setState(() {
          _isFabVisible = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      offset: _isFabVisible
          ? Offset.zero
          : const Offset(0, 2), // Se desliza hacia abajo para ocultarse,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: _isFabVisible ? 1.0 : 0.0,
        child: Column(
          mainAxisSize:
              MainAxisSize.min, // Ajusta la columna al tamaño de los botones
          crossAxisAlignment: CrossAxisAlignment.end, // Los alinea a la derecha
          children: [SearchBarManager(), SizedBox(height: 10), AddBarManager()],
        ),
      ),
    );
  }
}

class AddBarManager extends ConsumerStatefulWidget {
  const AddBarManager({super.key});

  @override
  ConsumerState<AddBarManager> createState() => _AddBarManagerState();
}

class _AddBarManagerState extends ConsumerState<AddBarManager> {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.large(
      heroTag: 'fab_search_big_${identityHashCode(this)}',
      onPressed: () async => await context.push<Drink>(
        '/edit-drink',
        extra: Drink(
          id: -1, // Esto indica que es una bebida nueva
          name: "",
          method: "",
          imageUrl: "",
          garnish: "",
          ingredients: "",
        ),
      ),
      backgroundColor: Colors.blueAccent,

      child: Icon(Icons.add),
    );
  }
}

class SearchBarManager extends ConsumerStatefulWidget {
  const SearchBarManager({super.key});

  @override
  ConsumerState<SearchBarManager> createState() => _SearchBarManager();
}

class _SearchBarManager extends ConsumerState<SearchBarManager> {
  OverlayEntry? _overlayEntry;
  final FocusNode _searchFocusNode = FocusNode();

  void showSearchBar() {
    if (_overlayEntry == null) {
      _overlayEntry = createSearchBar(context);
      Overlay.of(context).insert(_overlayEntry!);

      // foco en el cuadro de busqueda
      _searchFocusNode.requestFocus();
    }
  }

  void hideSearchBar() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'fab_search_mini_${identityHashCode(this)}',
      onPressed: showSearchBar,
      child: Icon(Icons.search),
    );
  }

  OverlayEntry createSearchBar(BuildContext context) {
    return OverlayEntry(
      builder: (context) => Stack(
        // Primer widget
        children: [
          GestureDetector(
            onTap: () => hideSearchBar(),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(color: Colors.transparent.withOpacity(0.1)),
            ),
          ),

          // Segundo widget
          Positioned(
            bottom: MediaQuery.of(context).size.height / 2,
            left: MediaQuery.of(context).size.width * 0.1,
            width: MediaQuery.of(context).size.width * 0.8,
            child: Material(
              color: Colors.transparent,
              child: SearchBar(
                focusNode: _searchFocusNode,
                hintText: "Busqueda",
                onSubmitted: (value) {
                  hideSearchBar();
                  value == ''
                      ? ref.read(appDrinksProvider.notifier).getAllDrinks()
                      : ref
                            .read(appDrinksProvider.notifier)
                            .filterByName(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrinkList extends StatelessWidget {
  final List<Drink> drinks;
  final ScrollController scrollController;
  const _DrinkList({required this.drinks, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      itemCount: drinks.length,
      itemBuilder: (context, index) => _ItemDrink(drink: drinks[index]),
    );
  }
}

class _ItemDrink extends ConsumerWidget {
  final Drink drink;

  const _ItemDrink({required this.drink});

  @override
  Widget build(BuildContext context, ref) {
    var textStyle = Theme.of(context).textTheme;

    return Card(
      child: ListTile(
        minTileHeight: 80,
        title: Text(drink.name, style: textStyle.titleLarge),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: drink.imageUrl.isEmpty
              ? Container(width: 40, height: 60, color: Colors.white)
              : CachedNetworkImage(
                  imageUrl: drink.imageUrl,
                  height: 60,
                  width: 40,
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
                    width: 40,
                    height: 60,
                    color: Colors.white,
                    child: const Icon(
                      Icons.broken_image,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ),
                ),
        ),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () => context.push('/detail', extra: drink),
        onLongPress: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Delete Item'),
              content: Text('Are you sure you want to delete this item?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ref.read(appDrinksProvider.notifier).removeDrink(drink.id);
                  },
                  child: Text('Delete'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
