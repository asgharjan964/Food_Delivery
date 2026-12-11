import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

abstract class OrderRepository {
  Stream<List<Restaurant>> restaurants();
  Stream<List<FoodOrder>> orders();
  Future<String> place(String name,String phone,String address,List<CartLine> lines,int fee);
}
class FirebaseRepository implements OrderRepository {
  final String uid;
  FirebaseRepository(this.uid);
  final _db=FirebaseFirestore.instance;
  @override
  Stream<List<Restaurant>> restaurants()=>_db.collection('restaurants').snapshots().map((s)=>s.docs.map((d)=>Restaurant.fromMap(d.id,d.data())).toList());
  @override
  Stream<List<FoodOrder>> orders()=>_db.collection('users').doc(uid).collection('orders').orderBy('createdAt',descending:true).snapshots().map((s)=>s.docs.map((d)=>FoodOrder.fromMap(d.id,d.data())).toList());
  @override
  Future<String> place(String name,String phone,String address,List<CartLine> lines,int fee) async {
    final doc=_db.collection('users').doc(uid).collection('orders').doc();
    final order=FoodOrder(id:doc.id,customer:name,phone:phone,address:address,status:'Placed',createdAt:DateTime.now().toUtc(),lines:lines,deliveryFee:fee);
    await doc.set(order.toMap());
    return doc.id;
  }
}
class DemoRepository implements OrderRepository {
  final SharedPreferences prefs;
  DemoRepository(this.prefs);
  List<FoodOrder> _read()=> (prefs.getStringList('orders_v1')??[]).map((s){final m=jsonDecode(s) as Map<String,dynamic>;return FoodOrder.fromMap(m['id'] as String,m);}).toList();
  @override
  Stream<List<Restaurant>> restaurants()=>Stream.value(sampleRestaurants);
  @override
  Stream<List<FoodOrder>> orders() async* {
    // Demo status is simulated by elapsed time; saved orders survive restarts.
    while(true){
      yield _read().map((o){final step=(DateTime.now().toUtc().difference(o.createdAt).inSeconds~/20).clamp(0,3).toInt();return FoodOrder(id:o.id,customer:o.customer,phone:o.phone,address:o.address,status:orderStatuses[step],createdAt:o.createdAt,lines:o.lines,deliveryFee:o.deliveryFee);}).toList();
      await Future<void>.delayed(const Duration(seconds:1));
    }
  }
  @override
  Future<String> place(String name,String phone,String address,List<CartLine> lines,int fee) async {
    final id=DateTime.now().microsecondsSinceEpoch.toString();
    final o=FoodOrder(id:id,customer:name,phone:phone,address:address,status:'Placed',createdAt:DateTime.now().toUtc(),lines:lines,deliveryFee:fee);
    final records=prefs.getStringList('orders_v1')??[];
    if(!await prefs.setStringList('orders_v1',[jsonEncode({'id':id,...o.toMap()}),...records])){throw StateError('Could not save order');}
    return id;
  }
}
class Cart extends ChangeNotifier {
  final Map<String,CartLine> _items={};
  List<CartLine> get lines=>List.unmodifiable(_items.values);
  int get count=>lines.fold(0,(s,e)=>s+e.quantity);
  int get subtotal=>lines.fold(0,(s,e)=>s+e.total);
  int get delivery=>lines.isEmpty?0:80;
  int get total=>subtotal+delivery;
  String? get restaurantId=>lines.isEmpty?null:lines.first.restaurantId;
  void add(Restaurant r,Food f){
    if(restaurantId!=null&&restaurantId!=r.id){throw StateError('Only one restaurant per order');}
    final key='${r.id}/${f.id}';
    final q=(_items[key]?.quantity??0)+1;
    if(q>20)return;
    _items[key]=CartLine(f,r.id,r.name,q);notifyListeners();
  }
  void change(String key,int delta){final l=_items[key];if(l==null)return;final q=l.quantity+delta;if(q<=0){_items.remove(key);}else if(q<=20){_items[key]=l.withQuantity(q);}notifyListeners();}
  void clear(){_items.clear();notifyListeners();}
}
class AuthService {
  Stream<User?> get changes=>FirebaseAuth.instance.authStateChanges();
  Future<void> signIn(String email,String password) async {await FirebaseAuth.instance.signInWithEmailAndPassword(email:email,password:password);}
  Future<void> register(String email,String password) async {await FirebaseAuth.instance.createUserWithEmailAndPassword(email:email,password:password);}
  Future<void> signOut()=>FirebaseAuth.instance.signOut();
}
