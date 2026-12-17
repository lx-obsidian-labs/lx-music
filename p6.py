path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()
old = """  void _reviewRoute() {
    if (!_formKey.currentState!.validate()) return;
    final pickup = _pickup.text.trim();
    final destination = _destination.text.trim();"""
new = """  void _reviewRoute() {
    if (!_formKey.currentState!.validate()) return;
    final pickup = _pickup.text.trim();
    final destination = _destination.text.trim();
    if (pickup.toLowerCase() == destination.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pickup and destination must be different.')),
      );
      return;
    }"""
if old not in text:
    print('NOT FOUND'); raise SystemExit(1)
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
