import 'package:flutter_test/flutter_test.dart';
import 'package:foodrush/models/models.dart';
import 'package:foodrush/services/store.dart';
void main(){
  test('Cart totals and quantities',(){
    final cart=Cart();final r=sampleRestaurants.first;final food=r.menu.first;
    cart.add(r,food);cart.add(r,food);
    expect(cart.count,2);expect(cart.subtotal,1300);expect(cart.total,1380);
    cart.change(cart.lines.first.key,-1);expect(cart.total,730);
    cart.change(cart.lines.first.key,-1);expect(cart.total,0);
    cart.dispose();
  });
  test('Different restaurants cannot mix',(){
    final cart=Cart();cart.add(sampleRestaurants[0],sampleRestaurants[0].menu[0]);
    expect(()=>cart.add(sampleRestaurants[1],sampleRestaurants[1].menu[0]),throwsStateError);
    cart.clear();expect(cart.count,0);cart.dispose();
  });
  test('Order serialization',(){
    final r=sampleRestaurants.first;
    final o=FoodOrder(id:'1',customer:'Demo',phone:'03000000000',address:'Example street',status:'Placed',createdAt:DateTime.utc(2026),lines:[CartLine(r.menu.first,r.id,r.name,2)],deliveryFee:80);
    final copy=FoodOrder.fromMap(o.id,o.toMap());expect(copy.total,1380);expect(copy.status,'Placed');expect(copy.lines.first.food.name,r.menu.first.name);
  });
}
