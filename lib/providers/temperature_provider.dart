// lib/providers/temperature_provider.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../utils/temperature_utils.dart';

class TemperatureLog {
  final String id;
  final String deviceId;
  final String facilityId;
  final String vendorId;
  final DateTime timestamp;
  final double temperature;
  final TemperatureZone zone;
  final bool isWithinThreshold;
  final double minThreshold;
  final double maxThreshold;
  
  TemperatureLog({
    required this.id,
    required this.deviceId,
    required this.facilityId,
    required this.vendorId,
    required this.timestamp,
    required this.temperature,
    required this.zone,
    required this.minThreshold,
    required this.maxThreshold,
    required this.isWithinThreshold,
  });
  
  factory TemperatureLog.fromMap(Map<String, dynamic> map) {
    return TemperatureLog(
      id: map['_id'] ?? map['id'],
      deviceId: map['deviceId'],
      facilityId: map['facilityId'],
      vendorId: map['vendorId'],
      timestamp: DateTime.parse(map['timestamp']),
      temperature: (map['temperature'] as num).toDouble(),
      zone: TemperatureZoneExtension.fromString(map['zone']),
      minThreshold: (map['minThreshold'] as num).toDouble(),
      maxThreshold: (map['maxThreshold'] as num).toDouble(),
      isWithinThreshold: map['isWithinThreshold'],
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'deviceId': deviceId,
      'facilityId': facilityId,
      'vendorId': vendorId,
      'timestamp': timestamp.toIso8601String(),
      'temperature': temperature,
      'zone': zone.name,
      'minThreshold': minThreshold,
      'maxThreshold': maxThreshold,
      'isWithinThreshold': isWithinThreshold,
    };
  }
}

class TemperatureAlertConfig {
  final int delayMinutes;
  final int maxAlerts;
  final bool emailNotification;
  final bool pushNotification;
  final bool smsNotification;
  
  TemperatureAlertConfig({
    this.delayMinutes = 5,
    this.maxAlerts = 3,
    this.emailNotification = true,
    this.pushNotification = true,
    this.smsNotification = false,
  });
}

class TemperatureAlert {
  final String id;
  final TemperatureLog log;
  final DateTime detectedAt;
  final bool isAcknowledged;
  final DateTime? acknowledgedAt;
  final String? acknowledgedBy;
  final String? notes;
  
  TemperatureAlert({
    required this.id,
    required this.log,
    required this.detectedAt,
    this.isAcknowledged = false,
    this.acknowledgedAt,
    this.acknowledgedBy,
    this.notes,
  });
}

class FacilityStats {
  final String facilityId;
  final String name;
  final Map<TemperatureZone, double> currentTemperatures;
  final Map<TemperatureZone, double> capacityUsage;
  final List<TemperatureAlert> activeAlerts;
  
  FacilityStats({
    required this.facilityId,
    required this.name,
    required this.currentTemperatures,
    required this.capacityUsage,
    required this.activeAlerts,
  });
}

class TemperatureProvider with ChangeNotifier {
  List<TemperatureLog> _logs = [];
  List<TemperatureAlert> _alerts = [];
  Map<String, FacilityStats> _facilityStats = {};
  
  TemperatureAlertConfig alertConfig = TemperatureAlertConfig();
  
  List<TemperatureLog> get logs => _logs;
  List<TemperatureAlert> get alerts => _alerts;
  List<TemperatureAlert> get pendingAlerts => 
      _alerts.where((alert) => !alert.isAcknowledged).toList();
  Map<String, FacilityStats> get facilityStats => _facilityStats;
  bool get hasActiveAlerts => pendingAlerts.isNotEmpty;
  
  Future<void> fetchTemperatureLogs(String vendorId) async {
    try {
      final facilitiesResponse = await ApiService.getVendorFacilities();
      
      if (facilitiesResponse['success'] == true) {
        final List<dynamic> facilities = facilitiesResponse['data'];
        List<TemperatureLog> allLogs = [];
        List<TemperatureAlert> allAlerts = [];
        
        for (var facility in facilities) {
          final logsResponse = await ApiService.getTemperatureLogs(facility['_id']);
          if (logsResponse['success'] == true) {
            final List<dynamic> logsData = logsResponse['data'];
            final logs = logsData.map((json) => TemperatureLog.fromMap(json)).toList();
            allLogs.addAll(logs);
          }
          
          final alertsResponse = await ApiService.getActiveAlerts(facility['_id']);
          if (alertsResponse['success'] == true) {
            // final List<dynamic> alertsData = alertsResponse['data'];
            // Process alerts...
          }
        }
        
        _logs = allLogs;
        _alerts = allAlerts;
        _generateFacilityStats(vendorId);
      }
    } catch (e) {
      print('Error fetching temperature logs: $e');
      _generateDemoData(vendorId);
    }
    notifyListeners();
  }

  void _generateDemoData(String vendorId) {
    final now = DateTime.now();
    final random = Random();
    final zones = TemperatureZone.values;
    final List<TemperatureLog> demoLogs = [];

    for (int hour = 0; hour < 24; hour++) {
      for (final zone in zones) {
        final timestamp = now.subtract(Duration(hours: hour, minutes: random.nextInt(60)));
        final expectedRange = _getExpectedRangeForZone(zone);
        final minThreshold = expectedRange.min;
        final maxThreshold = expectedRange.max;
        
        final isWithinRange = random.nextDouble() > 0.1;
        
        double temperature;
        if (isWithinRange) {
          temperature = minThreshold + random.nextDouble() * (maxThreshold - minThreshold);
        } else {
          final isAboveRange = random.nextBool();
          if (isAboveRange) {
            temperature = maxThreshold + random.nextDouble() * 3;
          } else {
            temperature = minThreshold - random.nextDouble() * 3;
          }
        }
        
        final log = TemperatureLog(
          id: 'log-${timestamp.millisecondsSinceEpoch}-${zone.toString()}',
          deviceId: 'device-${zone.toString()}-${random.nextInt(3) + 1}',
          facilityId: 'facility-${random.nextInt(2) + 1}',
          vendorId: vendorId,
          timestamp: timestamp,
          temperature: double.parse(temperature.toStringAsFixed(1)),
          zone: zone,
          minThreshold: minThreshold,
          maxThreshold: maxThreshold,
          isWithinThreshold: isWithinRange,
        );
        
        demoLogs.add(log);
        
        if (!isWithinRange && hour < 6) {
          final alert = TemperatureAlert(
            id: 'alert-${timestamp.millisecondsSinceEpoch}',
            log: log,
            detectedAt: timestamp,
            isAcknowledged: hour > 2,
            acknowledgedAt: hour > 2 ? timestamp.add(const Duration(minutes: 15)) : null,
            acknowledgedBy: hour > 2 ? 'staff-member-1' : null,
            notes: hour > 2 ? 'Temperature anomaly acknowledged and addressed' : null,
          );
          _alerts.add(alert);
        }
      }
    }
    _logs = demoLogs;
    notifyListeners();
  }
  
  void _generateFacilityStats(String vendorId) {
    final Map<String, FacilityStats> stats = {};
    final facilityIds = _logs.map((log) => log.facilityId).toSet().toList();
    
    for (final facilityId in facilityIds) {
      final facilityLogs = _logs.where((log) => log.facilityId == facilityId).toList();
      final facilityAlerts = _alerts.where(
        (alert) => alert.log.facilityId == facilityId && !alert.isAcknowledged
      ).toList();
      
      final currentTemperatures = <TemperatureZone, double>{};
      final capacityUsage = <TemperatureZone, double>{};
      
      for (final zone in TemperatureZone.values) {
        final zoneLogs = facilityLogs.where((log) => log.zone == zone).toList();
        if (zoneLogs.isNotEmpty) {
          zoneLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          currentTemperatures[zone] = zoneLogs.first.temperature;
          capacityUsage[zone] = 0.3 + Random().nextDouble() * 0.6;
        }
      }
      
      stats[facilityId] = FacilityStats(
        facilityId: facilityId,
        name: 'Facility ${facilityId.split('-').last}',
        currentTemperatures: currentTemperatures,
        capacityUsage: capacityUsage,
        activeAlerts: facilityAlerts,
      );
    }
    _facilityStats = stats;
  }
  
  ({double min, double max}) _getExpectedRangeForZone(TemperatureZone zone) {
    switch (zone) {
      case TemperatureZone.frozen: return (min: -25.0, max: -18.0);
      case TemperatureZone.chilled: return (min: 0.0, max: 4.0);
      case TemperatureZone.cool: return (min: 4.0, max: 10.0);
      case TemperatureZone.ambient: return (min: 15.0, max: 25.0);
    }
  }
  
  Future<void> acknowledgeAlert(String alertId, String userId, String? notes) async {
    final index = _alerts.indexWhere((alert) => alert.id == alertId);
    if (index != -1) {
      final alert = _alerts[index];
      _alerts[index] = TemperatureAlert(
        id: alert.id,
        log: alert.log,
        detectedAt: alert.detectedAt,
        isAcknowledged: true,
        acknowledgedAt: DateTime.now(),
        acknowledgedBy: userId,
        notes: notes,
      );
      notifyListeners();
    }
  }
  
  List<TemperatureLog> getLogsForFacilityAndZone(
    String facilityId,
    TemperatureZone zone,
    {DateTime? startDate, DateTime? endDate}
  ) {
    return _logs.where((log) {
      final matchesFacility = log.facilityId == facilityId;
      final matchesZone = log.zone == zone;
      final matchesDateRange = (startDate == null || log.timestamp.isAfter(startDate)) &&
                               (endDate == null || log.timestamp.isBefore(endDate));
      return matchesFacility && matchesZone && matchesDateRange;
    }).toList();
  }
  
  double? getCurrentTemperature(String facilityId, TemperatureZone zone) {
    return _facilityStats[facilityId]?.currentTemperatures[zone];
  }
  
  double getCapacityUsage(String facilityId, TemperatureZone zone) {
    return _facilityStats[facilityId]?.capacityUsage[zone] ?? 0.0;
  }
}