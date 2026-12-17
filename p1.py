path='passenger_home_screen.dart'
text=open(path,encoding='utf-8').read()
old = """import 'package:material_ui/material_ui.dart';
import 'package:v_rides_design/v_rides_design.dart';
import 'package:v_rides_location/v_rides_location.dart';"""
new = """import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:v_rides_design/v_rides_design.dart';
import 'package:v_rides_location/v_rides_location.dart';"""
assert old in text
open(path,'w',encoding='utf-8',newline='\n').write(text.replace(old,new))
print('ok')
