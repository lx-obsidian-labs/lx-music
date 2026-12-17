path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()
old = """  void _reviewRoute() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FareQuoteScreen(
          pickup: _pickup.text.trim(),
          destination: _destination.text.trim(),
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
  }"""
assert old in text
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
