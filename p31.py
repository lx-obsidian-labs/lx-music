import base64
# patch view model
p='pushed_passenger_home_view_model.dart'
t=open(p,encoding='utf-8').read()
old = """  JourneyDraft? lastDraft;

  void saveDraft({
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
  }"""
new = """  JourneyDraft? lastDraft;

  void saveDraft({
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
  }"""
assert old in t
open('new_passenger_home_view_model.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
