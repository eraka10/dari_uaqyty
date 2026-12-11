import 'package:firebase_core/firebase_core.dart'; // Firebase
import 'package:flutter/material.dart'; // Flutter интерфейсі
import 'firebase_options.dart'; // flutterfire configure жасайтын файл
import 'screens/auth_gate.dart'; // Кіру / басты экран
import 'theme/app_theme.dart'; // Қосымша темасы

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase-ті іске қосу (Authentication + Cloud Firestore)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dari Uaqyty',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const AuthGate(),
    );
  }
}
