import 'dart:async';
import 'dart:convert';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';
import '../hooks/tab_controller.dart' as migrate;
import '../localization/extension.dart';
import '../routes/routes.dart';
import '../screens/base.dart';
import 'edit_screen.dart';
import 'group_edit_screen.dart';
import 'import_screen.dart';
import 'model.dart';
import 'provider.dart';

/// Shows all address book entries and groups with search and CRUD actions
class AddressBookScreen extends HookConsumerWidget {
  /// Creates an [AddressBookScreen]
  const AddressBookScreen({super.key}) : excludedEmails = null;

  /// Opens the address book to select recipients while allowing management.
  const AddressBookScreen.pickRecipients({
    super.key,
    this.excludedEmails = const <String>{},
  });

  /// Lowercase email addresses already selected, or null in management mode.
  final Set<String>? excludedEmails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final menuLabelStyle = TextStyle(color: colors.onSurface);
    final tabController = migrate.useTabController(initialLength: 2);
    useListenable(tabController);
    final searchController = useTextEditingController();
    final hasSearchText = useListenable(searchController).text.isNotEmpty;
    final query = useState('');
    final pendingSearch = useRef<Timer?>(null);

    useEffect(
      () =>
          () => pendingSearch.value?.cancel(),
      [pendingSearch],
    );

    void applySearch(String value) {
      pendingSearch.value?.cancel();
      query.value = value;
    }

    final isPicking = excludedEmails != null;
    final page = BasePage(
      title: text.addressBookTitle,
      includeDrawer: !isPicking,
      appBarActions: [
        PopupMenuButton<AddressBookImportSource>(
          icon: const Icon(Icons.more_vert),
          iconColor: colors.onSurface,
          color: colors.surfaceContainer,
          onSelected: (source) => _openManagementPage(
            context,
            isPicking: isPicking,
            route: Routes.addressBookImport,
            extra: source,
            page: AddressBookImportScreen(source: source),
          ),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: AddressBookImportSource.nativeContacts,
              child: Text(
                text.addressBookImportFromNative,
                style: menuLabelStyle,
              ),
            ),
            PopupMenuItem(
              value: AddressBookImportSource.sentMail,
              child: Text(
                text.addressBookImportFromSentMail,
                style: menuLabelStyle,
              ),
            ),
          ],
        ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: tabController.index == 0
            ? () => _editContact(context, isPicking: isPicking)
            : () => _editGroup(context, isPicking: isPicking),
        tooltip: tabController.index == 0
            ? text.addressBookAddEntry
            : text.addressBookAddGroup,
        child: const Icon(Icons.add),
      ),
      content: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                pendingSearch.value?.cancel();
                pendingSearch.value = Timer(
                  const Duration(milliseconds: 300),
                  () => applySearch(value),
                );
              },
              onSubmitted: applySearch,
              decoration: InputDecoration(
                hintText: text.addressBookSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: hasSearchText
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: MaterialLocalizations.of(context)
                            .clearButtonTooltip,
                        onPressed: () {
                          searchController.clear();
                          applySearch('');
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          TabBar(
            controller: tabController,
            labelColor: colors.onSurface,
            unselectedLabelColor: colors.onSurfaceVariant,
            indicatorColor: colors.primary,
            tabs: [
              Tab(text: text.addressBookContactsTab),
              Tab(text: text.addressBookGroupTitle),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                _ContactsTab(
                  query: query.value,
                  excludedEmails: excludedEmails,
                ),
                _GroupsTab(query: query.value, excludedEmails: excludedEmails),
              ],
            ),
          ),
        ],
      ),
    );

    return Theme(
      data: theme.copyWith(
        appBarTheme: theme.appBarTheme.copyWith(
          backgroundColor: colors.surface,
          foregroundColor: colors.onSurface,
        ),
      ),
      child: page,
    );
  }
}

// ---------------------------------------------------------------------------
// Contacts tab
// ---------------------------------------------------------------------------

class _ContactsTab extends ConsumerWidget {
  const _ContactsTab({required this.query, required this.excludedEmails});

  final String query;
  final Set<String>? excludedEmails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final entries = ref.watch(addressBookProvider).search(query);
    final excludedEmails = this.excludedEmails;
    return entries.isEmpty
        ? Center(
            child: Text(
              excludedEmails != null && query.isNotEmpty
                  ? text.addressBookNoMatchingRecipients
                  : text.addressBookEmptyMessage,
            ),
          )
        : ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _EntryTile(
                entry: entry,
                recipientEmails: excludedEmails == null
                    ? null
                    : entry.emails
                          .where(
                            (email) => _canSelectEmail(email, excludedEmails),
                          )
                          .toList(),
              );
            },
          );
  }
}

// ---------------------------------------------------------------------------
// Groups tab
// ---------------------------------------------------------------------------

class _GroupsTab extends ConsumerWidget {
  const _GroupsTab({required this.query, required this.excludedEmails});

  final String query;
  final Set<String>? excludedEmails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final book = ref.watch(addressBookProvider);
    final groups = book.searchGroups(query);
    final excludedEmails = this.excludedEmails;
    final entriesById = {
      if (excludedEmails != null)
        for (final entry in book.entries) entry.id: entry,
    };
    return groups.isEmpty
        ? Center(
            child: Text(
              excludedEmails != null && query.isNotEmpty
                  ? text.addressBookNoMatchingRecipients
                  : text.addressBookGroupEmptyMessage,
            ),
          )
        : ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              return _GroupTile(
                group: group,
                recipients: excludedEmails == null
                    ? null
                    : [
                        for (final id in group.entryIds)
                          if (entriesById[id] case final entry?)
                            if (_canSelectEmail(
                              entry.primaryEmail,
                              excludedEmails,
                            ))
                              MailAddress(entry.name, entry.primaryEmail),
                      ],
              );
            },
          );
  }
}

// ---------------------------------------------------------------------------
// Tiles
// ---------------------------------------------------------------------------

bool _canSelectEmail(String email, Set<String> excludedEmails) =>
    email.isNotEmpty && !excludedEmails.contains(email.toLowerCase());

void _openManagementPage(
  BuildContext context, {
  required bool isPicking,
  required String route,
  required Widget page,
  Object? extra,
}) {
  if (isPicking) {
    // Keep management pages above the picker on the same Navigator stack.
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  } else {
    context.pushNamed(route, extra: extra);
  }
}

void _editContact(
  BuildContext context, {
  required bool isPicking,
  Contact? entry,
}) => _openManagementPage(
  context,
  isPicking: isPicking,
  route: Routes.addressBookEdit,
  extra: entry,
  page: AddressBookEditScreen(entry: entry, includeDrawer: !isPicking),
);

void _editGroup(
  BuildContext context, {
  required bool isPicking,
  ContactGroup? group,
}) => _openManagementPage(
  context,
  isPicking: isPicking,
  route: Routes.addressBookGroupEdit,
  extra: group,
  page: ContactGroupEditScreen(group: group, includeDrawer: !isPicking),
);

class _EntryTile extends HookConsumerWidget {
  const _EntryTile({required this.entry, this.recipientEmails});

  final Contact entry;
  final List<String>? recipientEmails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final emails = recipientEmails;
    void edit() =>
        _editContact(context, isPicking: emails != null, entry: entry);
    final subtitle = emails != null && emails.isNotEmpty
        ? emails.join('\n')
        : entry.name != null
        ? entry.primaryEmail
        : '';

    return AdaptiveListTile(
      leading: _buildAvatar(entry),
      title: Text(entry.displayName),
      subtitle: subtitle.isEmpty || subtitle == entry.displayName
          ? null
          : Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: text.actionEdit,
            onPressed: edit,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: text.actionDelete,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      onTap: emails == null
          ? edit
          : emails.isEmpty
          ? null
          : () => _pickEmail(context, emails),
    );
  }

  Future<void> _pickEmail(BuildContext context, List<String> emails) async {
    final email = emails.length == 1
        ? emails.single
        : await showDialog<String>(
            context: context,
            builder: (context) => SimpleDialog(
              title: Text(entry.displayName),
              children: [
                for (final email in emails)
                  SimpleDialogOption(
                    onPressed: () => Navigator.of(context).pop(email),
                    child: Text(email),
                  ),
              ],
            ),
          );
    if (context.mounted && email != null) {
      Navigator.of(context).pop([MailAddress(entry.name, email)]);
    }
  }

  Widget _buildAvatar(Contact entry) {
    if (entry.photoBase64 != null) {
      try {
        final bytes = base64Decode(entry.photoBase64!);

        return CircleAvatar(backgroundImage: MemoryImage(bytes));
      } catch (_) {
        // fall through to letter avatar
      }
    }
    final label = entry.displayName.isNotEmpty
        ? entry.displayName[0].toUpperCase()
        : '?';

    return CircleAvatar(child: Text(label));
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final text = ref.text;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(text.addressBookDeleteConfirmTitle),
        content: Text(text.addressBookDeleteConfirmText(entry.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(text.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(text.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(addressBookProvider.notifier).deleteEntry(entry.id);
    }
  }
}

class _GroupTile extends HookConsumerWidget {
  const _GroupTile({required this.group, this.recipients});

  final ContactGroup group;
  final List<MailAddress>? recipients;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final recipients = this.recipients;
    void edit() =>
        _editGroup(context, isPicking: recipients != null, group: group);

    return AdaptiveListTile(
      leading: const CircleAvatar(child: Icon(Icons.group)),
      title: Text(group.name),
      subtitle: group.description != null
          ? Text(group.description!)
          : Text(text.addressBookGroupMemberCount(group.entryIds.length)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: text.actionEdit,
            onPressed: edit,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: text.actionDelete,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      onTap: recipients == null
          ? edit
          : recipients.isEmpty
          ? null
          : () => Navigator.of(context).pop(recipients),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final text = ref.text;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(text.addressBookDeleteGroupTitle),
        content: Text(text.addressBookDeleteGroupText(group.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(text.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(text.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(addressBookProvider.notifier).deleteGroup(group.id);
    }
  }
}
