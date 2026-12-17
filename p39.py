path='pushed_passenger_home_screen.dart'
t=open(path,encoding='utf-8').read()

old = """  Widget _activityRow(IconData icon, Color color, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );

  Widget _accountTile(IconData icon, String title, String subtitle) {"""
new = """  Widget _activityRow(IconData icon, Color color, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );

  Widget _chip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: VRideColors.surface,
          borderRadius: BorderRadius.circular(VRideRadii.pill),
          border: Border.all(color: VRideColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: VRideColors.cyanGlow),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );

  Widget _accountTile(IconData icon, String title, String subtitle) {"""
if old not in t:
    print('NOT FOUND')
    raise SystemExit(1)
open('new_passenger_home_screen.dart','w',encoding='utf-8',newline='\n').write(t.replace(old,new))
print('ok')
