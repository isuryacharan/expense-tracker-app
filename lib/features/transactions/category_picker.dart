import 'package:material_ui/material_ui.dart';

import '../../parsing/categorise.dart';

extension CategoryIcon on Category {
  IconData get icon => switch (this) {
    Category.food => Icons.restaurant,
    Category.groceries => Icons.shopping_basket_outlined,
    Category.personalCare => Icons.fitness_center,
    Category.fuel => Icons.local_gas_station_outlined,
    Category.transport => Icons.directions_car_outlined,
    Category.travel => Icons.flight_outlined,
    Category.homeServices => Icons.home_repair_service_outlined,
    Category.mobile => Icons.wifi,
    Category.subscriptions => Icons.subscriptions_outlined,
    Category.gifts => Icons.card_giftcard,
    Category.insurance => Icons.shield_outlined,
    Category.loans => Icons.request_quote_outlined,
    Category.investments => Icons.savings_outlined,
    Category.taxes => Icons.account_balance_outlined,
    Category.charges => Icons.credit_card_outlined,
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

  /// Shown first, so the likely ones need no scrolling.
  List<Category> guesses = const [],

  /// Offers "Only this one" when a choice would otherwise apply to every payment to a merchant.
  bool offerOnlyThisOne = false,
}) => showModalBottomSheet<CategoryChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _CategorySheet(title, selected, guesses, offerOnlyThisOne),
);

class _CategorySheet extends StatefulWidget {
  const _CategorySheet(this.title, this.selected, this.guesses, this.offerOnlyThisOne);

  final String title;
  final Category? selected;
  final List<Category> guesses;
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
        if (widget.guesses.isNotEmpty) ...[
          _heading('Best guesses'),
          for (final category in widget.guesses) _option(category),
        ],
        for (final group in CategoryGroup.values) ...[
          _heading(group.label),
          for (final category in Category.values)
            if (category.group == group) _option(category),
        ],
      ],
    ),
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );

  Widget _option(Category category) => ListTile(
    dense: true,
    leading: Icon(category.icon),
    title: Text(category.label, style: Theme.of(context).textTheme.bodyLarge),
    selected: category == widget.selected,
    trailing: category == widget.selected ? const Icon(Icons.check) : null,
    onTap: () => Navigator.pop(context, (category: category, onlyThisOne: _onlyThisOne)),
  );
}
