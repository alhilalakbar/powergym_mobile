class PrinterConfig {
  const PrinterConfig({
    required this.name,
    required this.address,
    this.paperWidthMm = 58,
  });
  final String name;
  final String address;
  final int paperWidthMm;

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'type': 'classic',
    'paperWidthMm': paperWidthMm,
  };

  factory PrinterConfig.fromJson(Map<String, dynamic> json) => PrinterConfig(
    name: json['name'] as String? ?? json['address'] as String,
    address: json['address'] as String,
    paperWidthMm: json['paperWidthMm'] as int? ?? 58,
  );
  factory PrinterConfig.fromDevice(
    BluetoothDeviceModel d, {
    int paperWidthMm = 58,
  }) => PrinterConfig(
    name: d.name,
    address: d.address,
    paperWidthMm: paperWidthMm,
  );
}

class BluetoothDeviceModel {
  const BluetoothDeviceModel({
    required this.name,
    required this.address,
    this.isPaired = false,
  });
  final String name;
  final String address;
  final bool isPaired;
}
