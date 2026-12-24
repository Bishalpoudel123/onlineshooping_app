import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'firebase_options.dart';
import 'models/cart_cubit.dart';
import 'screens/login.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final user = await FirebaseAuth.instance.authStateChanges().first;
  runApp(
    // BlocProvider le CartCubit lai pura widget tree munibhari available
    // garaidincha — ab tala kunai pani screen bata
    // 'context.read<CartCubit>()' le cart access garna milcha.
    BlocProvider(
      create: (_) => CartCubit(),
      child: MaterialApp(
        title: 'ShopNepal',
        debugShowCheckedModeBanner: false,
        theme:
            ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.red)),
        home: user == null ? const Login() : const MainScreen(),
      ),
    ),
  );
}
