import 'package:ewire_machine_test/ewire_app.dart';
import 'package:ewire_machine_test/src/core/services/locator.dart';
import 'package:ewire_machine_test/src/core/services/hive_service.dart';
import 'package:flutter/material.dart';

// Entry point
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // service locator setup
  setupLocator();
  
  // Initialize Hive database
  await locator<HiveService>().init();
  
  runApp(const EwireApp());
}
