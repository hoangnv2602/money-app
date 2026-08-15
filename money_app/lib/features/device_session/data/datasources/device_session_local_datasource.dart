import 'dart:convert';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/device_session.dart';

part 'device_session_local_datasource.g.dart';

/// Local data source for device sessions using Drift
@DriftAccessor(tables: [DeviceSessionsTable])
class DeviceSessionLocalDataSource extends DatabaseAccessor<AppDatabase>
    with _$DeviceSessionLocalDataSourceMixin {
  DeviceSessionLocalDataSource(super.db);

  /// Get all active sessions for a user
  Future<List<DeviceSession>> getActiveSessions(String userId) async {
    final results = await (select(deviceSessionsTable)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.lastActiveAt)]))
        .get();
    return results.map(_mapToEntity).toList();
  }

  /// Get current device session
  Future<DeviceSession?> getCurrentSession(String userId, String currentDeviceId) async {
    final results = await (select(deviceSessionsTable)
          ..where((tbl) =>
              tbl.userId.equals(userId) &
              tbl.deviceId.equals(currentDeviceId))
          ..limit(1))
        .getSingleOrNull();
    return results != null ? _mapToEntity(results) : null;
  }

  /// Get session by ID
  Future<DeviceSession?> getSession(String sessionId) async {
    final results = await (select(deviceSessionsTable)
          ..where((tbl) => tbl.id.equals(sessionId))
          ..limit(1))
        .get();
    return results.isNotEmpty ? _mapToEntity(results.first) : null;
  }

  /// Insert or update a session
  Future<void> upsertSession(DeviceSession session) async {
    await into(deviceSessionsTable).insertOnConflictUpdate(
      DeviceSessionsTableCompanion.insert(
        id: session.id,
        deviceId: session.deviceId,
        userId: session.userId,
        deviceName: session.deviceName,
        platform: session.platform,
        appVersion: Value(session.appVersion),
        pushToken: Value(session.pushToken),
        createdAt: session.createdAt,
        lastActiveAt: session.lastActiveAt,
        isActive: Value(session.isActive),
        location: Value(session.location),
        ipAddress: Value(session.ipAddress),
      ),
    );
  }

  /// Update session activity
  Future<void> updateActivity(String sessionId) async {
    await (update(deviceSessionsTable)..where((tbl) => tbl.id.equals(sessionId)))
        .write(DeviceSessionsTableCompanion(
      lastActiveAt: Value(DateTime.now()),
    ));
  }

  /// Update push token
  Future<void> updatePushToken(String sessionId, String pushToken) async {
    await (update(deviceSessionsTable)..where((tbl) => tbl.id.equals(sessionId)))
        .write(DeviceSessionsTableCompanion(
      pushToken: Value(pushToken),
      lastActiveAt: Value(DateTime.now()),
    ));
  }

  /// Mark session as inactive (revoked)
  Future<void> revokeSession(String sessionId) async {
    await (update(deviceSessionsTable)..where((tbl) => tbl.id.equals(sessionId)))
        .write(const DeviceSessionsTableCompanion(
      isActive: Value(false),
    ));
  }

  /// Revoke all sessions except current device
  Future<void> revokeAllExcept(String userId, String currentDeviceId) async {
    await (update(deviceSessionsTable)
          ..where((tbl) =>
              tbl.userId.equals(userId) &
              tbl.deviceId.equals(currentDeviceId) &
              tbl.isActive.equals(true)))
        .write(const DeviceSessionsTableCompanion(
      isActive: Value(false),
    ));
  }

  /// Delete a session
  Future<void> deleteSession(String sessionId) async {
    await (delete(deviceSessionsTable)..where((tbl) => tbl.id.equals(sessionId)))
        .go();
  }

  /// Delete all sessions for a user
  Future<void> deleteAllForUser(String userId) async {
    await (delete(deviceSessionsTable)..where((tbl) => tbl.userId.equals(userId)))
        .go();
  }

  /// Get current device ID from secure storage
  Future<String> getCurrentDeviceId();

  /// Watch sessions for a user
  Stream<List<DeviceSession>> watchSessions(String userId) {
    return (select(deviceSessionsTable)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.lastActiveAt)]))
        .watch()
        .map((rows) => rows.map(_mapToEntity).toList());
  }

  /// Check if device is registered
  Future<bool> isDeviceRegistered(String deviceId) async {
    final results = await (select(deviceSessionsTable)
          ..where((tbl) => tbl.deviceId.equals(deviceId))
          ..limit(1))
        .get();
    return results.isNotEmpty;
  }

  DeviceSession _mapToEntity(DeviceSessionsTableData data) {
    return DeviceSession(
      id: data.id,
      deviceId: data.deviceId,
      userId: data.userId,
      deviceName: data.deviceName,
      platform: data.platform,
      appVersion: data.appVersion,
      pushToken: data.pushToken,
      createdAt: data.createdAt,
      lastActiveAt: data.lastActiveAt,
      isActive: data.isActive,
      location: data.location,
      ipAddress: data.ipAddress,
    );
  }
}