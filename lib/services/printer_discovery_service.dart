import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

enum PrinterType { wifi, bluetooth, system }

class DiscoveredPrinter {
  final String name;
  final String address;
  final PrinterType type;
  final bool isAvailable;
  final BluetoothDevice? bluetoothDevice;

  DiscoveredPrinter({
    required this.name,
    required this.address,
    required this.type,
    required this.isAvailable,
    this.bluetoothDevice,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiscoveredPrinter &&
          runtimeType == other.runtimeType &&
          address == other.address;

  @override
  int get hashCode => address.hashCode;
}

class PrinterDiscoveryService {
  static final PrinterDiscoveryService _instance =
      PrinterDiscoveryService._internal();
  factory PrinterDiscoveryService() => _instance;
  PrinterDiscoveryService._internal();

  final StreamController<List<DiscoveredPrinter>> _printersController =
      StreamController<List<DiscoveredPrinter>>.broadcast();

  Stream<List<DiscoveredPrinter>> get printersStream =>
      _printersController.stream;

  final Set<DiscoveredPrinter> _discoveredPrinters = {};
  StreamSubscription? _bluetoothScanSubscription;
  bool _isScanning = false;

  /// Request all required permissions
  Future<bool> requestPermissions() async {
    if (!Platform.isAndroid) {
      return true; // iOS handles permissions differently
    }

    // Request Bluetooth permissions
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location,
    ].request();

      bool allGranted = statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );

    return allGranted;
  }

  /// Check if Bluetooth is enabled
  Future<bool> isBluetoothEnabled() async {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        final adapterState = await FlutterBluePlus.adapterState.first;
        return adapterState == BluetoothAdapterState.on;
      }
      return false;
    } catch (e) {
      debugPrint('Error checking Bluetooth state: $e');
      return false;
    }
  }

  /// Start scanning for both WiFi and Bluetooth printers
  Future<void> startScanning() async {
    if (_isScanning) return;

    _isScanning = true;
    _discoveredPrinters.clear();

    // Add system printer as fallback
    _discoveredPrinters.add(
      DiscoveredPrinter(
        name: 'System Print Service',
        address: 'system_print_service',
        type: PrinterType.system,
        isAvailable: true,
      ),
    );

    _printersController.add(_discoveredPrinters.toList());

    // Check permissions first
    bool hasPermissions = await requestPermissions();
    if (!hasPermissions) {
      debugPrint('Permissions not granted');
      _isScanning = false;
      return;
    }

    // Start Bluetooth scan
    await _scanBluetooth();

    // Scan WiFi network (simplified - scans common printer ports)
    await _scanWiFiNetwork();

    _isScanning = false;
  }

  /// Scan for Bluetooth printers
  Future<void> _scanBluetooth() async {
    try {
      bool isEnabled = await isBluetoothEnabled();
      if (!isEnabled) {
        debugPrint('Bluetooth is not enabled');
        return;
      }

      // Start scanning for Bluetooth devices
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 10),
        androidUsesFineLocation: true,
      );

      // Listen to scan results
      _bluetoothScanSubscription =
          FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          // Filter for printer devices (common printer names contain these keywords)
          String deviceName = result.device.platformName.toLowerCase();
          if (_isPrinterDevice(deviceName)) {
            final printer = DiscoveredPrinter(
              name: result.device.platformName.isNotEmpty
                  ? result.device.platformName
                  : 'Bluetooth Printer',
              address: result.device.remoteId.str,
              type: PrinterType.bluetooth,
              isAvailable: true,
              bluetoothDevice: result.device,
            );

            _discoveredPrinters.add(printer);
            _printersController.add(_discoveredPrinters.toList());
          }
        }
      });

      // Wait for scan to complete
      await Future.delayed(const Duration(seconds: 10));
      await FlutterBluePlus.stopScan();
      _bluetoothScanSubscription?.cancel();
    } catch (e) {
      debugPrint('Error scanning Bluetooth: $e');
    }
  }

  /// Check if device name suggests it's a printer
  bool _isPrinterDevice(String deviceName) {
    if (deviceName.isEmpty) return false;

    final printerKeywords = [
      'print',
      'printer',
      'hp',
      'canon',
      'epson',
      'brother',
      'samsung',
      'xerox',
      'lexmark',
      'zebra',
      'star',
      'pos',
      'receipt',
      'label',
    ];

    return printerKeywords.any((keyword) => deviceName.contains(keyword));
  }

  /// Scan WiFi network for printers (simplified version)
  Future<void> _scanWiFiNetwork() async {
    try {
      // Get local network info
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );

      if (interfaces.isEmpty) return;

      // Get the first active interface
      final interface = interfaces.first;
      if (interface.addresses.isEmpty) return;

      final localAddress = interface.addresses.first;
      final subnet = _getSubnet(localAddress.address);

      // Scan common printer ports on local subnet
      // This is a simplified scan - in production, you'd want a more robust solution
      final List<Future> scanTasks = [];

      for (int i = 1; i < 255; i++) {
        final ip = '$subnet.$i';
        scanTasks.add(_checkPrinterAtAddress(ip));

        // Batch the scans to avoid overwhelming the network
        if (scanTasks.length >= 20) {
          await Future.wait(scanTasks);
          scanTasks.clear();
        }
      }

      if (scanTasks.isNotEmpty) {
        await Future.wait(scanTasks);
      }
    } catch (e) {
      debugPrint('Error scanning WiFi network: $e');
    }
  }

  /// Get subnet from IP address (e.g., "192.168.1" from "192.168.1.100")
  String _getSubnet(String ipAddress) {
    final parts = ipAddress.split('.');
    if (parts.length >= 3) {
      return '${parts[0]}.${parts[1]}.${parts[2]}';
    }
    return '192.168.1'; // Fallback
  }

  /// Check if a printer exists at given IP address
  Future<void> _checkPrinterAtAddress(String ipAddress) async {
    // Common printer ports
    const ports = [9100, 515, 631]; // Raw, LPD, IPP

    for (final port in ports) {
      try {
        final socket = await Socket.connect(
          ipAddress,
          port,
          timeout: const Duration(milliseconds: 500),
        );

        // If connection succeeds, likely a printer
        socket.destroy();

        final printer = DiscoveredPrinter(
          name: 'Network Printer',
          address: '$ipAddress:$port',
          type: PrinterType.wifi,
          isAvailable: true,
        );

        _discoveredPrinters.add(printer);
        _printersController.add(_discoveredPrinters.toList());

        break; // Found printer on this IP, no need to check other ports
      } catch (e) {
        // Connection failed, no printer at this address:port
      }
    }
  }

  /// Stop scanning
  Future<void> stopScanning() async {
    _isScanning = false;
    await FlutterBluePlus.stopScan();
    _bluetoothScanSubscription?.cancel();
  }

  /// Get current list of discovered printers
  List<DiscoveredPrinter> getCurrentPrinters() {
    return _discoveredPrinters.toList();
  }

  /// Clear discovered printers
  void clearPrinters() {
    _discoveredPrinters.clear();
    _printersController.add([]);
  }

  /// Dispose resources
  void dispose() {
    _bluetoothScanSubscription?.cancel();
    _printersController.close();
  }
}

