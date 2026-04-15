import 'package:flutter/material.dart';
import '../features/auth/presentation/login_page.dart';

class CrmApp extends StatelessWidget {
  const CrmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRM Project',
      debugShowCheckedModeBanner: false,
      routes: {'/': (context) => const LoginPage()},
      initialRoute: '/',
    );
  }
}
