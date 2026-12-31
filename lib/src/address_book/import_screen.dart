import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

class _ImportCandidate {
  const _ImportCandidate({required this.emails, this.name});

  final List<String> emails;
  final String? name;

  String get displayName => name ?? emails.first;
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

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

    final selected = useState<Set<_ImportCandidate>>({});

    // Pre-select all when candidates finish loading
    useEffect(() {
      final data = snapshot.data;
      if (data != null && selected.value.isEmpty && data.isNotEmpty) {
        selected.value = data.toSet();
      }
      return null;
    }, [snapshot.connectionState]);

    final title = source == AddressBookImportSource.nativeContacts
        ? text.addressBookImportFromNative
        : text.addressBookImportFromSentMail;

    final candidates = snapshot.data ?? [];
    final allSelected =
        candidates.isNotEmpty && candidates.every(selected.value.contains);

    final page = BasePage(
      title: title,
      includeDrawer: false,
      appBarActions: [
        if (snapshot.hasData && candidates.isNotEmpty) ...[
          IconButton(
            icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
            color: colors.onSurface,
            tooltip: allSelected
                ? text.addressBookImportDeselectAll
                : text.addressBookImportSelectAll,
            onPressed: () {
              selected.value = allSelected ? {} : candidates.toSet();
            },
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: colors.onSurface),
            onPressed: selected.value.isEmpty
                ? null
                : () => _import(
                    context,
                    ref,
                    candidates.where(selected.value.contains),
                  ),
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
                final candidate = candidates[index];
                final subtitleEmails = candidate.name == null
                    ? candidate.emails.skip(1)
                    : candidate.emails;

                return CheckboxListTile(
                  value: selected.value.contains(candidate),
                  title: Text(candidate.displayName),
                  subtitle: subtitleEmails.isEmpty
                      ? null
                      : Text(subtitleEmails.join('\n')),
                  onChanged: (value) {
                    final next = {...selected.value};
                    if (value ?? false) {
                      next.add(candidate);
                    } else {
                      next.remove(candidate);
                    }
                    selected.value = next;
                  },
                );
              },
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

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    Iterable<_ImportCandidate> candidates,
  ) async {
    final text = ref.text;
    final notifier = ref.read(addressBookProvider.notifier);
    final toImport = candidates.toList();
    for (final candidate in toImport) {
      await notifier.addEntry(emails: candidate.emails, name: candidate.name);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text.addressBookImportSuccess(toImport.length))),
      );
      Navigator.of(context).pop();
    }
  }

  static Future<List<_ImportCandidate>> _loadCandidates(
    AddressBookImportSource source,
    WidgetRef ref,
    Set<String> existingEmails,
  ) async {
    final candidates = await switch (source) {
      AddressBookImportSource.nativeContacts => _loadNativeContacts(
        existingEmails,
      ),
      AddressBookImportSource.sentMail => _loadSentMailContacts(
        ref,
        existingEmails,
      ),
    };

    return candidates..sort((a, b) => a.displayName.compareTo(b.displayName));
  }

  static Future<List<_ImportCandidate>> _loadNativeContacts(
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
    final contacts = await FlutterContacts.getAll(properties: {.email, .name});
    final result = <_ImportCandidate>[];
    for (final contact in contacts) {
      final emails = <String>[];
      final seen = <String>{};
      for (final email in contact.emails) {
        final address = email.address.trim();
        final key = address.toLowerCase();
        if (address.isNotEmpty &&
            !existingEmails.contains(key) &&
            seen.add(key)) {
          emails.add(address);
        }
      }
      if (emails.isNotEmpty) {
        final name = contact.displayName?.trim();
        result.add(
          _ImportCandidate(emails: emails, name: name == '' ? null : name),
        );
      }
    }

    return result;
  }

  static Future<List<_ImportCandidate>> _loadSentMailContacts(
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

    return [
      for (final address in byEmail.values)
        _ImportCandidate(
          emails: [address.email],
          name: address.hasPersonalName ? address.personalName : null,
        ),
    ];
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
