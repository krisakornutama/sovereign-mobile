import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String _status = 'Tap the button to read your location';
  Position? _position;

  Future<void> _read() async {
    setState(() => _status = 'Requesting permission...');
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _status = 'Permission denied');
        return;
      }
      setState(() => _status = 'Reading position...');
      final position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _status = 'Lat ${position.latitude.toStringAsFixed(5)}, '
            'Lng ${position.longitude.toStringAsFixed(5)}';
      });
    } catch (e) {
      if (mounted) setState(() => _status = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Location')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, size: 64),
            const SizedBox(height: 16),
            Text(_status, textAlign: TextAlign.center),
            if (_position != null) ...[
              const SizedBox(height: 8),
              Text('Accuracy: ${_position!.accuracy.toStringAsFixed(1)} m'),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: _read, child: const Text('Get location')),
          ],
        ),
      ),
    );
  }
}
