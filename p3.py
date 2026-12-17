path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()

old = """  void _reviewRoute() {
    if (!_formKey.currentState!.validate()) return;
    final pickup = _pickup.text.trim();
    final destination = _destination.text.trim();
    _viewModel.saveDraft(
      pickup: pickup,
      destination: destination,
      rideClass: _rideClass,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FareQuoteScreen(
          pickup: pickup,
          destination: destination,
          rideClass: _rideClass,
          pickupLocation: _viewModel.pickupLocation,
        ),
      ),
    );
  }"""
new = """  void _reviewRoute() {
    if (!_formKey.currentState!.validate()) return;
    final pickup = _pickup.text.trim();
    final destination = _destination.text.trim();
    _viewModel.saveDraft(
      pickup: pickup,
      destination: destination,
      rideClass: _rideClass,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FareQuoteScreen(
          pickup: pickup,
          destination: destination,
          rideClass: _rideClass,
          pickupLocation: _viewModel.pickupLocation,
        ),
      ),
    );
  }

  void _reviewRouteFromDraft() {
    final draft = _viewModel.lastDraft;
    if (draft == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FareQuoteScreen(
          pickup: draft.pickup,
          destination: draft.destination,
          rideClass: draft.rideClass,
          pickupLocation: draft.usedCurrentLocation ? _viewModel.pickupLocation : null,
        ),
      ),
    );
  }

  void _swapLocations() {
    final pickupText = _pickup.text;
    _pickup.text = _destination.text;
    _destination.text = pickupText;
    _viewModel.clearPickupLocation();
    setState(() {});
  }"""
if old not in text:
    print('NOT FOUND')
    raise SystemExit(1)
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
