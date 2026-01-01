import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printer_app/services/printer_discovery_service.dart';

import 'printer_connected_screen.dart';
import 'printer_not_connected_screen.dart';

class AvailablePrintersScreen extends StatefulWidget {
  const AvailablePrintersScreen({
    super.key,
    required this.filePath,
    required this.fileName,
  });

  final String filePath;
  final String fileName;

  @override
  State<AvailablePrintersScreen> createState() =>
      _AvailablePrintersScreenState();
}

class _AvailablePrintersScreenState extends State<AvailablePrintersScreen> {
  final PrinterDiscoveryService _discoveryService = PrinterDiscoveryService();
  List<DiscoveredPrinter> _printers = [];
  DiscoveredPrinter? _selectedPrinter;
  bool _isScanning = false;
  String? _errorMessage;
  StreamSubscription? _printersSubscription;
  String _scanStatus = 'Tap scan to find printers';

  @override
  void initState() {
    super.initState();
    _setupPrinterStream();
    _startInitialScan();
  }

  void _setupPrinterStream() {
    _printersSubscription = _discoveryService.printersStream.listen((printers) {
      if (mounted) {
        setState(() {
          _printers = printers;
          // Auto-select first printer if none selected
          if (_selectedPrinter == null && _printers.isNotEmpty) {
            _selectedPrinter = _printers.first;
          }
        });
      }
    });
  }

  Future<void> _startInitialScan() async {
    await _startScanning();
  }

  Future<void> _startScanning() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _scanStatus = 'Scanning for printers...';
    });

    try {
      // Request permissions first
      bool hasPermissions = await _discoveryService.requestPermissions();
      if (!hasPermissions) {
        setState(() {
          _errorMessage =
              'Permissions required. Please grant Bluetooth and Location permissions.';
          _isScanning = false;
          _scanStatus = 'Permission denied';
        });
        return;
      }

      // Check Bluetooth state
      bool bluetoothEnabled = await _discoveryService.isBluetoothEnabled();
      if (!bluetoothEnabled) {
        setState(() {
          _scanStatus = 'Scanning WiFi only (Bluetooth off)';
        });
      } else {
        setState(() {
          _scanStatus = 'Scanning WiFi & Bluetooth...';
        });
      }

      // Start scanning
      await _discoveryService.startScanning();

      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanStatus = _printers.isEmpty
              ? 'No printers found. Tap scan to try again.'
              : '${_printers.length} printer(s) found';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _errorMessage = 'Scan failed: $e';
          _scanStatus = 'Scan failed';
        });
      }
    }
  }

  Future<void> _connectToPrinter() async {
    if (_selectedPrinter == null) return;

    // Show loading dialog
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Container(
          color: Colors.black45,
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: Color(0xFF5874FF),
                  strokeWidth: 3,
                ),
                SizedBox(height: 16),
                Text(
                  'Connecting to printer...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // Simulate connection attempt
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    Navigator.pop(context); // Close loading dialog

    // Check if printer is available
    final isConnected = _selectedPrinter!.isAvailable;

    if (isConnected) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PrinterConnectedScreen(
            printerName: _selectedPrinter!.name,
            filePath: widget.filePath,
            fileName: widget.fileName,
            printer: null, // We'll handle different printer types separately
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PrinterNotConnectedScreen()),
      );
    }
  }

  @override
  void dispose() {
    _printersSubscription?.cancel();
    _discoveryService.stopScanning();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Available Printers',
                    style: GoogleFonts.barlow(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  // Scan button
                  GestureDetector(
                    onTap: _isScanning ? null : _startScanning,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isScanning
                            ? Colors.grey[300]
                            : const Color(0xFF5874FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isScanning ? Icons.hourglass_empty : Icons.search,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isScanning ? 'Scanning...' : 'Scan',
                            style: GoogleFonts.barlow(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Scan status
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Icon(
                    _isScanning
                        ? Icons.wifi_find
                        : _errorMessage != null
                            ? Icons.error_outline
                            : Icons.info_outline,
                    size: 16,
                    color: _errorMessage != null
                        ? Colors.orange
                        : Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage ?? _scanStatus,
                      style: GoogleFonts.barlow(
                        fontSize: 13,
                        color: _errorMessage != null
                            ? Colors.orange
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _printers.isEmpty && !_isScanning
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.print_disabled,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'No printers found',
                            style: GoogleFonts.barlow(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 48),
                            child: Text(
                              'Make sure your printer is powered on and connected to WiFi or Bluetooth is enabled',
                              style: GoogleFonts.barlow(
                                fontSize: 14,
                                color: Colors.grey[600],
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _startScanning,
                            icon: const Icon(Icons.refresh, size: 20),
                            label: Text(
                              'Scan Again',
                              style: GoogleFonts.barlow(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5874FF),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: _printers.length,
                      itemBuilder: (context, index) {
                        final printer = _printers[index];
                        final isSelected = _selectedPrinter == printer;
                        return _PrinterCard(
                          printer: printer,
                          isSelected: isSelected,
                          onTap: () {
                            setState(() => _selectedPrinter = printer);
                          },
                        );
                      },
                    ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GestureDetector(
                onTap: _selectedPrinter != null ? _connectToPrinter : null,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: _selectedPrinter != null
                        ? const LinearGradient(
                            colors: [Color(0xFF5874FF), Color(0xFF93A3F5)],
                          )
                        : null,
                    color: _selectedPrinter == null ? Colors.grey[400] : null,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedPrinter != null
                          ? const Color(0xFF7086F3)
                          : Colors.grey[400]!,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Connect',
                      style: GoogleFonts.barlow(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _PrinterCard extends StatelessWidget {
  const _PrinterCard({
    required this.printer,
    required this.isSelected,
    required this.onTap,
  });

  final DiscoveredPrinter printer;
  final bool isSelected;
  final VoidCallback onTap;

  IconData _getPrinterIcon() {
    switch (printer.type) {
      case PrinterType.bluetooth:
        return Icons.bluetooth;
      case PrinterType.wifi:
        return Icons.wifi;
      case PrinterType.system:
        return Icons.print;
    }
  }

  Color _getPrinterColor() {
    switch (printer.type) {
      case PrinterType.bluetooth:
        return const Color(0xFF2196F3);
      case PrinterType.wifi:
        return const Color(0xFF4CAF50);
      case PrinterType.system:
        return const Color(0xFF5874FF);
    }
  }

  String _getPrinterTypeLabel() {
    switch (printer.type) {
      case PrinterType.bluetooth:
        return 'Bluetooth';
      case PrinterType.wifi:
        return 'WiFi';
      case PrinterType.system:
        return 'System';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: printer.isAvailable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFECECEC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF3A52C9) : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  const BoxShadow(
                    color: Color.fromRGBO(58, 82, 201, 0.3),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.print,
                    size: 40,
                    color: printer.isAvailable
                        ? _getPrinterColor()
                        : Colors.grey,
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _getPrinterColor(),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getPrinterIcon(),
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  Text(
                    printer.name,
                    style: GoogleFonts.barlow(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getPrinterColor().withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getPrinterIcon(),
                          size: 12,
                          color: _getPrinterColor(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getPrinterTypeLabel(),
                          style: GoogleFonts.barlow(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _getPrinterColor(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: printer.isAvailable
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      printer.isAvailable ? 'Available' : 'Offline',
                      style: GoogleFonts.barlow(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: printer.isAvailable
                            ? Colors.green[700]
                            : Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
