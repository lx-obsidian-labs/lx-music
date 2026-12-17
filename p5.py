path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()
old = """  Widget _accountTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VRideColors.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: VRideColors.cyanGlow),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: VRideColors.muted, fontSize: 11)),
        trailing: const Icon(Icons.chevron_right_rounded, color: VRideColors.muted),
      ),
    );
  }
}"""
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

  Widget _accountTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: VRideColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VRideColors.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: VRideColors.cyanGlow),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(color: VRideColors.muted, fontSize: 11)),
        trailing: const Icon(Icons.chevron_right_rounded, color: VRideColors.muted),
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(' is not connected yet.')),
        ),
      ),
    );
  }
}"""
assert old in text
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
