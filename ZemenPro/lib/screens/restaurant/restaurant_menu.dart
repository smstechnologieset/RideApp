import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/pro_models.dart';
import '../../core/state/pro_store.dart';
import '../../core/theme/pro_colors.dart';
import '../../main.dart';
import '../../widgets/pro_ui.dart';
import 'restaurant_shell.dart';

class RestaurantMenuScreen extends StatefulWidget {
  const RestaurantMenuScreen({super.key});

  @override
  State<RestaurantMenuScreen> createState() => _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  String _category = 'All';

  Future<void> _edit(BuildContext context, ProStore store, MenuItem? item) async {
    final result = await showProSheet<MenuItem>(
      context,
      title: item == null ? 'Add menu item' : 'Edit menu item',
      child: _MenuEditor(item: item),
    );
    if (result == null) return;
    if (item == null) {
      await store.addMenuItem(result);
      if (context.mounted) proSnack(context, '${result.name} added to the menu');
    } else {
      await store.updateMenuItem(result);
      if (context.mounted) proSnack(context, '${result.name} updated');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = ProScope.of(context);
    final categories = [
      'All',
      ...{for (final item in store.restaurant.menu) item.category},
    ];
    final menu = store.restaurant.menu
        .where((m) => _category == 'All' || m.category == _category)
        .toList();
    final available = store.restaurant.menu.where((m) => m.available).length;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const RestaurantHeader(),
          ProPageHeader(
            title: 'Menu',
            subtitle:
                '${store.restaurant.menu.length} dishes · $available available',
            trailing: IconButton(
              onPressed: () => _edit(context, store, null),
              icon: const Icon(Icons.add_circle_rounded),
              color: ProColors.primary,
            ),
          ),
          SizedBox(
            height: 34,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = category == _category;
                return Material(
                  color: selected ? ProColors.ink : Colors.white,
                  borderRadius: BorderRadius.circular(99),
                  child: InkWell(
                    onTap: () => setState(() => _category = category),
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: selected ? ProColors.ink : ProColors.line,
                        ),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : ProColors.muted,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: menu.isEmpty
                ? ProEmpty(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'No dishes here yet',
                    body: 'Add your first dish and it will appear for customers.',
                    action: 'Add menu item',
                    onAction: () => _edit(context, store, null),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: menu.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) {
                      final item = menu[index];
                      return _MenuTile(
                        item: item,
                        onEdit: () => _edit(context, store, item),
                        onToggle: () => store.toggleMenuAvailability(item.id),
                        onDelete: () => _delete(context, store, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    ProStore store,
    MenuItem item,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${item.name}?'),
        content: const Text(
          'It will disappear from the menu. Past orders keep their history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: ProColors.danger),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await store.deleteMenuItem(item.id);
    if (context.mounted) proSnack(context, '${item.name} removed');
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.item,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });
  final MenuItem item;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final image = item.image.isNotEmpty
        ? item.image
        : switch (item.category.toLowerCase()) {
            'coffee' => 'assets/images/food/coffee.webp',
            'pizza' => 'assets/images/food/pizza.webp',
            _ => 'assets/images/food/habesha.webp',
          };
    return ProCard(
      padding: const EdgeInsets.all(11),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              image,
              width: 58,
              height: 58,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 58,
                height: 58,
                color: ProColors.canvas,
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: ProColors.muted,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    if (item.fasting)
                      const ProPill('Fasting', color: ProColors.emerald, dense: true),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: ProColors.muted,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      birr(item.priceBirr),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ProColors.primary,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      item.category,
                      style: const TextStyle(
                        fontSize: 9.5,
                        color: ProColors.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              Switch(
                value: item.available,
                onChanged: (_) => onToggle(),
                activeThumbColor: ProColors.emerald,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                padding: EdgeInsets.zero,
                iconSize: 18,
                icon: const Icon(Icons.more_horiz_rounded,
                    color: ProColors.muted),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit dish')),
                  PopupMenuItem(value: 'delete', child: Text('Remove dish')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuEditor extends StatefulWidget {
  const _MenuEditor({this.item});
  final MenuItem? item;

  @override
  State<_MenuEditor> createState() => _MenuEditorState();
}

class _MenuEditorState extends State<_MenuEditor> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _categoryController;
  late String _category;
  late bool _available;
  late bool _fasting;
  late bool _halal;
  String? _error;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _description = TextEditingController(text: item?.description ?? '');
    _price = TextEditingController(text: item == null ? '' : '${item.priceBirr}');
    _category = item?.category ?? 'Habesha';
    _categoryController = TextEditingController(text: _category);
    _available = item?.available ?? true;
    _fasting = item?.fasting ?? false;
    _halal = item?.halal ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.trim());
    if (_name.text.trim().length < 2) {
      setState(() => _error = 'Give the dish a name.');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = 'Enter a price in whole Birr.');
      return;
    }
    final item = MenuItem(
      id: widget.item?.id ??
          'DISH-${DateTime.now().millisecondsSinceEpoch % 100000}',
      name: _name.text.trim(),
      description: _description.text.trim(),
      priceBirr: price,
      category: _category.trim().isEmpty ? 'Habesha' : _category.trim(),
      available: _available,
      fasting: _fasting,
      halal: _halal,
      image: widget.item?.image ?? '',
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Dish name',
            hintText: 'e.g. Special tibs',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _description,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Description',
            hintText: 'What is in it?',
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _price,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Price',
                  suffixText: 'ETB',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _categoryController,
                readOnly: true,
                onTap: () async {
                  final value = await showDialog<String>(
                    context: context,
                    builder: (context) => SimpleDialog(
                      title: const Text('Category'),
                      children: [
                        for (final c in [
                          'Habesha',
                          'Coffee',
                          'Pizza',
                          'Fast food',
                          'Drinks',
                          'Dessert',
                        ])
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(context, c),
                            child: Text(c),
                          ),
                      ],
                    ),
                  );
                  if (value != null) {
                    setState(() => _category = value);
                    _categoryController.text = value;
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Category',
                  suffixIcon: Icon(Icons.expand_more_rounded, size: 18),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _available,
          onChanged: (v) => setState(() => _available = v),
          title: const Text('Available today',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          activeThumbColor: ProColors.emerald,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _fasting,
          onChanged: (v) => setState(() => _fasting = v),
          title: const Text('Fasting dish',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          activeThumbColor: ProColors.emerald,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _halal,
          onChanged: (v) => setState(() => _halal = v),
          title: const Text('Halal',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          activeThumbColor: ProColors.emerald,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _error!,
              style: const TextStyle(fontSize: 11, color: ProColors.danger),
            ),
          ),
        const SizedBox(height: 6),
        ElevatedButton(
          onPressed: _save,
          child: Text(widget.item == null ? 'Add to menu' : 'Save changes'),
        ),
      ],
    );
  }
}
