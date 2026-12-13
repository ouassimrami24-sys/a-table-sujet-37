// Keep the Material import used in the course examples.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../domain/order.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _scanner = MobileScannerController(formats: [BarcodeFormat.qrCode]);
  bool _done = false;
  bool _invalid = false;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scanner une table')),
      body: Column(
        children: [
          Expanded(
            child: MobileScanner(
              controller: _scanner,
              errorBuilder: (context, error) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Caméra indisponible. Vérifiez son autorisation dans les réglages Android.',
                  ),
                ),
              ),
              onDetect: (capture) {
                if (_done || !mounted) return;
                for (final barcode in capture.barcodes) {
                  final table = parseTable(barcode.rawValue ?? '');
                  if (table != null) {
                    _done = true;
                    Navigator.pop(context, table);
                    return;
                  }
                }
                if (!_invalid) setState(() => _invalid = true);
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                _invalid
                    ? 'Ce QR ne correspond pas à une table du restaurant.'
                    : 'Placez le QR de votre table dans le cadre de la caméra.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TableCodes extends StatelessWidget {
  const TableCodes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR des tables')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 12,
        itemBuilder: (context, index) => Card(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Text(
                'Table ${index + 1}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              QrImageView(
                data: 'table37:${index + 1}',
                size: 176,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
