import 'package:enough_mail/enough_mail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../account/provider.dart';
import '../localization/extension.dart';
import '../logger.dart';
import '../mail/service.dart';
import '../screens/base.dart';
import 'provider.dart';

/// The source from which to import contacts into the address book
enum AddressBookImportSource {
  /// Import from the device's native address book
  nativeContacts,

  /// Import from the Sent mailbox of each configured account
  sentMail,
}

/// Screen that presents a selectable list of contacts to import
class AddressBookImportScreen extends HookConsumerWidget {
  /// Creates an [AddressBookImportScreen]
  const AddressBookImportScreen({super.key, required this.source});

  /// Where contacts are fetched from
  final AddressBookImportSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.text;

    // Snapshot of already-existing emails, captured once on entry
    final existingEmails = useMemoized(
      () => {
        for (final e in ref.read(addressBookProvider).entries)
          for (final email in e.emails) email.toLowerCase(),
      },
    );

    final candidatesFuture = useMemoized(
      () => _loadCandidates(source, ref, existingEmails),
    );
    final snapshot = useFuture(candidatesFuture);

    final selected = useState<Set<String>>({});

    // Pre-select all when candidates finish loading
    useEffect(() {
      final data = snapshot.data;
      if (data != null && selected.value.isEmpty && data.isNotEmpty) {
        selected.value = {for (final m in data) m.email};
      }
      return null;
    }, [snapshot.connectionState]);

    final title = source == AddressBookImportSource.nativeContacts
        ? text.addressBookImportFromNative
        : text.addressBookImportFromSentMail;

    final candidates = snapshot.data ?? [];
    final allSelected =
        candidates.isNotEmpty &&
        candidates.every((m) => selected.value.contains(m.email));

    return BasePage(
      title: title,
      includeDrawer: false,
      appBarActions: [
        if (snapshot.hasData && candidates.isNotEmpty) ...[
          IconButton(
            icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
            tooltip: allSelected
                ? text.addressBookImportDeselectAll
                : text.addressBookImportSelectAll,
            onPressed: () {
              selected.value = allSelected
                  ? {}
                  : {for (final m in candidates) m.email};
            },
          ),
          TextButton(
            onPressed: selected.value.isEmpty
                ? null
                : () => _import(context, ref, candidates, selected.value),
            child: Text(text.addressBookImportConfirm(selected.value.length)),
          ),
        ],
      ],
      content: !snapshot.hasData
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator.adaptive(),
                  const SizedBox(height: 16),
                  Text(text.addressBookImportLoading),
                ],
              ),
            )
          : candidates.isEmpty
          ? Center(child: Text(text.addressBookImportNoneFound))
          : ListView.builder(
              itemCount: candidates.length,
              itemBuilder: (context, index) {
                final address = candidates[index];
                final isSelected = selected.value.contains(address.email);

                return CheckboxListTile(
                  value: isSelected,
                  title: Text(
                    address.hasPersonalName
                        ? address.personalName!
                        : address.email,
                  ),
                  subtitle: address.hasPersonalName
                      ? Text(address.email)
                      : null,
                  onChanged: (value) {
                    final next = {...selected.value};
                    if (value ?? false) {
                      next.add(address.email);
                    } else {
                      next.remove(address.email);
                    }
                    selected.value = next;
                  },
                );
              },
            ),
    );
  }

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    List<MailAddress> candidates,
    Set<String> selectedEmails,
  ) async {
    final text = ref.text;
    final notifier = ref.read(addressBookProvider.notifier);
    final toImport = candidates
        .where((m) => selectedEmails.contains(m.email))
        .toList();
    for (final m in toImport) {
      await notifier.addEntry(
        emails: [m.email],
        name: m.hasPersonalName ? m.personalName : null,
      );
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text.addressBookImportSuccess(toImport.length))),
      );
      Navigator.of(context).pop();
    }
  }

  static Future<List<MailAddress>> _loadCandidates(
    AddressBookImportSource source,
    WidgetRef ref,
    Set<String> existingEmails,
  ) {
    switch (source) {
      case AddressBookImportSource.nativeContacts:
        return _loadNativeContacts(existingEmails);
      case AddressBookImportSource.sentMail:
        return _loadSentMailContacts(ref, existingEmails);
    }
  }

  static Future<List<MailAddress>> _loadNativeContacts(
    Set<String> existingEmails,
  ) async {
    final permissionStatus = await FlutterContacts.permissions.check(.read);
    if (permissionStatus != .granted) {
      // Request permission if not already granted
      final requestedPermissionStatus = await FlutterContacts.permissions
          .request(.read);
      if (requestedPermissionStatus != .granted) {
        return [];
      }
    }
    final contacts = await FlutterContacts.getAll(
      properties: {
        .email,
        .name,
        .note,
        .phone,
        .organization,
        .photoFullRes,
        .website,
        .address,
        .event,
        .relation,
      },
    );
    final result = <MailAddress>[];
    for (final contact in contacts) {
      for (final email in contact.emails) {
        final address = email.address.trim();
        if (address.isNotEmpty &&
            !existingEmails.contains(address.toLowerCase())) {
          result.add(MailAddress(contact.displayName, address));
          break; // show one candidate per contact in the import list
        }
      }
    }
    result.sort(
      (a, b) =>
          (a.personalName ?? a.email).compareTo(b.personalName ?? b.email),
    );

    return result;
  }

  static Future<List<MailAddress>> _loadSentMailContacts(
    WidgetRef ref,
    Set<String> existingEmails,
  ) async {
    final accounts = ref.read(realAccountsProvider);
    final byEmail = <String, MailAddress>{};

    for (final account in accounts) {
      final mailClient = EmailService.instance.createMailClient(
        account.mailAccount,
        account.name,
        null,
      );
      try {
        await mailClient.connect();
        final mailbox = await mailClient.selectMailboxByFlag(MailboxFlag.sent);
        if (mailbox.messagesExists > 0) {
          var startId = mailbox.messagesExists - 200;
          if (startId < 1) startId = 1;
          final messages = await mailClient.fetchMessageSequence(
            MessageSequence.fromRangeToLast(startId),
            fetchPreference: FetchPreference.envelope,
          );
          for (final message in messages) {
            _collectAddresses(message.to, byEmail, existingEmails);
            _collectAddresses(message.cc, byEmail, existingEmails);
            _collectAddresses(message.bcc, byEmail, existingEmails);
          }
        }
      } catch (e, s) {
        logger.e('Unable to load sent messages: $e', error: e, stackTrace: s);
      } finally {
        await mailClient.disconnect();
      }
    }

    final result = byEmail.values.toList()
      ..sort(
        (a, b) =>
            (a.personalName ?? a.email).compareTo(b.personalName ?? b.email),
      );

    return result;
  }

  static void _collectAddresses(
    List<MailAddress>? addresses,
    Map<String, MailAddress> result,
    Set<String> existingEmails,
  ) {
    if (addresses == null) return;
    for (final address in addresses) {
      final key = address.email.toLowerCase();
      if (existingEmails.contains(key)) continue;
      final existing = result[key];
      if (existing == null || !existing.hasPersonalName) {
        result[key] = address;
      }
    }
  }
}
