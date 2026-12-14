import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:company_finance/screens/dashboard.dart';
import 'package:company_finance/screens/employee_list.dart';
import 'package:company_finance/screens/transaction_list.dart';
import 'package:company_finance/screens/admin_panel.dart';

void main() {
  runApp(const CompanyApp());
}

class CompanyApp extends StatelessWidget {
  const CompanyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة الشركة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1F2937),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('en')],
      locale: const Locale('ar'),
      home: const MainNavigation(),
      routes: {
        '/admin': (context) => const AdminPanel(),
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const EmployeeListScreen(),
    const TransactionListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة الأرباح والرواتب'),
          actions: [
            IconButton(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              tooltip: 'لوحة المؤسس',
              onPressed: () => Navigator.pushNamed(context, '/admin'),
            ),
          ],
        ),
        body: _screens[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard),
              label: 'لوحة التحكم',
            ),
            NavigationDestination(
              icon: Icon(Icons.people),
              label: 'الموظفون',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long),
              label: 'المعاملات',
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            if (_selectedIndex == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmployeeFormScreen()),
              );
            } else if (_selectedIndex == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
              );
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}