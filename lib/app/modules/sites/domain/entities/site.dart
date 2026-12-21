class Site {
  const Site({
    required this.id,
    required this.workspaceId,
    required this.siteCode,
    required this.name,
    required this.farmNumber,
    required this.farmTypes,
    required this.area,
    required this.areaUnit,
    required this.ownership,
    required this.status,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.notes,
    required this.coverPhotoPath,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });

  final String id;
  final String workspaceId;
  final String siteCode;
  final String name;
  final String? farmNumber;
  final List<String> farmTypes;
  final double area;
  final String areaUnit;
  final String ownership;
  final String status;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? notes;
  final String? coverPhotoPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
}
