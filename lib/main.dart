import 'package:flutter/material.dart';
import 'app.dart';
import 'data/repository_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await vaultRepository.init();
  runApp(const HonoursVaultApp());
}
