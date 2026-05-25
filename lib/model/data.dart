class Data {
  String id;
  String path;
  String name;
  String subname;
  double price; 
  String description;
  String type;
  double rating;
  int totalRatings;

  Data({
    this.id = '',
    required this.path,
    required this.name,
    required this.subname,
    required this.price, 
    required this.description,
    required this.type,
    required this.rating,
    this.totalRatings = 0,
  });
}
List<Data> cartList = [];
