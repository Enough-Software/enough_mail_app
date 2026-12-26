import 'dart:async';

import 'package:enough_mail/enough_mail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../adaptive_widgets.dart';
import '../localization/extension.dart';
import '../models/compose_data.dart';
import '../routes/routes.dart';
import '../scaffold_messenger/service.dart';
import 'icon_text.dart';

class MailAddressChip extends ConsumerWidget {
  const MailAddressChip({super.key, required this.mailAddress, this.icon});
  final MailAddress mailAddress;
  final Widget? icon;

  String get nameOrEmail => (mailAddress.hasPersonalName)
      ? mailAddress.personalName ?? mailAddress.email
      : mailAddress.email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ref.text;
    final theme = Theme.of(context);

    return AdaptivePopupButton<_AddressAction>(
      cupertinoButtonPadding: EdgeInsets.zero,
      icon: icon,
      title: mailAddress.hasPersonalName ? Text(nameOrEmail) : null,
      message: Text(mailAddress.email, style: theme.textTheme.bodySmall),
      itemBuilder: (context) => [
        AdaptivePopupItem(
          value: _AddressAction.copy,
          child: IconText(
            icon: Icon(AdaptiveIcons.copy),
            label: Text(localizations.actionAddressCopy),
          ),
        ),
        AdaptivePopupItem(
          value: _AddressAction.compose,
          child: IconText(
            icon: Icon(AdaptiveIcons.add),
            label: Text(localizations.actionAddressCompose),
          ),
        ),
        AdaptivePopupItem(
          value: _AddressAction.search,
          child: IconText(
            icon: const Icon(Icons.search),
            label: Text(localizations.actionAddressSearch),
          ),
        ),
      ],
      onSelected: (value) async {
        switch (value) {
          case _AddressAction.none:
            break;
          case _AddressAction.copy:
            await Clipboard.setData(ClipboardData(text: mailAddress.email));
            ScaffoldMessengerService.instance.showTextSnackBar(
              localizations,
              localizations.feedbackResultInfoCopied,
            );
            break;
          case _AddressAction.compose:
            final messageBuilder = MessageBuilder()..to = [mailAddress];
            final composeData = ComposeData(
              null,
              messageBuilder,
              ComposeAction.newMessage,
            );
            if (context.mounted) {
              unawaited(
                context.pushNamed(Routes.mailCompose, extra: composeData),
              );
            }
            break;
          case _AddressAction.search:
            final search = MailSearch(
              mailAddress.email,
              SearchQueryType.fromOrTo,
            );
            if (context.mounted) {
              unawaited(context.pushNamed(Routes.mailSearch, extra: search));
            }
            break;
        }
      },
      child: AdaptiveChip(label: Text(nameOrEmail)),
    );
  }
}

enum _AddressAction { none, copy, compose, search }
