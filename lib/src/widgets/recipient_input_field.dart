import 'package:enough_mail/enough_mail.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';
import '../address_book/model.dart';
import '../address_book/provider.dart';
import '../app_lifecycle/provider.dart';
import '../contact/model.dart';
import '../localization/extension.dart';
import '../logger.dart';
import '../scaffold_messenger/service.dart';
import '../util/modal_bottom_sheet_helper.dart';
import '../util/validator.dart';
import 'icon_text.dart';

// ---------------------------------------------------------------------------
// Autocomplete suggestion types
// ---------------------------------------------------------------------------

sealed class _Suggestion {
  const _Suggestion();
}

final class _ContactSuggestion extends _Suggestion {
  const _ContactSuggestion(this.address);

  final MailAddress address;
}

final class _GroupSuggestion extends _Suggestion {
  const _GroupSuggestion(this.group, this.addresses);

  final ContactGroup group;

  /// Primary email addresses of all group members (pre-computed)
  final List<MailAddress> addresses;
}

// ---------------------------------------------------------------------------

/// Allows to enter recipients for a message
class RecipientInputField extends StatefulHookConsumerWidget {
  /// Creates a new [RecipientInputField]
  const RecipientInputField({
    super.key,
    this.labelText,
    this.hintText,
    this.controller,
    this.additionalSuffixIcon,
    this.autofocus = false,
    required this.addresses,
    required this.contactManager,
  });

  /// Optional label text
  final String? labelText;

  /// Optional hint text
  final String? hintText;

  /// Optional controller
  final TextEditingController? controller;

  /// Optional additional suffix icon
  final Widget? additionalSuffixIcon;

  /// Should the field be focused on first build?
  ///
  /// Defaults to `false`
  final bool autofocus;

  /// The list of addresses
  final List<MailAddress> addresses;

  /// The optional contact manager
  final ContactManager? contactManager;

  @override
  ConsumerState<RecipientInputField> createState() =>
      _RecipientInputFieldState();
}

enum _AddressAction { copy }

class _RecipientInputFieldState extends ConsumerState<RecipientInputField> {
  final _focusNode = FocusNode();
  late TextEditingController _controller;

  @override
  void initState() {
    _controller = widget.controller ?? TextEditingController();
    super.initState();
    _focusNode.addListener(_update);
  }

  void _update() {
    if (!_focusNode.hasFocus) {
      checkEmail(_controller.text);
    }
    setState(() {});
  }

  @override
  void dispose() {
    super.dispose();
    _focusNode.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = ref.text;

    return DragTarget<MailAddress>(
      builder: (context, candidateData, rejectedData) {
        final labelText = widget.labelText;

        return Container(
          color: candidateData.isEmpty ? null : theme.hoverColor,
          child: Wrap(
            children: [
              if (widget.addresses.isNotEmpty && labelText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: Text(
                    labelText,
                    style: TextStyle(
                      color: _focusNode.hasFocus
                          ? theme.colorScheme.secondary
                          : theme.hintColor,
                    ),
                  ),
                ),
              for (final address in widget.addresses)
                Draggable(
                  data: address,
                  feedback: Opacity(
                    opacity: 0.8,
                    child: Material(child: _AddressChip(address: address)),
                  ),
                  feedbackOffset: const Offset(10, 10),
                  childWhenDragging: Opacity(
                    opacity: 0.6,
                    child: _AddressChip(address: address),
                  ),
                  child: _AddressChip<_AddressAction>(
                    address: address,
                    onDeleted: () {
                      widget.addresses.remove(address);
                      setState(() {});
                    },
                    menuItems: [
                      AdaptivePopupItem(
                        value: _AddressAction.copy,
                        child: IconText(
                          icon: Icon(AdaptiveIcons.copy),
                          label: Text(localizations.actionAddressCopy),
                        ),
                      ),
                    ],
                    onMenuItemSelected: (action) {
                      switch (action) {
                        case _AddressAction.copy:
                          Clipboard.setData(ClipboardData(text: address.email));
                          break;
                      }
                    },
                  ),
                ),
              buildInput(theme, context),
            ],
          ),
        );
      },
      onAcceptWithDetails: (details) {
        final mailAddress = details.data;
        if (!widget.addresses.contains(mailAddress)) {
          widget.addresses.add(mailAddress);
        }
      },
      onLeave: (mailAddress) {
        widget.addresses.remove(mailAddress);
      },
    );
  }

  Widget buildInput(ThemeData theme, BuildContext context) =>
      RawAutocomplete<_Suggestion>(
        focusNode: _focusNode,
        textEditingController: _controller,
        optionsBuilder: (textEditingValue) {
          final search = textEditingValue.text.toLowerCase();
          if (search.length < 2) {
            return [];
          }
          if (search.endsWith(' ') ||
              search.endsWith(';') ||
              search.endsWith(';')) {
            // check if this is a complete email address
            final email = textEditingValue.text.substring(0, search.length - 1);
            checkEmail(email);
          }
          final contactManager = widget.contactManager;
          final result = <_Suggestion>[];

          // contact manager suggestions
          if (contactManager != null) {
            for (final address in contactManager.find(search)) {
              result.add(_ContactSuggestion(address));
            }
          }

          // address book contact suggestions
          final addressBook = ref.read(addressBookProvider);
          for (final entry in addressBook.search(search)) {
            for (final email in entry.emails) {
              if (!result.any(
                (s) => s is _ContactSuggestion && s.address.email == email,
              )) {
                result.add(_ContactSuggestion(MailAddress(entry.name, email)));
              }
            }
          }

          // group suggestions (matched by group name / description)
          for (final group in addressBook.searchGroups(search)) {
            final addresses = addressBook.groupMemberEmails(group).map((email) {
              final entry = addressBook.entries
                  .where((e) => e.primaryEmail == email)
                  .firstOrNull;
              return MailAddress(entry?.name, email);
            }).toList();
            if (addresses.isNotEmpty) {
              result.add(_GroupSuggestion(group, addresses));
            }
          }

          // remove contact suggestions for addresses already added
          return result
              .where(
                (s) => switch (s) {
                  _ContactSuggestion(:final address) =>
                    !widget.addresses.contains(address),
                  _GroupSuggestion() => true,
                },
              )
              .toList();
        },
        displayStringForOption: (option) => switch (option) {
          _ContactSuggestion(:final address) => address.toString(),
          _GroupSuggestion(:final group) => group.name,
        },
        fieldViewBuilder:
            (context, textEditingController, focusNode, onFieldSubmitted) =>
                AdaptiveDecoratedTextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  autofocus: widget.autofocus,
                  onSubmitted: (text) {
                    onFieldSubmitted();
                  },
                  onEditingComplete: () => checkEmail(_controller.text),
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: widget.addresses.isNotEmpty
                        ? null
                        : widget.labelText,
                    hintText: widget.hintText,
                    suffixIcon: widget.additionalSuffixIcon == null
                        ? AdaptiveIconButton(
                            icon: const Icon(Icons.contacts),
                            onPressed: () => _pickContact(context),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              widget.additionalSuffixIcon ??
                                  const SizedBox.shrink(),
                              AdaptiveIconButton(
                                icon: const Icon(Icons.contacts),
                                onPressed: () => _pickContact(context),
                              ),
                            ],
                          ),
                  ),
                ),
        optionsViewBuilder: (context, onSelected, options) => Material(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.all(8),
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  final suggestion = options.elementAt(index);

                  return switch (suggestion) {
                    _ContactSuggestion(:final address) => AdaptiveActionChip(
                      label: Column(
                        children: [
                          if (address.hasPersonalName)
                            Text(address.personalName ?? ''),
                          Text(address.email, style: theme.textTheme.bodySmall),
                        ],
                      ),
                      onPressed: () {
                        final currentTextInput = _controller.text;
                        onSelected(suggestion);
                        if (!widget.addresses.contains(address)) {
                          widget.addresses.add(address);
                          setState(() {});
                          _controller.text = '';
                        } else {
                          _controller.value = TextEditingValue(
                            selection: TextSelection.collapsed(
                              offset: currentTextInput.length,
                            ),
                            text: currentTextInput,
                          );
                        }
                      },
                    ),
                    _GroupSuggestion(:final group, :final addresses) =>
                      AdaptiveActionChip(
                        // avatar: const Icon(Icons.group, size: 16),
                        label: Column(
                          children: [
                            Text(group.name),
                            Text(
                              ref.text.addressBookGroupMemberCount(
                                addresses.length,
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        onPressed: () {
                          onSelected(suggestion);
                          for (final address in addresses) {
                            if (!widget.addresses.contains(address)) {
                              widget.addresses.add(address);
                            }
                          }
                          setState(() {});
                          _controller.text = '';
                        },
                      ),
                  };
                },
              ),
            ),
          ),
        ),
      );

  void checkEmail(String input) {
    if (Validator.validateEmail(input)) {
      final address = MailAddress(null, input);
      widget.addresses.add(address);
      _controller.text = '';
      setState(() {});
    }
  }

  /// Loads the device contacts that have at least one email address.
  ///
  /// The native contact picker of Android only offers contacts that have a
  /// phone number, which is useless for a mail client - therefore, the
  /// contacts are loaded here and presented in a bottom sheet instead.
  Future<List<MailAddress>> _loadDeviceContacts() async {
    final status = await FlutterContacts.permissions.check(.read);
    if (status != .granted &&
        await FlutterContacts.permissions.request(.read) != .granted) {
      return [];
    }

    final contacts = await FlutterContacts.getAll(properties: {.name, .email});
    final result = <MailAddress>[];
    for (final contact in contacts) {
      for (final email in contact.emails) {
        final address = email.address.trim();
        if (address.isEmpty ||
            widget.addresses.any(
              (a) => a.email.toLowerCase() == address.toLowerCase(),
            )) {
          continue;
        }
        result.add(MailAddress(contact.displayName, address));
      }
    }
    result.sort(
      (a, b) =>
          (a.personalName ?? a.email).compareTo(b.personalName ?? b.email),
    );
    return result;
  }

  Future<void> _pickContact(BuildContext context) async {
    final localizations = ref.text;
    try {
      final contacts = await _loadDeviceContacts();
      if (contacts.isEmpty) {
        ScaffoldMessengerService.instance.showTextSnackBar(
          localizations,
          localizations.composePickContactNone,
        );
        return;
      }

      ref
          .read(appLifecycleProvider.notifier)
          .ignoreNextInactivationCycle(timeout: const Duration(seconds: 120));

      if (!context.mounted) {
        return;
      }

      final contact =
          await ModelBottomSheetHelper.showModalBottomSheet<MailAddress>(
            context,
            localizations.composePickContactTitle,
            _ContactPicker(
              contacts: contacts,
              onSelected: (contact) => context.pop(contact),
            ),
            appBarActions: const [],
            useScrollView: false,
          );
      if (contact == null || widget.addresses.contains(contact)) {
        return;
      }
      widget.addresses.add(contact);
      setState(() {});
    } catch (e, s) {
      logger.e('Unable to pick contact $e', error: e, stackTrace: s);
    }
  }
}

/// Presents the device contacts that have email addresses to pick from.
class _ContactPicker extends StatelessWidget {
  const _ContactPicker({required this.contacts, required this.onSelected});

  /// The contacts to present
  final List<MailAddress> contacts;

  /// Called when a contact has been selected
  final void Function(MailAddress contact) onSelected;

  @override
  Widget build(BuildContext context) => ListView.separated(
    itemBuilder: (context, index) {
      final contact = contacts[index];
      return Center(
        child: AdaptiveActionChip(
          label: Column(
            children: [
              Text(contact.personalName ?? contact.email),
              Text(contact.email, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          onPressed: () => onSelected(contact),
        ),
      );
    },
    separatorBuilder: (context, index) => const Divider(),
    itemCount: contacts.length,
  );
}

class _AddressChip<T> extends StatelessWidget {
  const _AddressChip({
    super.key,
    required this.address,
    this.onDeleted,
    this.menuItems,
    this.onMenuItemSelected,
  });
  final MailAddress address;
  final VoidCallback? onDeleted;

  /// Compare [onMenuItemSelected]
  final List<AdaptivePopupItem<T>>? menuItems;

  /// Compare [menuItems]
  final void Function(T value)? onMenuItemSelected;

  @override
  Widget build(BuildContext context) {
    final content = AdaptiveChip(
      label: Column(
        children: [
          Text(address.personalName ?? ''),
          Text(address.email, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      deleteIcon: const Icon(Icons.close),
      onDeleted: onDeleted,
    );
    final menuItems = this.menuItems;
    if (menuItems == null) {
      return content;
    }
    final theme = Theme.of(context);

    return AdaptivePopupButton<T>(
      cupertinoButtonPadding: EdgeInsets.zero,
      title: address.hasPersonalName ? Text(address.personalName ?? '') : null,
      message: Text(address.email, style: theme.textTheme.bodySmall),
      itemBuilder: (context) => menuItems,
      onSelected: onMenuItemSelected,
      child: content,
    );
  }
}
