import 'package:badges/badges.dart' as badges;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../adaptive_widgets.dart';

class MenuWithBadge extends StatelessWidget {
  const MenuWithBadge({super.key, this.badgeContent, this.iOSText});
  final Widget? badgeContent;
  final String? iOSText;

  @override
  Widget build(BuildContext context) => AdaptiveDenseIconButton(
    icon: badges.Badge(
      badgeContent: badgeContent,
      child: _buildIndicator(context),
    ),
    onPressed: () {
      if (PlatformInfo.isIOS) {
        // go back
        context.pop();
      } else {
        Scaffold.of(context).openDrawer();
      }
    },
  );

  Widget _buildIndicator(BuildContext context) {
    if (PlatformInfo.isIOS) {
      final iOSText = this.iOSText;

      return iOSText != null ? Text(iOSText) : const Icon(CupertinoIcons.back);
    } else {
      return const Icon(Icons.menu);
    }
  }
}
