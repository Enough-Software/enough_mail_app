import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';
import '../localization/extension.dart';
import '../screens/base.dart';
import 'model.dart';
import 'provider.dart';

/// Screen for creating or editing a [ContactGroup].
///
/// Pass an existing [ContactGroup] as `extra` via GoRouter for editing.
class ContactGroupEditScreen extends HookConsumerWidget {
  /// Creates a [ContactGroupEditScreen]
  const ContactGroupEditScreen({
    super.key,
    this.group,
    this.includeDrawer = true,
  });

  /// Whether to show the app drawer instead of a back button.
  final bool includeDrawer;

  /// The group to edit, or `null` to create a new one
  final ContactGroup? group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final isNew = group == null;

    final nameController = useTextEditingController(text: group?.name ?? '');
    final descriptionController = useTextEditingController(
      text: group?.description ?? '',
    );
    final selectedIds = useState<List<String>>(
      group != null ? List<String>.from(group!.entryIds) : [],
    );
    final nameError = useState<String?>(null);
    final membersError = useState<String?>(null);

    final addressBook = ref.watch(addressBookProvider);

    Future<void> save() async {
      final name = nameController.text.trim();
      if (name.isEmpty) {
        nameError.value = text.addressBookGroupFieldNameRequired;
        return;
      }
      if (selectedIds.value.isEmpty) {
        membersError.value = text.addressBookGroupEmptyMembers;
        return;
      }
      final description = descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim();
      final notifier = ref.read(addressBookProvider.notifier);
      if (isNew) {
        await notifier.addGroup(
          name: name,
          description: description,
          entryIds: selectedIds.value,
        );
      } else {
        await notifier.updateGroup(
          group!.copyWith(
            name: name,
            description: description,
            entryIds: selectedIds.value,
          ),
        );
      }
      if (context.mounted) Navigator.of(context).pop();
    }

    Future<void> pickMember() async {
      final available = addressBook.entries
          .where((e) => !selectedIds.value.contains(e.id))
          .toList();
      if (available.isEmpty) return;

      final picked = await showDialog<String>(
        context: context,
        builder: (ctx) => _MemberPickerDialog(
          entries: available,
          title: text.addressBookGroupSelectMemberTitle,
        ),
      );
      if (picked != null) {
        membersError.value = null;
        selectedIds.value = [...selectedIds.value, picked];
      }
    }

    return BasePage(
      title: isNew ? text.addressBookAddGroup : text.addressBookEditGroup,
      includeDrawer: includeDrawer,
      floatingActionButton: FloatingActionButton(
        onPressed: save,
        tooltip: text.actionSave,
        child: const Icon(Icons.save),
      ),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: text.addressBookGroupFieldName,
                errorText: nameError.value,
              ),
              onChanged: (_) => nameError.value = null,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: text.addressBookGroupFieldDescription,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  text.addressBookGroupFieldMembers,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (membersError.value != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    membersError.value!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            ...selectedIds.value.map((id) {
              final entry = addressBook.entries
                  .where((e) => e.id == id)
                  .firstOrNull;
              if (entry == null) return const SizedBox.shrink();
              return ListTile(
                dense: true,
                leading: _avatar(entry),
                title: Text(entry.displayName),
                subtitle: entry.name != null ? Text(entry.primaryEmail) : null,
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: text.actionDelete,
                  onPressed: () {
                    selectedIds.value = List<String>.from(selectedIds.value)
                      ..remove(id);
                  },
                ),
              );
            }),
            const SizedBox(height: 4),
            TextButton.icon(
              icon: const Icon(Icons.person_add),
              label: Text(text.addressBookGroupAddMember),
              onPressed: pickMember,
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(Contact entry) {
    final label = entry.displayName.isNotEmpty
        ? entry.displayName[0].toUpperCase()
        : '?';

    return CircleAvatar(child: Text(label));
  }
}

// ---------------------------------------------------------------------------
// Dialog for picking a member from the address book
// ---------------------------------------------------------------------------

class _MemberPickerDialog extends HookWidget {
  const _MemberPickerDialog({required this.entries, required this.title});

  final List<Contact> entries;
  final String title;

  @override
  Widget build(BuildContext context) {
    final searchController = useTextEditingController();
    final query = useState('');

    useEffect(() {
      void onChanged() => query.value = searchController.text;
      searchController.addListener(onChanged);

      return () => searchController.removeListener(onChanged);
    }, [searchController]);

    final filtered = query.value.isEmpty
        ? entries
        : entries
              .where(
                (e) =>
                    e.displayName.toLowerCase().contains(
                      query.value.toLowerCase(),
                    ) ||
                    e.emails.any(
                      (email) => email.toLowerCase().contains(
                        query.value.toLowerCase(),
                      ),
                    ),
              )
              .toList();

    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextField(
                controller: searchController,
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filtered.length,
                itemBuilder: (ctx, i) {
                  final entry = filtered[i];
                  return AdaptiveListTile(
                    leading: CircleAvatar(
                      child: Text(
                        entry.displayName.isNotEmpty
                            ? entry.displayName[0].toUpperCase()
                            : '?',
                      ),
                    ),
                    title: Text(entry.displayName),
                    subtitle: entry.name != null
                        ? Text(entry.primaryEmail)
                        : null,
                    onTap: () => Navigator.of(ctx).pop(entry.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ],
    );
  }
}
