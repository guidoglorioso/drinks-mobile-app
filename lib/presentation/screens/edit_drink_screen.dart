import 'package:drinks_mobile_app/domain/db_helper_drinks.dart';
import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:drinks_mobile_app/presentation/providers/drinks_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class EditDrinkScreen extends ConsumerStatefulWidget {
  const EditDrinkScreen({super.key, required this.drink});

  final Drink drink;

  @override
  ConsumerState<EditDrinkScreen> createState() => _EditDrinkScreenState();
}

class _EditDrinkScreenState extends ConsumerState<EditDrinkScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _methodCtrl;
  late final TextEditingController _imageCtrl;
  late final TextEditingController _garnishCtrl;
  late final TextEditingController _ingredientsCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.drink.name);
    _methodCtrl = TextEditingController(text: widget.drink.method);
    _imageCtrl = TextEditingController(text: widget.drink.imageUrl);
    _garnishCtrl = TextEditingController(text: widget.drink.garnish);
    _ingredientsCtrl = TextEditingController(text: widget.drink.ingredients);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _methodCtrl.dispose();
    _imageCtrl.dispose();
    _garnishCtrl.dispose();
    _ingredientsCtrl.dispose();
    super.dispose();
  }

  Future<void> _onDone() async {
    setState(() => _saving = true);

    final updated = Drink(
      id: widget.drink.id,
      name: _nameCtrl.text.trim(),
      method: _methodCtrl.text.trim(),
      imageUrl: _imageCtrl.text.trim(),
      garnish: _garnishCtrl.text.trim(),
      ingredients: _ingredientsCtrl.text.trim(),
      isFav: widget.drink.isFav,
    );

    try {
      final ok = await DbHelperDrinks.instance.editDrinkDB(
        widget.drink.id,
        updated,
      );
      if (!ok) throw Exception('No se pudo actualizar en la base de datos');

      // Actualizar el provider localmente
      final current = ref.read(appDrinksProvider);
      final idx = current.indexWhere((d) => d.id == widget.drink.id);
      if (idx != -1) {
        final newList = List<Drink>.from(current);
        newList[idx] = updated;
        ref.read(appDrinksProvider.notifier).state = newList;
      } else {
        final newList = List<Drink>.from(current)..add(updated);
        ref.read(appDrinksProvider.notifier).state = newList;
      }

      if (mounted) context.pop(updated);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving drink: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _onCancel() {
    context.pop(widget.drink);
  }

  Future<void> _onDelete() async {
    final notif = ref.read(appDrinksProvider.notifier);
    await notif.removeDrink(widget.drink.id);
    if (!context.mounted) return;
    context.pop();
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Edit Drink ${widget.drink.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Name',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    style: TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.surfaceContainerLowest,
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Image URL',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _imageCtrl,
                    style: TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.surfaceContainerLowest,
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Ingredients',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _ingredientsCtrl,
                    style: TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.surfaceContainerLowest,
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    maxLines: 4,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Method',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _methodCtrl,
                    style: TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.surfaceContainerLowest,
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Garnish',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _garnishCtrl,
                    style: TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: theme.surfaceContainerLowest,
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    maxLines: 2,
                    keyboardType: TextInputType.multiline,
                  ),
                  const SizedBox(height: 25),
                  FilledButton.icon(
                    onPressed: () => showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text("Delete item"),
                        content: Text(
                          "Are you sure you want to delete this item?",
                        ),
                        actions: [
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text("Cancel"),
                          ),
                          FilledButton(
                            onPressed: () async {
                              await _onDelete();
                            },
                            child: Text("Delete"),
                          ),
                        ],
                      ),
                    ),
                    label: Text("Delete"),
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  ),
                  if (_saving)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _onCancel,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text('Cancel', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _onDone,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text('Apply', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
