import 'package:material_ui/material_ui.dart';

import '../../parsing/categorise.dart';
import '../../ui/app_colors.dart';
import '../../ui/app_icons.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_theme.dart';
import '../../ui/glass.dart';
import '../../ui/switches.dart';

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
}) => showAppSheet<CategoryChoice>(
  context,
  title: title,
  children: (_) => [_CategoryOptions(selected, guesses, offerOnlyThisOne)],
);

class _CategoryOptions extends StatefulWidget {
  const _CategoryOptions(this.selected, this.guesses, this.offerOnlyThisOne);

  final Category? selected;
  final List<Category> guesses;
  final bool offerOnlyThisOne;

  @override
  State<_CategoryOptions> createState() => _CategoryOptionsState();
}

class _CategoryOptionsState extends State<_CategoryOptions> {
  bool _onlyThisOne = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.offerOnlyThisOne)
        AppRow(
          title: 'Only this one',
          subtitle: _onlyThisOne
              ? 'Other payments to this merchant stay as they are'
              : 'Applies to all past and future payments to this merchant',
          trailing: GlassSwitch(isOn: _onlyThisOne),
          onTap: () => setState(() => _onlyThisOne = !_onlyThisOne),
        ),
      if (widget.guesses.isNotEmpty) ..._section('Best guesses', widget.guesses),
      for (final group in CategoryGroup.values)
        ..._section(group.label, [
          for (final category in Category.values)
            if (category.group == group) category,
        ]),
    ],
  );

  List<Widget> _section(String heading, List<Category> categories) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(2, 16, 2, 8),
      child: Semantics(
        header: true,
        child: Text(
          heading,
          style: AppText.small.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.of(context).soft,
          ),
        ),
      ),
    ),
    LayoutBuilder(
      builder: (context, constraints) {
        // Two columns, unless the text is large.
        final columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 1 : 2;
        final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in categories)
              SizedBox(
                width: width,
                child: CategoryOption(
                  category,
                  isSelected: category == widget.selected,
                  onTap: () =>
                      Navigator.pop(context, (category: category, onlyThisOne: _onlyThisOne)),
                ),
              ),
          ],
        );
      },
    ),
  ];
}

class CategoryOption extends StatelessWidget {
  const CategoryOption(this.category, {super.key, required this.isSelected, required this.onTap});

  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: isSelected,
    child: Glass(
      radius: 22,
      color: category.color.withValues(alpha: isSelected ? 0.34 : 0.1),
      padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
      child: Row(
        spacing: 9,
        children: [
          IconOrb(category.icon, color: category.color),
          Expanded(
            child: Text(
              category.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.row.copyWith(fontSize: 13.5, height: 1.15),
            ),
          ),
          if (isSelected) const Icon(AppIcons.checkBold, size: 16),
        ],
      ),
    ),
  );
}
