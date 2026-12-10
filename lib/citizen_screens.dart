import 'package:flutter/material.dart';

import 'models.dart';
import 'shared.dart';

/// The signed-in shell has only the three citizen destinations.
class CitizenShell extends StatefulWidget {
  const CitizenShell({
    required this.account,
    required this.onSignOut,
    super.key,
  });

  final CitizenAccount account;
  final VoidCallback onSignOut;

  @override
  State<CitizenShell> createState() => _CitizenShellState();
}

class _CitizenShellState extends State<CitizenShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CitizenStore.instance,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          leadingWidth: 56,
          leading: const Padding(
            padding: EdgeInsets.only(left: 16),
            child: BrandMark(size: 38),
          ),
          title: const Text(
            'ReVibe',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => const _NotificationSheet(),
              ),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: IndexedStack(
            index: _tab,
            children: [
              _CitizenHomeScreen(
                account: widget.account,
                onOpenReports: () => setState(() => _tab = 1),
              ),
              _MyReportsScreen(account: widget.account),
              _CitizenProfileScreen(
                account: widget.account,
                onSignOut: widget.onSignOut,
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'My Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _CitizenHomeScreen extends StatelessWidget {
  const _CitizenHomeScreen({
    required this.account,
    required this.onOpenReports,
  });

  final CitizenAccount account;
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) {
    final reports = CitizenStore.instance.reportsFor(account);
    final pending = reports
        .where((report) => report.status != 'Collected')
        .length;
    final collected = reports
        .where((report) => report.status == 'Collected')
        .length;
    final firstName = account.name.trim().split(RegExp(r'\s+')).first;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WELCOME BACK, ${firstName.toUpperCase()}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .82),
                    fontSize: 10,
                    letterSpacing: .8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Make your neighborhood cleaner.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Every report helps move waste toward collection and reuse.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .85),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => pushPage<void>(
                    context,
                    ReportWasteScreen(account: account),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Report Waste'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Your activity'),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 20) / 3;
              return Wrap(
                spacing: 10,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: MetricCard(
                      label: 'Total reports',
                      value: '${reports.length}',
                      icon: Icons.description_outlined,
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MetricCard(
                      label: 'Pending',
                      value: '$pending',
                      icon: Icons.schedule_rounded,
                      tint: const Color(0xFFFFF3D6),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: MetricCard(
                      label: 'Collected',
                      value: '$collected',
                      icon: Icons.task_alt_rounded,
                    ),
                  ),
                ],
              );
            },
          ),
          SectionTitle(
            'Recent Reports',
            trailing: 'See all',
            onTrailing: onOpenReports,
          ),
          if (reports.isEmpty)
            const EmptyState(
              title: 'No reports yet',
              message:
                  'Your waste reports and collection updates will appear here.',
              icon: Icons.recycling_outlined,
            )
          else
            ...reports
                .take(3)
                .map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReportCard(
                      report: report,
                      onTap: () => pushPage<void>(
                        context,
                        ReportDetailsScreen(report: report),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class ReportWasteScreen extends StatefulWidget {
  const ReportWasteScreen({required this.account, super.key});

  final CitizenAccount account;

  @override
  State<ReportWasteScreen> createState() => _ReportWasteScreenState();
}

class _ReportWasteScreenState extends State<ReportWasteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notes = TextEditingController();
  String _category = 'Household waste';
  String? _location;
  String? _photoLabel;

  static const _categories = [
    'Household waste',
    'Plastic',
    'Paper & cardboard',
    'Garden waste',
    'Mixed recyclables',
    'Other',
  ];

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _selectLocation() async {
    final location = await pushPage<String>(
      context,
      LocationSelectionScreen(initialSelection: _location),
    );
    if (location != null) setState(() => _location = location);
  }

  Future<void> _selectPhoto() async {
    final photo = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _SamplePhotoPicker(),
    );
    if (photo != null) setState(() => _photoLabel = photo);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final report = CitizenStore.instance.addReport(
      owner: widget.account,
      category: _category,
      notes: _notes.text,
      location: _location!,
      photoLabel: _photoLabel,
    );
    showMessage(context, 'Report ${report.id} submitted');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Report Waste',
      subtitle: 'Share a few details about the pickup',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _StepBanner(
              title: 'Tell us what you found',
              subtitle: 'Your report will be added to your local demo history.',
            ),
            const SizedBox(height: 22),
            const FormLabel('Waste Category', required: true),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _category = value ?? _categories.first),
            ),
            const SizedBox(height: 18),
            const FormLabel('Description / Notes', required: true),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              maxLength: 220,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Describe the waste and any helpful details',
                alignLabelWithHint: true,
              ),
              validator: (value) => value == null || value.trim().length < 5
                  ? 'Add a short description'
                  : null,
            ),
            const SizedBox(height: 12),
            const FormLabel('Photograph'),
            OutlinedButton.icon(
              onPressed: _selectPhoto,
              icon: Icon(
                _photoLabel == null
                    ? Icons.add_a_photo_outlined
                    : Icons.check_circle_outline_rounded,
              ),
              label: Text(_photoLabel ?? 'Add Photograph'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                alignment: Alignment.centerLeft,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 7),
              child: Text(
                'The prototype uses sample photo choices; device gallery access is not connected.',
                style: TextStyle(color: AppColors.secondary, fontSize: 11),
              ),
            ),
            const SizedBox(height: 17),
            const FormLabel('Location', required: true),
            OutlinedButton.icon(
              onPressed: _selectLocation,
              icon: const Icon(Icons.location_on_outlined),
              label: Text(_location ?? 'Select Location'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                alignment: Alignment.centerLeft,
                foregroundColor: _location == null
                    ? AppColors.secondary
                    : AppColors.text,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            if (_location == null)
              const Padding(
                padding: EdgeInsets.only(top: 6, left: 4),
                child: Text(
                  'Choose and confirm a pickup location.',
                  style: TextStyle(color: AppColors.secondary, fontSize: 11),
                ),
              ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Submit Report',
              icon: Icons.send_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class LocationSelectionScreen extends StatefulWidget {
  const LocationSelectionScreen({super.key, this.initialSelection});

  final String? initialSelection;

  @override
  State<LocationSelectionScreen> createState() =>
      _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  static const _locations = [
    'Street 8, Gulberg, Lahore',
    'Model Town Park, Gate 2',
    'Johar Town, Block H',
    'Main Boulevard, Lahore',
  ];

  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection;
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Select Location',
      subtitle: 'Choose a pickup point from the demo map',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.map_outlined,
                  size: 96,
                  color: Color(0xFF9BCDB2),
                ),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
                const Positioned(
                  left: 16,
                  bottom: 14,
                  child: Text(
                    'Map preview · sample locations',
                    style: TextStyle(color: AppColors.secondary, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Nearby locations'),
          ..._locations.map(
            (location) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.mint,
                    child: Icon(Icons.place_outlined, color: AppColors.primary),
                  ),
                  title: Text(location),
                  subtitle: const Text('Lahore, Pakistan'),
                  trailing: Icon(
                    _selected == location
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: _selected == location
                        ? AppColors.primary
                        : AppColors.secondary,
                  ),
                  onTap: () => setState(() => _selected = location),
                ),
              ),
            ),
          ),
          const SectionTitle('Selected location'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selected ?? 'No location selected',
                    style: TextStyle(
                      color: _selected == null
                          ? AppColors.secondary
                          : AppColors.text,
                      fontWeight: _selected == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Confirm Location',
            icon: Icons.check_rounded,
            onPressed: _selected == null
                ? null
                : () => Navigator.pop(context, _selected),
          ),
        ],
      ),
    );
  }
}

class _MyReportsScreen extends StatelessWidget {
  const _MyReportsScreen({required this.account});

  final CitizenAccount account;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CitizenStore.instance,
      builder: (context, _) {
        final reports = CitizenStore.instance.reportsFor(account);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text(
              'My Reports',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            Text(
              '${reports.length} ${reports.length == 1 ? 'report' : 'reports'} submitted',
              style: const TextStyle(color: AppColors.secondary),
            ),
            const SizedBox(height: 19),
            if (reports.isEmpty)
              const EmptyState(
                title: 'No reports yet',
                message: 'When you submit a waste report, its details and status will appear here.',
                icon: Icons.receipt_long_outlined,
              )
            else
              ...reports.map(
                (report) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ReportCard(
                    report: report,
                    onTap: () => pushPage<void>(
                      context,
                      ReportDetailsScreen(report: report),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({required this.report, super.key});

  final WasteReport report;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Report Details',
      subtitle: report.id,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          report.category,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StatusPill(report.status),
                    ],
                  ),
                  if (report.isSample) ...[
                    const SizedBox(height: 8),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: StatusPill('Sample report'),
                    ),
                  ],
                  const Divider(height: 24),
                  _ReportDetailLine(label: 'Report ID', value: report.id),
                  _ReportDetailLine(
                    label: 'Submitted',
                    value: shortDate(report.submittedAt),
                  ),
                  _ReportDetailLine(label: 'Location', value: report.location),
                  _ReportDetailLine(label: 'Notes', value: report.notes),
                ],
              ),
            ),
          ),
          const SectionTitle('Photograph'),
          if (report.photoLabel == null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: const Row(
                children: [
                  Icon(Icons.photo_outlined, color: AppColors.secondary),
                  SizedBox(width: 10),
                  Text('No photograph attached'),
                ],
              ),
            )
          else
            _SamplePhotoPreview(label: report.photoLabel!),
          const SectionTitle('Progress Timeline'),
          _ProgressTimeline(status: report.status),
        ],
      ),
    );
  }
}

class _CitizenProfileScreen extends StatelessWidget {
  const _CitizenProfileScreen({required this.account, required this.onSignOut});

  final CitizenAccount account;
  final VoidCallback onSignOut;

  Future<void> _editProfile(BuildContext context) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(account: account),
    );
    if (saved == true && context.mounted) {
      showMessage(context, 'Profile updated');
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will return to the login screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed == true) onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CitizenStore.instance,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          const Text(
            'Citizen Profile',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your account information',
            style: TextStyle(color: AppColors.secondary),
          ),
          const SizedBox(height: 23),
          Center(
            child: Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: AppColors.mint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 42,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              account.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 3),
          Center(
            child: Text(
              account.email,
              style: const TextStyle(color: AppColors.secondary),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Name',
                  value: account.name,
                ),
                const Divider(height: 1, indent: 58),
                _ProfileInfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Registered email',
                  value: account.email,
                ),
                const Divider(height: 1, indent: 58),
                const _ProfileInfoRow(
                  icon: Icons.badge_outlined,
                  label: 'User role',
                  value: 'Citizen',
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          OutlinedButton.icon(
            onPressed: () => _editProfile(context),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Profile'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              side: const BorderSide(color: Color(0xFFFFD4D1)),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.account});

  final CitizenAccount account;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.account.name);
  late final _email = TextEditingController(text: widget.account.email);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = CitizenStore.instance.updateAccount(
      account: widget.account,
      name: _name.text,
      email: _email.text,
    );
    if (!updated) {
      showMessage(context, 'That email is already registered.');
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Profile',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            const FormLabel('Full Name', required: true),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) => value == null || value.trim().length < 2
                  ? 'Enter your name'
                  : null,
            ),
            const SizedBox(height: 14),
            const FormLabel('Email Address', required: true),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: validateEmail,
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Save Changes',
              icon: Icons.check_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report, required this.onTap});

  final WasteReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.recycling_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.category,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          shortDate(report.submittedAt),
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      report.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          report.id,
                          style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 11,
                          ),
                        ),
                        if (report.isSample) ...[
                          const SizedBox(width: 7),
                          const Text(
                            'Sample',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                        const Spacer(),
                        StatusPill(report.status),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.secondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressTimeline extends StatelessWidget {
  const _ProgressTimeline({required this.status});

  final String status;

  static const _steps = ['Submitted', 'Under Review', 'Assigned', 'Collected'];

  @override
  Widget build(BuildContext context) {
    final activeIndex = _steps.indexOf(status).clamp(0, _steps.length - 1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(17, 16, 17, 10),
        child: Column(
          children: List.generate(_steps.length, (index) {
            final reached = index <= activeIndex;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 27,
                  child: Column(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: reached
                              ? AppColors.primary
                              : const Color(0xFFEDF1EE),
                          shape: BoxShape.circle,
                        ),
                        child: reached
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 14,
                              )
                            : null,
                      ),
                      if (index < _steps.length - 1)
                        Container(
                          width: 2,
                          height: 30,
                          color: index < activeIndex
                              ? AppColors.primary
                              : AppColors.line,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    _steps[index],
                    style: TextStyle(
                      fontWeight: reached ? FontWeight.w700 : FontWeight.w400,
                      color: reached ? AppColors.text : AppColors.secondary,
                    ),
                  ),
                ),
                if (index == activeIndex) ...[
                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Text(
                      'Current',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _SamplePhotoPicker extends StatelessWidget {
  const _SamplePhotoPicker();

  static const _choices = [
    ('Demo photo: plastic bottles', Icons.local_drink_outlined),
    ('Demo photo: household waste', Icons.delete_outline_rounded),
    ('Demo photo: garden waste', Icons.yard_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose a sample photograph',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Select an example image for this local prototype.',
              style: TextStyle(color: AppColors.secondary, fontSize: 12),
            ),
            const SizedBox(height: 12),
            ..._choices.map(
              (choice) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: Icon(choice.$2, color: AppColors.primary),
                ),
                title: Text(choice.$1),
                onTap: () => Navigator.pop(context, choice.$1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SamplePhotoPreview extends StatelessWidget {
  const _SamplePhotoPreview({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 175,
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.photo_outlined, color: AppColors.primary, size: 46),
          const SizedBox(height: 9),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          const Text(
            'Sample image preview',
            style: TextStyle(color: AppColors.secondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _StepBanner extends StatelessWidget {
  const _StepBanner({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .75),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.recycling_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportDetailLine extends StatelessWidget {
  const _ReportDetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.secondary, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(height: 1.35, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        label,
        style: const TextStyle(color: AppColors.secondary, fontSize: 11),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NotificationSheet extends StatefulWidget {
  const _NotificationSheet();

  @override
  State<_NotificationSheet> createState() => _NotificationSheetState();
}

class _NotificationSheetState extends State<_NotificationSheet> {
  final Set<int> _read = {};
  static const _items = [
    ('One of your reports is under review', Icons.schedule_rounded),
    ('A collection was assigned', Icons.local_shipping_outlined),
    ('A waste report was collected', Icons.task_alt_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Notifications',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(
                    () => _read.addAll(
                      List.generate(_items.length, (index) => index),
                    ),
                  ),
                  child: const Text('Mark all read'),
                ),
              ],
            ),
            ...List.generate(_items.length, (index) {
              final item = _items[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: Icon(item.$2, color: AppColors.primary, size: 19),
                ),
                title: Text(
                  item.$1,
                  style: TextStyle(
                    fontWeight: _read.contains(index)
                        ? FontWeight.w400
                        : FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                trailing: _read.contains(index)
                    ? null
                    : const Icon(
                        Icons.circle,
                        color: AppColors.primary,
                        size: 8,
                      ),
                onTap: () => setState(() => _read.add(index)),
              );
            }),
          ],
        ),
      ),
    );
  }
}
