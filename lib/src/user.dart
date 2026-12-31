import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:enough_mail/enough_mail.dart';

class User with ChangeNotifier {
  String? _name;
  String? get name => _name;
  set name(String? value) {
    _name = value;
    notifyListeners();
  }

  List<MailAccount> accounts = <MailAccount>[];
}
