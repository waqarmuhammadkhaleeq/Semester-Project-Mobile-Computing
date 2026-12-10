import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_theme.dart';
import 'signup_screen.dart';

class Report {
  final String type, location, time, status, notes;
  const Report(this.type, this.location, this.time, this.status,
      [this.notes = '']);
}

class CitizenScreen extends StatefulWidget {
  const CitizenScreen({super.key});

  @override
  State<CitizenScreen> createState() => _CitizenScreenState();
}

class _CitizenScreenState extends State<CitizenScreen> {
  static const _types = ['Plastic', 'Organic', 'Metal', 'Paper', 'Mixed'];
  static const _icons = {
    'Plastic': Icons.local_drink_outlined,
    'Organic': Icons.eco_outlined,
    'Metal': Icons.hardware_outlined,
    'Paper': Icons.description_outlined,
    'Mixed': Icons.delete_outline,
  };

  LatLng _pinLatLng = const LatLng(33.5969, 73.0638);
  String _type = 'Plastic';
  bool _hasPhoto = false;
  final _notes = TextEditingController();
  final List<Report> _reports = [
    const Report('Plastic', '33.5969, 73.0638', 'Today, 08:40 AM', 'Assigned'),
    const Report(
        'Organic', '33.6002, 73.0675', 'Yesterday, 05:10 PM', 'Collected'),
  ];

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String get _address =>
      '${_pinLatLng.latitude.toStringAsFixed(4)}, ${_pinLatLng.longitude.toStringAsFixed(4)}';

  void _submit() {
    final n = DateTime.now();
    final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
    final m = n.minute.toString().padLeft(2, '0');
    final ap = n.hour >= 12 ? 'PM' : 'AM';
    setState(() {
      _reports.insert(
          0,
          Report(_type, _address, 'Today, $h:$m $ap', 'Submitted',
              _notes.text.trim()));
      _hasPhoto = false;
      _notes.clear();
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Report submitted')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Citizen Portal'),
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.place, size: 14, color: AppColors.primary),
                  SizedBox(width: 4),
                  Text('Chaklala Cantt, Rawalpindi',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ]),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _mapCard(),
          const SizedBox(height: 16),
          _reportCard(),
          const SizedBox(height: 20),
          const Text('My Reports',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final r in _reports) ...[
            _reportTile(r),
            const SizedBox(height: 10)
          ],
        ],
      ),
    );
  }

  // ---------- Map ----------
  Widget _mapCard() {
    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: Stack(children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: _pinLatLng,
                  initialZoom: 15,
                  onTap: (_, point) => setState(() => _pinLatLng = point),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.revibe.smartwaste',
                  ),
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: _pinLatLng,
                        radius: 80,
                        color: AppColors.primary.withAlpha(28),
                        borderColor: AppColors.primary.withAlpha(140),
                        borderStrokeWidth: 2,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _pinLatLng,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6)),
                  child: const Text('Tap map to move pin',
                      style: TextStyle(fontSize: 11, color: AppColors.muted)),
                ),
              ),
            ]),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border))),
            child: Row(children: [
              const Icon(Icons.my_location, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Selected Pin: $_address — GPS Ready',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // ---------- Report form ----------
  Widget _reportCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Report Waste',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          const Text('Waste type',
              style: TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final t in _types)
              AppChoiceChip(
                  label: t,
                  selected: _type == t,
                  onSelected: () => setState(() => _type = t)),
          ]),
          const SizedBox(height: 12),
          _photoBox(),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: _submit, child: const Text('Submit Report')),
          ),
        ],
      ),
    );
  }

  Widget _photoBox() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() => _hasPhoto = !_hasPhoto),
      child: Container(
        height: 96,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _hasPhoto ? AppColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color:
                _hasPhoto ? AppColors.primary.withAlpha(90) : AppColors.border,
            width: 1.2,
          ),
        ),
        child: _hasPhoto
            ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.image_outlined, size: 34, color: AppColors.primary),
                SizedBox(width: 12),
                Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('waste_photo.jpg',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('Photo attached · tap to remove',
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted)),
                    ]),
              ])
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                    Icon(Icons.add_a_photo_outlined, color: AppColors.muted),
                    SizedBox(height: 6),
                    Text('Tap to attach waste photo',
                        style: TextStyle(fontSize: 13, color: AppColors.muted)),
                  ]),
      ),
    );
  }

  // ---------- Report tile ----------
  Widget _reportTile(Report r) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(_icons[r.type], size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${r.type} waste',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(r.location,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.muted)),
                    Text(r.time,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                    if (r.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(r.notes,
                            style: const TextStyle(
                                fontSize: 12, fontStyle: FontStyle.italic)),
                      ),
                  ]),
            ),
            StatusChip(r.status),
          ]),
          const SizedBox(height: 14),
          _Progress(r.status),
        ],
      ),
    );
  }
}

/// Submitted → Assigned → Collected step tracker.
class _Progress extends StatelessWidget {
  final String status;
  const _Progress(this.status);

  static const _steps = ['Submitted', 'Assigned', 'Collected'];

  @override
  Widget build(BuildContext context) {
    final idx = _steps.indexOf(status);
    final items = <Widget>[];
    for (var i = 0; i < _steps.length; i++) {
      final done = i <= idx;
      items.add(SizedBox(
        width: 64,
        child: Column(children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.primary : Colors.white,
              border: Border.all(
                  color: done ? AppColors.primary : AppColors.border,
                  width: 1.5),
            ),
            child: done
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
          const SizedBox(height: 4),
          Text(_steps[i],
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                  color: done ? AppColors.ink : AppColors.muted)),
        ]),
      ));
      if (i < _steps.length - 1) {
        items.add(Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.only(top: 11),
            color: i < idx ? AppColors.primary : AppColors.border,
          ),
        ));
      }
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: items);
  }
}
