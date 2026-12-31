import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../adaptive_widgets.dart';
import '../localization/extension.dart';
import '../screens/base.dart';
import 'model.dart';
import 'provider.dart';

/// Screen for adding or editing an address book entry.
///
/// Pass an existing [Contact] as `extra` via GoRouter for editing.
class AddressBookEditScreen extends HookConsumerWidget {
  /// Creates an [AddressBookEditScreen]
  const AddressBookEditScreen({
    super.key,
    this.entry,
    this.includeDrawer = true,
  });

  /// The entry to edit, or `null` to create a new one
  final Contact? entry;

  /// Whether to show the app drawer instead of a back button.
  final bool includeDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;
    final isNew = entry == null;

    final emails = useState<List<String>>(
      entry != null && entry!.emails.isNotEmpty
          ? List<String>.from(entry!.emails)
          : [''],
    );
    final nameController = useTextEditingController(text: entry?.name ?? '');
    final nicknameController = useTextEditingController(
      text: entry?.nickname ?? '',
    );
    final phoneController = useTextEditingController(text: entry?.phone ?? '');
    final addressController = useTextEditingController(
      text: entry?.address ?? '',
    );
    final genderController = useTextEditingController(
      text: entry?.gender ?? '',
    );

    final birthday = useState<DateTime?>(entry?.birthday);
    final birthdayHasYear = useState(entry?.birthdayHasYear ?? true);
    final anniversary = useState<DateTime?>(entry?.anniversary);
    final anniversaryHasYear = useState(entry?.anniversaryHasYear ?? true);
    final photoBase64 = useState<String?>(entry?.photoBase64);

    final formKey = useMemoized(GlobalKey<FormState>.new);

    Future<void> save() async {
      if (!formKey.currentState!.validate()) return;
      final notifier = ref.read(addressBookProvider.notifier);
      final validEmails = emails.value
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final name = nameController.text.trim().isEmpty
          ? null
          : nameController.text.trim();
      final nickname = nicknameController.text.trim().isEmpty
          ? null
          : nicknameController.text.trim();
      final phone = phoneController.text.trim().isEmpty
          ? null
          : phoneController.text.trim();
      final address = addressController.text.trim().isEmpty
          ? null
          : addressController.text.trim();
      final gender = genderController.text.trim().isEmpty
          ? null
          : genderController.text.trim();

      if (isNew) {
        await notifier.addEntry(
          emails: validEmails,
          name: name,
          nickname: nickname,
          phone: phone,
          address: address,
          gender: gender,
          birthday: birthday.value,
          birthdayHasYear: birthdayHasYear.value,
          anniversary: anniversary.value,
          anniversaryHasYear: anniversaryHasYear.value,
          photoBase64: photoBase64.value,
        );
      } else {
        await notifier.updateEntry(
          entry!.copyWith(
            emails: validEmails,
            name: name,
            nickname: nickname,
            phone: phone,
            address: address,
            gender: gender,
            birthday: birthday.value,
            birthdayHasYear: birthdayHasYear.value,
            anniversary: anniversary.value,
            anniversaryHasYear: anniversaryHasYear.value,
            photoBase64: photoBase64.value,
          ),
        );
      }
      if (context.mounted) Navigator.of(context).pop();
    }

    return BasePage(
      title: isNew ? text.addressBookAddEntry : text.addressBookEditEntry,
      includeDrawer: includeDrawer,
      appBarActions: [
        IconButton(
          icon: const Icon(Icons.check),
          tooltip: text.actionDone,
          onPressed: save,
        ),
      ],
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PhotoPicker(
                photoBase64: photoBase64.value,
                onChanged: (v) => photoBase64.value = v,
                label: text.addressBookFieldPhoto,
              ),
              const SizedBox(height: 16),
              // Dynamic list of email address fields
              for (int i = 0; i < emails.value.length; i++) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: ValueKey('email_$i'),
                        initialValue: emails.value[i],
                        decoration: InputDecoration(
                          labelText: text.addressBookFieldEmail,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (v) {
                          final next = List<String>.from(emails.value);
                          next[i] = v;
                          emails.value = next;
                        },
                        validator: (v) {
                          if (i == 0 && (v == null || v.trim().isEmpty)) {
                            return text.addressBookFieldEmailRequired;
                          }
                          return null;
                        },
                      ),
                    ),
                    if (emails.value.length > 1)
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        tooltip: text.addressBookRemoveEmail,
                        onPressed: () {
                          final next = List<String>.from(emails.value)
                            ..removeAt(i);
                          emails.value = next;
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              TextButton.icon(
                icon: const Icon(Icons.add),
                label: Text(text.addressBookAddEmail),
                onPressed: () => emails.value = [...emails.value, ''],
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: text.addressBookFieldName,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: nicknameController,
                decoration: InputDecoration(
                  labelText: text.addressBookFieldNickname,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: text.addressBookFieldPhone,
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: text.addressBookFieldAddress,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: genderController,
                decoration: InputDecoration(
                  labelText: text.addressBookFieldGender,
                ),
              ),
              const SizedBox(height: 16),
              _DateField(
                label: text.addressBookFieldBirthday,
                date: birthday.value,
                hasYear: birthdayHasYear.value,
                onDateChanged: (d) => birthday.value = d,
                onHasYearChanged: (v) => birthdayHasYear.value = v,
              ),
              const SizedBox(height: 16),
              _DateField(
                label: text.addressBookFieldAnniversary,
                date: anniversary.value,
                hasYear: anniversaryHasYear.value,
                onDateChanged: (d) => anniversary.value = d,
                onHasYearChanged: (v) => anniversaryHasYear.value = v,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: AdaptiveFilledButton(
                  onPressed: save,
                  child: Text(text.actionDone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoPicker extends HookWidget {
  const _PhotoPicker({
    required this.photoBase64,
    required this.onChanged,
    required this.label,
  });

  final String? photoBase64;
  final ValueChanged<String?> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    Uint8List? bytes;
    if (photoBase64 != null) {
      try {
        bytes = base64Decode(photoBase64!);
      } catch (_) {
        // invalid data – ignore
      }
    }

    return Row(
      children: [
        GestureDetector(
          onTap: () async {
            final result = await FilePicker.pickFiles(type: FileType.image);
            if (result.isNotEmpty) {
              final fileBytes = await result.first.readAsBytes();
              onChanged(base64Encode(fileBytes));
            }
          },
          child: CircleAvatar(
            radius: 36,
            backgroundImage: bytes != null ? MemoryImage(bytes) : null,
            child: bytes == null
                ? const Icon(Icons.camera_alt, size: 28)
                : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        if (photoBase64 != null)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => onChanged(null),
          ),
      ],
    );
  }
}

class _DateField extends HookWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.hasYear,
    required this.onDateChanged,
    required this.onHasYearChanged,
  });

  final String label;
  final DateTime? date;
  final bool hasYear;
  final ValueChanged<DateTime?> onDateChanged;
  final ValueChanged<bool> onHasYearChanged;

  @override
  Widget build(BuildContext context) {
    final displayText = date == null
        ? '—'
        : hasYear
        ? '${date!.year}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}'
        : '${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: Text(displayText),
                onPressed: () async {
                  final now = date ?? DateTime(1990);
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    onDateChanged(picked);
                  }
                },
              ),
            ),
            if (date != null) ...[
              const SizedBox(width: 8),
              Checkbox(
                value: hasYear,
                onChanged: (v) => onHasYearChanged(v ?? true),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.calendar_month, size: 16),
              if (date != null)
                IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () => onDateChanged(null),
                ),
            ],
          ],
        ),
      ],
    );
  }
}
