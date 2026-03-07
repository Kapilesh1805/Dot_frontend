class Child {
  final String id;
  final String? name;
  final int? age;
  final String? condition;
  final String? parentName;
  final String? parentContact;
  final String? gender;
  final DateTime? dateOfBirth;

  Child({
    required this.id,
    this.name,
    this.age,
    this.condition,
    this.parentName,
    this.parentContact,
    this.gender,
    this.dateOfBirth,
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString(),
      age: json['age'] is int ? json['age'] : int.tryParse('${json['age']}'),
      condition: json['condition']?.toString(),
      parentName: json['parentName']?.toString(),
      parentContact: json['parentContact']?.toString(),
      gender: json['gender']?.toString(),
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    if (name != null) data['name'] = name;
    if (age != null) data['age'] = age;
    if (condition != null) data['condition'] = condition;
    if (parentName != null) data['parentName'] = parentName;
    if (parentContact != null) data['parentContact'] = parentContact;
    if (gender != null) data['gender'] = gender;
    if (dateOfBirth != null) {
      data['dateOfBirth'] = dateOfBirth!.toIso8601String();
    }
    return data;
  }
}
