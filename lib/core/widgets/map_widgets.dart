import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_colors.dart';
import 'buttons.dart';

const kUlaanbaatar = LatLng(47.9184, 106.9177);
const _tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _userAgent = 'com.example.jobspro';

Marker _pin(LatLng p) => Marker(
      point: p,
      width: 44,
      height: 44,
      alignment: Alignment.topCenter, // pin tip sits on the point
      child: const Icon(Icons.location_on, color: AppColors.orange, size: 44),
    );

/// Зөвхөн харах газрын зураг: ажил хаана байгааг харуулна.
class JobMapPreview extends StatelessWidget {
  final double lat;
  final double lng;
  final double height;
  const JobMapPreview({super.key, required this.lat, required this.lng, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final p = LatLng(lat, lng);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: p,
            initialZoom: 15,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            TileLayer(urlTemplate: _tiles, userAgentPackageName: _userAgent),
            MarkerLayer(markers: [_pin(p)]),
          ],
        ),
      ),
    );
  }
}

/// Бүтэн дэлгэцийн байршил сонгогч. Газрын зураг дээр дарж цэг тавина, дараа нь баталгаажуулна.
class LocationPickerScreen extends StatefulWidget {
  final LatLng? initial;
  const LocationPickerScreen({super.key, this.initial});
  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ажлын байршил сонгох')),
      body: Stack(children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: _picked ?? kUlaanbaatar,
            initialZoom: _picked == null ? 12 : 15,
            onTap: (_, point) => setState(() => _picked = point),
          ),
          children: [
            TileLayer(urlTemplate: _tiles, userAgentPackageName: _userAgent),
            if (_picked != null) MarkerLayer(markers: [_pin(_picked!)]),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: context.c.surface, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  _picked == null ? 'Газрын зураг дээр дарж байршлаа тэмдэглэнэ үү' : '${_picked!.latitude.toStringAsFixed(5)}, ${_picked!.longitude.toStringAsFixed(5)}',
                  style: TextStyle(color: context.c.textSecondary, fontSize: 12),
                ),
              ),
              const SizedBox(height: 10),
              GradientButton(label: 'Байршлыг баталгаажуулах', onPressed: _picked == null ? null : () => Navigator.pop(context, _picked)),
            ]),
          ),
        ),
      ]),
    );
  }
}
