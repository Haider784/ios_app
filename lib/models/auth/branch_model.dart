/// Represents a single branch returned by the login API.
///
/// Har branch ka apna `baseUrl` hota hai — login hone ke baad jab
/// user kisi branch ko select karta hai, us branch ke `baseUrl` se
/// hi aagay ki saari APIs (dashboard, stock, sales, etc.) hit hongi.
class BranchModel {
  final String id;
  final String name;
  final String baseUrl;

  BranchModel({
    required this.id,
    required this.name,
    required this.baseUrl,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'].toString(),
      name: (json['name'] ?? json['branch_name'] ?? '').toString(),
      baseUrl: (json['base_url'] ?? json['baseUrl'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'base_url': baseUrl,
      };
}
