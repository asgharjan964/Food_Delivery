import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'services/store.dart';
import 'screens/screens.dart';
//Hello

const liveMode=bool.fromEnvironment('USE_FIREBASE');
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if(liveMode){await Firebase.initializeApp(options:DefaultFirebaseOptions.currentPlatform);runApp(const FoodRush());}
    else{final prefs=await SharedPreferences.getInstance();runApp(FoodRush(demo:DemoRepository(prefs)));}
  } catch(e){runApp(MaterialApp(home:Scaffold(body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Text('Startup failed: $e\nSee README for Firebase setup.'))))));}
}
class FoodRush extends StatelessWidget {
  final DemoRepository? demo;
  const FoodRush({super.key,this.demo});
  @override
  Widget build(BuildContext context)=>MaterialApp(
    debugShowCheckedModeBanner:false,title:'FoodRush',
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xffc74723),surface:const Color(0xfffffbf5)),scaffoldBackgroundColor:const Color(0xfffffbf5),inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16))),filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(0,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),),
    home:demo!=null?Session(repository:demo!,isDemo:true):StreamBuilder<User?>(stream:AuthService().changes,builder:(context,s){
      if(s.hasError)return Scaffold(body:Center(child:Text('Authentication error: ${s.error}')));
      if(s.connectionState==ConnectionState.waiting)return const Scaffold(body:Center(child:CircularProgressIndicator()));
      final user=s.data;return user==null?const LoginScreen():Session(key:ValueKey(user.uid),repository:FirebaseRepository(user.uid),isDemo:false);
    }),
  );
}
class Session extends StatelessWidget {
  final OrderRepository repository;final bool isDemo;
  const Session({super.key,required this.repository,required this.isDemo});
  @override
  Widget build(BuildContext context)=>MultiProvider(providers:[Provider<OrderRepository>.value(value:repository),ChangeNotifierProvider(create:(_)=>Cart())],child:HomeScreen(isDemo:isDemo));
}
