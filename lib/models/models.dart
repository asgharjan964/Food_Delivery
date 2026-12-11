class Food {
  final String id, name, description, emoji;
  final int price;
  const Food(this.id, this.name, this.description, this.emoji, this.price);
  factory Food.fromMap(Map<String, dynamic> m) => Food(m['id'] as String,
    m['name'] as String, m['description'] as String, m['emoji'] as String,
    (m['price'] as num).toInt());
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'description': description,
    'emoji': emoji, 'price': price};
}

class Restaurant {
  final String id, name, cuisine, emoji, eta;
  final double rating;
  final List<Food> menu;
  const Restaurant(this.id, this.name, this.cuisine, this.emoji, this.eta, this.rating, this.menu);
  factory Restaurant.fromMap(String id, Map<String, dynamic> m) => Restaurant(id,
    m['name'] as String, m['cuisine'] as String, m['emoji'] as String, m['eta'] as String,
    (m['rating'] as num).toDouble(), (m['menu'] as List).map((e) => Food.fromMap(Map<String,dynamic>.from(e as Map))).toList());
  Map<String,dynamic> toMap() => {'name':name,'cuisine':cuisine,'emoji':emoji,'eta':eta,'rating':rating,'menu':menu.map((e)=>e.toMap()).toList()};
}

const sampleRestaurants = [
  Restaurant('burger','Burger District','Burgers','🍔','25–35 min',4.8,[
    Food('classic','Classic Beef Burger','Juicy grilled beef, lettuce, cheese and house sauce.','🍔',650),
    Food('zinger','Crispy Zinger','Crispy chicken fillet with creamy mayo and lettuce.','🍔',590),
    Food('fries','Loaded Fries','Golden fries with cheese and spicy sauce.','🍟',350),
  ]),
  Restaurant('pizza','The Pizza Oven','Pizza','🍕','30–40 min',4.7,[
    Food('fajita','Chicken Fajita Pizza','Medium pizza with chicken, peppers and mozzarella.','🍕',1200),
    Food('tikka','Chicken Tikka Pizza','Medium pizza with spicy tikka and melted cheese.','🍕',1250),
    Food('bread','Garlic Bread','Toasted bread with garlic butter.','🥖',320),
  ]),
  Restaurant('desi','Desi Kitchen','Desi','🍛','20–35 min',4.9,[
    Food('biryani','Chicken Biryani','Aromatic basmati rice and tender spiced chicken.','🍛',380),
    Food('karahi','Chicken Karahi','Half portion cooked with tomatoes and spices.','🍲',1100),
    Food('naan','Butter Naan','Fresh tandoor-baked bread.','🫓',90),
  ]),
  Restaurant('sweet','Sweet Spot','Desserts','🍩','15–25 min',4.6,[
    Food('brownie','Chocolate Brownie','Rich chocolate brownie with a soft centre.','🍫',320),
    Food('shake','Oreo Shake','Chilled milkshake with crushed cookies.','🥤',450),
    Food('donut','Glazed Donut','Fresh fluffy donut with sugar glaze.','🍩',220),
  ]),
];

class CartLine {
  final Food food;
  final String restaurantId, restaurantName;
  final int quantity;
  const CartLine(this.food, this.restaurantId, this.restaurantName, this.quantity);
  String get key => '$restaurantId/${food.id}';
  int get total => food.price * quantity;
  CartLine withQuantity(int q) => CartLine(food,restaurantId,restaurantName,q);
  Map<String,dynamic> toMap() => {'food':food.toMap(),'restaurantId':restaurantId,'restaurantName':restaurantName,'quantity':quantity};
  factory CartLine.fromMap(Map<String,dynamic> m) => CartLine(Food.fromMap(Map<String,dynamic>.from(m['food'] as Map)),m['restaurantId'] as String,m['restaurantName'] as String,(m['quantity'] as num).toInt());
}

const orderStatuses = ['Placed','Preparing','Out for delivery','Delivered'];
class FoodOrder {
  final String id, customer, phone, address, status;
  final DateTime createdAt;
  final List<CartLine> lines;
  final int deliveryFee;
  const FoodOrder({required this.id,required this.customer,required this.phone,required this.address,required this.status,required this.createdAt,required this.lines,required this.deliveryFee});
  int get total => lines.fold<int>(deliveryFee,(sum,line)=>sum+line.total);
  Map<String,dynamic> toMap()=>{'customer':customer,'phone':phone,'address':address,'status':status,'createdAt':createdAt.toIso8601String(),'lines':lines.map((e)=>e.toMap()).toList(),'deliveryFee':deliveryFee,'total':total,'payment':'Cash on delivery'};
  factory FoodOrder.fromMap(String id,Map<String,dynamic> m)=>FoodOrder(id:id,customer:m['customer'] as String,phone:m['phone'] as String,address:m['address'] as String,status:m['status'] as String,createdAt:DateTime.parse(m['createdAt'] as String),lines:(m['lines'] as List).map((e)=>CartLine.fromMap(Map<String,dynamic>.from(e as Map))).toList(),deliveryFee:(m['deliveryFee'] as num).toInt());
}
