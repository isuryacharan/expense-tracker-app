import 'package:material_ui/material_ui.dart';

import '../../parsing/categorise.dart';

extension CategoryIcon on Category {
  IconData get icon => switch (this) {
    Category.food => Icons.restaurant,
    Category.groceries => Icons.shopping_basket_outlined,
    Category.travel => Icons.directions_car_outlined,
    Category.shopping => Icons.shopping_bag_outlined,
    Category.bills => Icons.receipt_long_outlined,
    Category.home => Icons.home_outlined,
    Category.health => Icons.medical_services_outlined,
    Category.entertainment => Icons.movie_outlined,
    Category.education => Icons.school_outlined,
    Category.family => Icons.people_outline,
    Category.other => Icons.more_horiz,
  };
}

typedef CategoryChoice = ({Category category, bool onlyThisOne});

/// Asks for a category. Returns null when the sheet is closed without choosing.
Future<CategoryChoice?> pickCategory(
  BuildContext context, {
  required String title,
  Category? selected,

  /// Offers "Only this one" when a choice would otherwise apply to every payment to a merchant.
  bool offerOnlyThisOne = false,
}) => showModalBottomSheet<CategoryChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _CategorySheet(title, selected, offerOnlyThisOne),
);

class _CategorySheet extends StatefulWidget {
  const _CategorySheet(this.title, this.selected, this.offerOnlyThisOne);

  final String title;
  final Category? selected;
  final bool offerOnlyThisOne;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  bool _onlyThisOne = false;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(title: Text(widget.title, style: Theme.of(context).textTheme.titleMedium)),
        if (widget.offerOnlyThisOne)
          SwitchListTile(
            title: const Text('Only this one'),
            subtitle: Text(
              _onlyThisOne
                  ? 'Other payments to this merchant stay as they are'
                  : 'Applies to all past and future payments to this merchant',
            ),
            value: _onlyThisOne,
            onChanged: (value) => setState(() => _onlyThisOne = value),
          ),
        for (final category in Category.values)
          ListTile(
            dense: true,
            leading: Icon(category.icon),
            title: Text(category.label, style: Theme.of(context).textTheme.bodyLarge),
            selected: category == widget.selected,
            trailing: category == widget.selected ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, (category: category, onlyThisOne: _onlyThisOne)),
          ),
      ],
    ),
  );
}
