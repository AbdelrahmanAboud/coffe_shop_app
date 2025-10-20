class Data {
  String path;
  String name;
  String subname;
  double price; 
  String description;
  String type;
  double rating;

  Data({
    required this.path,
    required this.name,
    required this.subname,
    required this.price, 
    required this.description,
    required this.type,
    required this.rating,
  });
}
List<Data> cartList = []; 
List<Data> l = [
  Data(
    path: "assets/img/p1.png",
    name: "Caramel Macchiato",
    subname: "Sweet Foam",
    price: 4.99,
    description: "A rich espresso blended with vanilla syrup, topped with milk foam and a caramel drizzle for a perfectly sweet balance.",
    type: "Macchiato",
    rating: 4.8,
  ),
  Data(
    path: "assets/img/p2.png",
    name: "Classic Macchiato",
    subname: "Bold Shot",
    price: 4.50,
    description: "Traditional espresso with a bold kick, finished with a light dollop of frothy foam to enhance the aroma and taste.",
    type: "Macchiato",
    rating: 4.5,
  ),
  Data(
    path: "assets/img/p3.png",
    name: "Iced Macchiato",
    subname: "Chilled Espresso",
    price: 5.20,
    description: "A refreshing chilled coffee experience with milk layered over cold espresso, topped with a caramel swirl.",
    type: "Macchiato",
    rating: 4.7,
  ),
  Data(
    path: "assets/img/p4.png",
    name: "Vanilla Latte",
    subname: "Creamy Milk",
    price: 4.75,
    description: "Smooth espresso blended with creamy steamed milk and infused with rich vanilla syrup for a gentle sweet flavor.",
    type: "Latte",
    rating: 4.6,
  ),
  Data(
    path: "assets/img/p5.png",
    name: "Hazelnut Latte",
    subname: "Nutty Flavor",
    price: 4.60,
    description: "A comforting mix of espresso, milk, and nutty hazelnut syrup, delivering a warm, cozy taste with every sip.",
    type: "Latte",
    rating: 4.4,
  ),
  Data(
    path: "assets/img/p6.png",
    name: "Iced Latte",
    subname: "Cold Brewed",
    price: 4.90,
    description: "Chilled and refreshing, this iced latte combines cold espresso with silky milk for a smooth, energizing drink.",
    type: "Latte",
    rating: 4.5,
  ),
  Data(
    path: "assets/img/p7.png",
    name: "Hot Americano",
    subname: "Strong Blend",
    price: 3.25,
    description: "Full-bodied espresso blended with hot water, giving a bold yet smooth taste that coffee lovers appreciate.",
    type: "Americano",
    rating: 4.2,
  ),
  Data(
    path: "assets/img/p8.png",
    name: "Iced Americano",
    subname: "Chilled Espresso",
    price: 3.50,
    description: "Crisp and bold, this iced version of the Americano is brewed strong and poured over ice for a cool caffeine boost.",
    type: "Americano",
    rating: 4.3,
  ),
  Data(
    path: "assets/img/p9.png",
    name: "Double Americano",
    subname: "Extra Strong",
    price: 3.99,
    description: "Double-shot espresso with added hot water, creating a powerful yet well-balanced cup of intense coffee.",
    type: "Americano",
    rating: 4.1,
  ),
  Data(
    path: "assets/img/p1.png",
    name: "Pumpkin Spice Latte",
    subname: "Seasonal",
    price: 5.10,
    description: "A fall favorite with espresso, steamed milk, and pumpkin spice flavors — topped with whipped cream and spices.",
    type: "Latte",
    rating: 4.9,
  ),
  Data(
    path: "assets/img/p11.png",
    name: "Mocha Latte",
    subname: "Chocolate Flavored",
    price: 5.30,
    description: "Indulgent blend of espresso and steamed milk with rich chocolate syrup for a smooth and decadent taste.",
    type: "Latte",
    rating: 4.7,
  ),
];
