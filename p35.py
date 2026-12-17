path='pushed_passenger_home_view_model.dart'
t=open(path,encoding='utf-8').read()
old = """  void saveDraft({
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
  }"""
new = """  void saveDraft({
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

  void clearDraft() {
    if (lastDraft == null) return;
    lastDraft = null;
    notifyListeners();
  }"""
assert old in t
open('new_passenger_home_view_model.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
