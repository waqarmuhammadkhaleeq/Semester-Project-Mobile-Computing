import 'package:flutter/foundation.dart';

class CitizenAccount {
  CitizenAccount({
    required this.name,
    required this.email,
    required int passwordHash,
  }) : _passwordHash = passwordHash;

  String name;
  String email;
  final int _passwordHash;

  bool matchesPassword(String password) => password.hashCode == _passwordHash;
}

class WasteReport {
  WasteReport({
    required this.id,
    required this.ownerEmail,
    required this.category,
    required this.notes,
    required this.location,
    required this.submittedAt,
    required this.status,
    this.photoLabel,
    this.isSample = false,
  });

  final String id;
  String ownerEmail;
  final String category;
  final String notes;
  final String location;
  final DateTime submittedAt;
  final String status;
  final String? photoLabel;
  final bool isSample;
}

/// Session-only prototype data. Replace with Firebase repositories later.
class CitizenStore extends ChangeNotifier {
  CitizenStore._();

  static final CitizenStore instance = CitizenStore._();

  final Map<String, CitizenAccount> _accounts = {};
  final List<WasteReport> _reports = [];
  int _nextReportNumber = 2001;

  List<WasteReport> reportsFor(CitizenAccount account) =>
      _reports
          .where(
            (report) =>
                report.ownerEmail.toLowerCase() == account.email.toLowerCase(),
          )
          .toList()
        ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

  CitizenAccount? signIn(String email, String password) {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || !account.matchesPassword(password)) return null;
    return account;
  }

  CitizenAccount? createAccount({
    required String name,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) return null;

    final account = CitizenAccount(
      name: name.trim(),
      email: email.trim(),
      passwordHash: password.hashCode,
    );
    _accounts[normalizedEmail] = account;
    _addSampleReports(account);
    notifyListeners();
    return account;
  }

  bool updateAccount({
    required CitizenAccount account,
    required String name,
    required String email,
  }) {
    final oldKey = account.email.toLowerCase();
    final newEmail = email.trim();
    final newKey = newEmail.toLowerCase();
    if (newKey != oldKey && _accounts.containsKey(newKey)) return false;

    _accounts.remove(oldKey);
    account
      ..name = name.trim()
      ..email = newEmail;
    _accounts[newKey] = account;
    for (final report in _reports) {
      if (report.ownerEmail.toLowerCase() == oldKey)
        report.ownerEmail = newEmail;
    }
    notifyListeners();
    return true;
  }

  WasteReport addReport({
    required CitizenAccount owner,
    required String category,
    required String notes,
    required String location,
    String? photoLabel,
  }) {
    final report = WasteReport(
      id: 'RV-${_nextReportNumber++}',
      ownerEmail: owner.email,
      category: category,
      notes: notes.trim(),
      location: location,
      submittedAt: DateTime.now(),
      status: 'Submitted',
      photoLabel: photoLabel,
    );
    _reports.add(report);
    notifyListeners();
    return report;
  }

  void _addSampleReports(CitizenAccount account) {
    final now = DateTime.now();
    final examples = [
      (
        'Household waste',
        'Tied bags beside the community bin.',
        'Street 8, Gulberg, Lahore',
        'Submitted',
        null,
      ),
      (
        'Plastic',
        'Clean bottles collected for recycling.',
        'Model Town Park, Gate 2',
        'Under Review',
        'Demo photo: plastic bottles',
      ),
      (
        'Paper & cardboard',
        'Flattened boxes ready for pickup.',
        'Johar Town, Block H',
        'Assigned',
        null,
      ),
      (
        'Garden waste',
        'Leaves and small branches after trimming.',
        'Main Boulevard, Lahore',
        'Collected',
        'Demo photo: garden waste',
      ),
    ];
    for (final example in examples) {
      _reports.add(
        WasteReport(
          id: 'RV-${_nextReportNumber++}',
          ownerEmail: account.email,
          category: example.$1,
          notes: example.$2,
          location: example.$3,
          submittedAt: now.subtract(Duration(days: _nextReportNumber % 4)),
          status: example.$4,
          photoLabel: example.$5,
          isSample: true,
        ),
      );
    }
  }
}
