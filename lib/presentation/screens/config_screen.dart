import 'package:drinks_mobile_app/domain/navigation_drawer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings menu'),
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
      ),
      body: MenuItems(),
    );
  }
}

class CardData {
  const CardData(this.title, this.info, this.route, this.icon);

  final String title;
  final String info;
  final String route;
  final IconData icon;
}

List<CardData> cards = [
  CardData(
    "Color theme",
    "Personalize your app theme",
    '/color-palette',
    Icons.format_paint_rounded,
  ),
  CardData(
    "Text theme",
    "Change Size and Font",
    '/text-palette',
    Icons.text_fields_outlined,
  ),
];

class MenuItems extends StatefulWidget {
  const MenuItems({super.key});

  @override
  State<MenuItems> createState() => _MenuItemsState();
}

class _MenuItemsState extends State<MenuItems> {
  bool isDeveloperMode = true;
  bool checkBoxMode = false;
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: cards.length,
      itemBuilder: (context, index) => _ItemCards(cardData: cards[index]),
    );
  }
}

class _ItemCards extends StatelessWidget {
  final CardData cardData;

  const _ItemCards({required this.cardData});

  @override
  Widget build(BuildContext context) {
    var textStyle = Theme.of(context).textTheme;

    return Card(
      child: ListTile(
        minTileHeight: 80,
        title: Text(cardData.title, style: textStyle.titleLarge),
        subtitle: Text(cardData.info, style: textStyle.titleSmall),
        leading: Icon(cardData.icon),
        onTap: () => context.push(cardData.route),
      ),
    );
  }
}
