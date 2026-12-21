import '../entities/site.dart';

class SiteDraft {
  const SiteDraft({
    required this.name,
    this.farmNumber,
    required this.farmTypes,
    required this.area,
    required this.areaUnit,
    required this.ownership,
    this.address,
    this.latitude,
    this.longitude,
    this.notes,
    this.coverPhotoPath,
  });

  final String name;
  final String? farmNumber;
  final List<String> farmTypes;
  final double area;
  final String areaUnit;
  final String ownership;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? notes;
  final String? coverPhotoPath;
}

abstract class SitesRepository {
  Future<List<Site>> getSites();
  Future<Site> createSite(SiteDraft draft);
  Future<Site> updateSite(String id, SiteDraft draft);
}
