import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../account/model.dart';
import '../account/provider.dart';
import '../adaptive_widgets.dart';

class AccountSelector extends ConsumerWidget {
  const AccountSelector({
    super.key,
    required this.onChanged,
    required this.account,
    this.excludeAccountsWithErrors = true,
  });
  final RealAccount? account;
  final bool excludeAccountsWithErrors;
  final void Function(RealAccount account) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAccounts = ref.watch(realAccountsProvider);
    final accounts = excludeAccountsWithErrors
        ? allAccounts.where((account) => !account.hasError).toList()
        : allAccounts;

    return AdaptiveDropdownButton<RealAccount>(
      value: account,
      items: accounts
          .map(
            (account) => DropdownMenuItem<RealAccount>(
              value: account,
              child: Text(account.name),
            ),
          )
          .toList(),
      onChanged: (account) {
        if (account != null) {
          onChanged(account);
        }
      },
    );
  }
}
