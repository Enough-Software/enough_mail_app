import 'dart:async';
import 'dart:convert';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';
import '../hooks/tab_controller.dart' as migrate;
import '../localization/extension.dart';
import '../routes/routes.dart';
import '../screens/base.dart';
import 'import_screen.dart';
import 'model.dart';
import 'provider.dart';

/// Shows all address book entries and groups with search and CRUD actions
class AddressBookScreen extends HookConsumerWidget {
  /// Creates an [AddressBookScreen]
  const AddressBookScreen({super.key});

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

    final page = BasePage(
      title: text.addressBookTitle,
      appBarActions: [
        PopupMenuButton<AddressBookImportSource>(
          icon: const Icon(Icons.more_vert),
          iconColor: colors.onSurface,
          color: colors.surfaceContainer,
          onSelected: (source) =>
              context.pushNamed(Routes.addressBookImport, extra: source),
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
            ? () => context.pushNamed(Routes.addressBookEdit)
            : () => context.pushNamed(Routes.addressBookGroupEdit),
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
                _ContactsTab(query: query.value),
                _GroupsTab(query: query.value),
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
  const _ContactsTab({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final entries = ref.watch(addressBookProvider).search(query);

    return entries.isEmpty
        ? Center(child: Text(text.addressBookEmptyMessage))
        : ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) => _EntryTile(entry: entries[index]),
          );
  }
}

// ---------------------------------------------------------------------------
// Groups tab
// ---------------------------------------------------------------------------

class _GroupsTab extends ConsumerWidget {
  const _GroupsTab({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final groups = ref.watch(addressBookProvider).searchGroups(query);

    return groups.isEmpty
        ? Center(child: Text(text.addressBookGroupEmptyMessage))
        : ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) => _GroupTile(
              group: groups[index],
              memberCount: groups[index].entryIds.length,
            ),
          );
  }
}

// ---------------------------------------------------------------------------
// Tiles
// ---------------------------------------------------------------------------

class _EntryTile extends HookConsumerWidget {
  const _EntryTile({required this.entry});

  final Contact entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;

    return AdaptiveListTile(
      leading: _buildAvatar(entry),
      title: Text(entry.displayName),
      subtitle: entry.name != null ? Text(entry.primaryEmail) : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: text.actionEdit,
            onPressed: () =>
                context.pushNamed(Routes.addressBookEdit, extra: entry),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: text.actionDelete,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      onTap: () => context.pushNamed(Routes.addressBookEdit, extra: entry),
    );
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
  const _GroupTile({required this.group, required this.memberCount});

  final ContactGroup group;
  final int memberCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;

    return AdaptiveListTile(
      leading: const CircleAvatar(child: Icon(Icons.group)),
      title: Text(group.name),
      subtitle: group.description != null
          ? Text(group.description!)
          : Text(text.addressBookGroupMemberCount(memberCount)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: text.actionEdit,
            onPressed: () =>
                context.pushNamed(Routes.addressBookGroupEdit, extra: group),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: text.actionDelete,
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      onTap: () => context.pushNamed(Routes.addressBookGroupEdit, extra: group),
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
