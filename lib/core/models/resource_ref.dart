class ResourceRef {
  final String id;
  final String name;

  ResourceRef({
    required this.id,
    required this.name,
  });

  factory ResourceRef.fromJson(Map<String, dynamic> json) {
    return ResourceRef(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}
