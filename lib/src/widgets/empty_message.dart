import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';

class EmptyMessage extends StatelessWidget {
  const EmptyMessage({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(8),
    child: AdaptiveSelectableListTile(
      visualDensity: VisualDensity.compact,
      title: Text('...'),
      subtitle: Text('-'),
    ),
  );
}
