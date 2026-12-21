import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../../../database/app_database.dart';
import '../../domain/entities/site.dart';
import '../../domain/repositories/sites_repository.dart';

class DriftSitesRepository implements SitesRepository {
  DriftSitesRepository(this._database);

  final AppDatabase _database;
  static const _uuid = Uuid();

  Future<String> _workspaceId() async {
    final rows = await _database.customSelect(
      'SELECT id FROM workspaces ORDER BY created_at ASC LIMIT 1',
    ).get();
    if (rows.isEmpty) {
      throw StateError('Create a workspace before adding a site.');
    }
    return rows.first.read<String>('id');
  }

  Future<String> _nextSiteCode(String workspaceId) async {
    final rows = await _database.customSelect(
      'SELECT COUNT(*) AS total FROM sites WHERE workspace_id = ?',
      variables: [Variable<String>(workspaceId)],
    ).get();
    final next = rows.first.read<int>('total') + 1;
    return 'KK-SITE-${next.toString().padLeft(6, '0')}';
  }

  Site _map(QueryRow row) => Site(
    id: row.read<String>('id'),
    workspaceId: row.read<String>('workspace_id'),
    siteCode: row.read<String>('site_code'),
    name: row.read<String>('name'),
    farmTypes: (jsonDecode(row.read<String>('farm_types')) as List).cast<String>(),
    area: row.read<double>('area'),
    areaUnit: row.read<String>('area_unit'),
    ownership: row.read<String>('ownership'),
    status: row.read<String>('status'),
    address: row.readNullable<String>('address'),
    latitude: row.readNullable<double>('latitude'),
    longitude: row.readNullable<double>('longitude'),
    notes: row.readNullable<String>('notes'),
    coverPhotoPath: row.readNullable<String>('cover_photo_path'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at') * 1000),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at') * 1000),
    syncStatus: row.read<String>('sync_status'),
  );

  @override
  Future<List<Site>> getSites() async {
    final rows = await _database.customSelect(
      'SELECT * FROM sites WHERE deleted_at IS NULL ORDER BY created_at DESC',
    ).get();
    return rows.map(_map).toList(growable: false);
  }

  @override
  Future<Site> createSite(SiteDraft draft) async {
    final workspaceId = await _workspaceId();
    final id = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final siteCode = await _nextSiteCode(workspaceId);

    await _database.customStatement(
      '''INSERT INTO sites
      (id, workspace_id, site_code, name, farm_types, area, area_unit,
       ownership, status, address, latitude, longitude, notes,
       cover_photo_path, created_at, updated_at, sync_status, version)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Active', ?, ?, ?, ?, ?, ?, ?, 'Pending', 1)''',
      [
        Variable<String>(id), Variable<String>(workspaceId),
        Variable<String>(siteCode), Variable<String>(draft.name),
        Variable<String>(jsonEncode(draft.farmTypes)),
        Variable<double>(draft.area), Variable<String>(draft.areaUnit),
        Variable<String>(draft.ownership), Variable<String?>(draft.address),
        Variable<double?>(draft.latitude), Variable<double?>(draft.longitude),
        Variable<String?>(draft.notes), Variable<String?>(draft.coverPhotoPath),
        Variable<int>(now), Variable<int>(now),
      ],
    );
    final rows = await _database.customSelect(
      'SELECT * FROM sites WHERE id = ?',
      variables: [Variable<String>(id)],
    ).get();
    return _map(rows.single);
  }

  @override
  Future<Site> updateSite(String id, SiteDraft draft) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await _database.customStatement(
      '''UPDATE sites SET name = ?, farm_types = ?, area = ?, area_unit = ?,
       ownership = ?, address = ?, latitude = ?, longitude = ?, notes = ?,
       cover_photo_path = ?, updated_at = ?, sync_status = 'Pending',
       version = version + 1 WHERE id = ? AND deleted_at IS NULL''',
      [
        Variable<String>(draft.name), Variable<String>(jsonEncode(draft.farmTypes)),
        Variable<double>(draft.area), Variable<String>(draft.areaUnit),
        Variable<String>(draft.ownership), Variable<String?>(draft.address),
        Variable<double?>(draft.latitude), Variable<double?>(draft.longitude),
        Variable<String?>(draft.notes), Variable<String?>(draft.coverPhotoPath),
        Variable<int>(now), Variable<String>(id),
      ],
    );
    final rows = await _database.customSelect(
      'SELECT * FROM sites WHERE id = ?',
      variables: [Variable<String>(id)],
    ).get();
    if (rows.isEmpty) throw StateError('Site not found.');
    return _map(rows.single);
  }
}
