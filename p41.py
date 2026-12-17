path='new_passenger_home_screen.dart'
t=open(path,encoding='utf-8').read()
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
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(' is not connected yet.')),
        ),
      ),
    );
  }"""
if old in t:
    open(path,'w',encoding='utf-8',newline='\n').write(t)
    print('already')
else:
    # try to find and replace
    old2 = """  Widget _accountTile(IconData icon, String title, String subtitle) {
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
  }"""
    new2 = old
    if old2 not in t:
        print('NOT FOUND')
        # show
        idx=t.find('Widget _accountTile')
        print(repr(t[idx:idx+400]))
    else:
        open(path,'w',encoding='utf-8',newline='\n').write(t.replace(old2,new2))
        print('ok')
