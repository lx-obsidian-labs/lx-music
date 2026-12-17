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
      savedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void clearPickupLocation() {"""
new = """  void saveDraft({
    required String pickup,
    required String destination,
    required String rideClass,
  }) {
    lastDraft = JourneyDraft(
      pickup: pickup,
      destination: destination,
      rideClass: rideClass,
      savedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void clearDraft() {
    if (lastDraft == null) return;
    lastDraft = null;
    notifyListeners();
  }

  void clearPickupLocation() {"""
if old not in t:
    print('NOT FOUND')
    # debug
    idx=t.find('saveDraft')
    print(repr(t[idx:idx+300]))
    raise SystemExit(1)
open('new_passenger_home_view_model.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
