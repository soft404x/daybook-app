import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../../app/l10n/strings.dart';
import 'controls.dart';

enum DaybookTab {
  journal,
  calendar,
  reflect,
  insights,
  settings;

  String get path => '/$name';
  String label(Strings s) => switch (this) {
    journal => s.journal,
    calendar => s.calendar,
    reflect => s.reflect,
    insights => s.insights,
    settings => s.settings,
  };
}

class DaybookNavBar extends StatelessWidget {
  const DaybookNavBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });
  final DaybookTab selected;
  final ValueChanged<DaybookTab> onSelected;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.tokens.background,
      border: Border(top: BorderSide(color: context.tokens.line)),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        DaybookTokens.sm,
        DaybookTokens.sm,
        DaybookTokens.sm,
        DaybookTokens.navBottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final tab in DaybookTab.values)
            Expanded(child: _item(context, tab)),
        ],
      ),
    ),
  );
  Widget _item(BuildContext context, DaybookTab tab) {
    final active = tab == selected;
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: () => onSelected(tab),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DaybookTokens.row),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: DaybookTokens.row,
                height: DaybookTokens.navHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? DaybookTokens.black : null,
                  borderRadius: BorderRadius.circular(DaybookTokens.pill),
                  border:
                      active && context.tokens.background == DaybookTokens.black
                      ? Border.all(color: context.tokens.muted)
                      : null,
                ),
                child: DaybookIcon(
                  tab.name,
                  color: active ? DaybookTokens.white : context.tokens.muted,
                ),
              ),
              const SizedBox(height: DaybookTokens.navGap),
              Text(
                tab.label(context.strings),
                textAlign: TextAlign.center,
                style: context.type.labelSmall!.copyWith(
                  color: active ? context.tokens.ink : context.tokens.muted,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
