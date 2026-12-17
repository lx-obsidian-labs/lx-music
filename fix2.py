path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()
# replace the two garbled strings by locating surrounding markers
text=text.replace("Finding location�?�'","Finding location...'")
# second
import re
m=re.search(r"Current location selected .*? m'", text)
if m:
    text=text[:m.start()] + "Current location selected · accuracy  m'" + text[m.end():]
open(path,'w',encoding='utf-8',newline='\n').write(text)
print('ok', 'Finding location' in text)
