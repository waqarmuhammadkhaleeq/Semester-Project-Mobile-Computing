import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'signup_screen.dart';

class Request {
  final String id, requester, source, waste, address, time;
  final bool paid; // commercial requests only
  bool verified;
  String? collector;
  String status;
  Request(
      this.id, this.requester, this.source, this.waste, this.address, this.time,
      {this.paid = false,
      this.verified = false,
      this.collector,
      this.status = 'Submitted'});
}

class AdministratorScreen extends StatefulWidget {
  const AdministratorScreen({super.key});

  @override
  State<AdministratorScreen> createState() => _AdministratorScreenState();
}

class _AdministratorScreenState extends State<AdministratorScreen> {
  static const _collectors = [
    'Unit 01 - Ali Raza',
    'Unit 02 - Bilal Ahmed',
    'Unit 03 - Usman Tariq',
  ];

  String _filter = 'All';
  final List<Request> _requests = [
    Request('R-1041', 'Khaleeq Waqar', 'Citizen', 'Plastic',
        'Sector B, Street 4', 'Today, 09:10 AM'),
    Request('R-1042', 'Green Bites Café', 'Commercial', 'Organic',
        'Commercial Area, Chaklala Scheme III', 'Today, 08:55 AM',
        paid: true),
    Request('R-1043', 'Metro Hardware', 'Commercial', 'Metal',
        'Sector D, Street 1', 'Today, 08:20 AM',
        paid: true, verified: true),
    Request('R-1044', 'Hamza Malik', 'Citizen', 'Paper', 'Sector A, Street 6',
        'Yesterday, 06:30 PM',
        status: 'Assigned', collector: 'Unit 02 - Bilal Ahmed'),
    Request('R-1045', 'Sunrise Clinic', 'Commercial', 'Mixed',
        'Sector C, Street 3', 'Yesterday, 02:15 PM'),
    Request('R-1046', 'Sana Iqbal', 'Citizen', 'Organic', 'Sector C, Street 5',
        'Yesterday, 10:05 AM',
        status: 'Collected', collector: 'Unit 01 - Ali Raza'),
  ];

  int get _pending => _requests.where((r) => r.status == 'Submitted').length;
  int get _unverified => _requests
      .where((r) => r.source == 'Commercial' && r.paid && !r.verified)
      .length;
  int get _assigned => _requests.where((r) => r.status == 'Assigned').length;

  String _pill(Request r) => r.status != 'Submitted'
      ? r.status
      : (r.verified ? 'Payment Verified' : 'Submitted');

  String _payment(Request r) {
    if (r.source == 'Citizen') return 'Payment: not required';
    if (!r.paid) return 'Payment: pending';
    return r.verified
        ? 'Payment: paid · verified'
        : 'Payment: paid · awaiting verification';
  }

  @override
  Widget build(BuildContext context) {
    final visible = _requests
        .where((r) => _filter == 'All' || r.source == _filter)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrator Control'),
        actions: [
          IconButton(
            tooltip: 'Switch role',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SignUpScreen()),
                (route) => false),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            _stat('Pending', _pending, const Color(0xFF92400E)),
            const SizedBox(width: 8),
            _stat('Unverified Payments', _unverified, AppColors.ink),
            const SizedBox(width: 8),
            _stat('Assigned', _assigned, const Color(0xFF1E40AF)),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            for (final f in ['All', 'Citizen', 'Commercial'])
              AppChoiceChip(
                  label: f,
                  selected: _filter == f,
                  onSelected: () => setState(() => _filter = f)),
          ]),
          const SizedBox(height: 12),
          for (final r in visible) ...[_card(r), const SizedBox(height: 10)],
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                  child: Text('No requests',
                      style: TextStyle(color: AppColors.muted))),
            ),
        ],
      ),
    );
  }

  Widget _stat(String label, int n, Color accent) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: cardDecoration(),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$n',
                style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w700, color: accent)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 2,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
          ]),
        ),
      );

  Widget _card(Request r) {
    final canVerify =
        r.source == 'Commercial' && r.paid && r.status != 'Collected';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(r.id,
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const Spacer(),
            StatusChip(_pill(r)),
          ]),
          const SizedBox(height: 6),
          Text(r.requester,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text('${r.source} · ${r.waste} waste',
              style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 8),
          _line(Icons.place_outlined, r.address),
          _line(Icons.schedule, r.time),
          _line(Icons.payments_outlined, _payment(r)),
          const SizedBox(height: 12),
          if (canVerify) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => r.verified = !r.verified),
                icon: Icon(
                    r.verified ? Icons.check_circle : Icons.verified_outlined,
                    size: 18),
                label: Text(r.verified ? 'Payment Verified' : 'Verify Payment'),
                style: r.verified
                    ? OutlinedButton.styleFrom(
                        backgroundColor: AppColors.tint,
                        side: const BorderSide(color: AppColors.primary))
                    : null,
              ),
            ),
            const SizedBox(height: 8),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButton<String>(
              value: r.collector,
              isExpanded: true,
              underline: const SizedBox.shrink(),
              hint: const Text('Assign collector'),
              items: [
                for (final c in _collectors)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: r.status == 'Collected'
                  ? null
                  : (v) => setState(() {
                        r.collector = v;
                        r.status = 'Assigned';
                      }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(children: [
          Icon(icon, size: 15, color: AppColors.muted),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ]),
      );
}
