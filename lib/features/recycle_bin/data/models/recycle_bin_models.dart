class RecycleBinItemModel {
  const RecycleBinItemModel({
    required this.type,
    required this.id,
    required this.code,
    required this.name,
    required this.status,
  });

  final String type;
  final int id;
  final String? code;
  final String name, status;

  factory RecycleBinItemModel.fromJson(Object? value) {
    final map = (value as Map).cast<String, dynamic>();
    final data = (map['data'] as Map).cast<String, dynamic>();
    return RecycleBinItemModel(
      type: map['type'] as String,
      id: (data['id'] as num).toInt(),
      code: data['code'] as String?,
      name: data['name'] as String,
      status: data['status'] as String,
    );
  }
}
