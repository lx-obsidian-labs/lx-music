path='passenger_home_view_model.dart'
text=open(path,encoding='utf-8').read()
old = """import 'package:flutter/foundation.dart';
import 'package:v_rides_location/v_rides_location.dart';

class PassengerHomeViewModel extends ChangeNotifier {
  PassengerHomeViewModel(this._locationRepository);

  final DeviceLocationRepository _locationRepository;

  bool isLocating = false;
  String? locationError;
  DeviceLocation? pickupLocation;
  bool canOpenAppSettings = false;
  bool canOpenLocationSettings = false;

  void clearPickupLocation() {
    if (pickupLocation == null && locationError == null) return;
    pickupLocation = null;
    locationError = null;
    canOpenAppSettings = false;
    canOpenLocationSettings = false;
    notifyListeners();
  }

  Future<void> openAppSettings() async {
    await _locationRepository.openAppSettings();
  }

  Future<void> openLocationSettings() async {
    await _locationRepository.openLocationSettings();
  }

  Future<void> useCurrentLocation() async {
    if (isLocating) return;
    isLocating = true;
    locationError = null;
    notifyListeners();

    try {
      pickupLocation = await _locationRepository.getCurrentLocation();
    } on DeviceLocationFailure catch (failure) {
      locationError = failure.userMessage;
      pickupLocation = null;
      canOpenAppSettings = failure.reason == DeviceLocationFailureReason.permissionPermanentlyDenied;
      canOpenLocationSettings = failure.reason == DeviceLocationFailureReason.serviceDisabled;
    } finally {
      isLocating = false;
      notifyListeners();
    }
  }
}
"""
new = """import 'package:flutter/foundation.dart';
import 'package:v_rides_location/v_rides_location.dart';

class JourneyDraft {
  const JourneyDraft({
    required this.pickup,
    required this.destination,
    required this.rideClass,
    required this.createdAt,
    this.usedCurrentLocation = false,
  });

  final String pickup;
  final String destination;
  final String rideClass;
  final DateTime createdAt;
  final bool usedCurrentLocation;
}

class PassengerHomeViewModel extends ChangeNotifier {
  PassengerHomeViewModel(this._locationRepository);

  final DeviceLocationRepository _locationRepository;

  bool isLocating = false;
  String? locationError;
  DeviceLocation? pickupLocation;
  bool canOpenAppSettings = false;
  bool canOpenLocationSettings = false;
  JourneyDraft? lastDraft;

  void clearPickupLocation() {
    if (pickupLocation == null && locationError == null) return;
    pickupLocation = null;
    locationError = null;
    canOpenAppSettings = false;
    canOpenLocationSettings = false;
    notifyListeners();
  }

  void saveDraft({
    required String pickup,
    required String destination,
    required String rideClass,
  }) {
    lastDraft = JourneyDraft(
      pickup: pickup,
      destination: destination,
      rideClass: rideClass,
      createdAt: DateTime.now(),
      usedCurrentLocation: pickupLocation != null,
    );
    notifyListeners();
  }

  Future<void> openAppSettings() async {
    await _locationRepository.openAppSettings();
  }

  Future<void> openLocationSettings() async {
    await _locationRepository.openLocationSettings();
  }

  Future<void> useCurrentLocation() async {
    if (isLocating) return;
    isLocating = true;
    locationError = null;
    notifyListeners();

    try {
      pickupLocation = await _locationRepository.getCurrentLocation();
    } on DeviceLocationFailure catch (failure) {
      locationError = failure.userMessage;
      pickupLocation = null;
      canOpenAppSettings = failure.reason == DeviceLocationFailureReason.permissionPermanentlyDenied;
      canOpenLocationSettings = failure.reason == DeviceLocationFailureReason.serviceDisabled;
    } finally {
      isLocating = false;
      notifyListeners();
    }
  }
}
"""
assert old == text, 'mismatch'
open(path,'w',encoding='utf-8',newline='\n').write(new)
print('ok')
