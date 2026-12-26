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
    final tabController = migrate.useTabController(initialLength: 2);
    useListenable(tabController);

    return BasePage(
      title: text.addressBookTitle,
      appBarActions: [
        PopupMenuButton<AddressBookImportSource>(
          icon: const Icon(Icons.more_vert),
          onSelected: (source) =>
              context.pushNamed(Routes.addressBookImport, extra: source),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: AddressBookImportSource.nativeContacts,
              child: Text(text.addressBookImportFromNative),
            ),
            PopupMenuItem(
              value: AddressBookImportSource.sentMail,
              child: Text(text.addressBookImportFromSentMail),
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
          TabBar(
            controller: tabController,
            tabs: [
              Tab(text: text.addressBookContactsTab),
              Tab(text: text.addressBookGroupTitle),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [_ContactsTab(), _GroupsTab()],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Contacts tab
// ---------------------------------------------------------------------------

class _ContactsTab extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final addressBook = ref.watch(addressBookProvider);
    final searchController = useTextEditingController();
    final query = useState('');

    useEffect(() {
      void onChanged() => query.value = searchController.text;
      searchController.addListener(onChanged);

      return () => searchController.removeListener(onChanged);
    }, [searchController]);

    final entries = addressBook.search(query.value);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: text.addressBookSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.value.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        query.value = '';
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(child: Text(text.addressBookEmptyMessage))
              : ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) =>
                      _EntryTile(entry: entries[index]),
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Groups tab
// ---------------------------------------------------------------------------

class _GroupsTab extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final addressBook = ref.watch(addressBookProvider);
    final searchController = useTextEditingController();
    final query = useState('');

    useEffect(() {
      void onChanged() => query.value = searchController.text;
      searchController.addListener(onChanged);

      return () => searchController.removeListener(onChanged);
    }, [searchController]);

    final groups = addressBook.searchGroups(query.value);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: text.addressBookSearchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.value.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        query.value = '';
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? Center(child: Text(text.addressBookGroupEmptyMessage))
              : ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, index) => _GroupTile(
                    group: groups[index],
                    memberCount: groups[index].entryIds.length,
                  ),
                ),
        ),
      ],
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
