class UserModel {
  final int? id;
  final String name;
  final int age;
  final String gender;
  final double height; // in cm
  final double weight; // in kg

  UserModel({
    this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
  });

  // Calculate BMI
  double get bmi {
    if (height <= 0) return 0.0;
    double heightInMeters = height / 100.0;
    return weight / (heightInMeters * heightInMeters);
  }

  // Get BMI Category
  String get bmiCategory {
    double value = bmi;
    if (value < 18.5) return 'Underweight';
    if (value < 25.0) return 'Normal';
    if (value < 30.0) return 'Overweight';
    return 'Obese';
  }

  // Convert a User into a Map. The keys must correspond to the
  // column names in the database.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'height': height,
      'weight': weight,
    };
  }

  // Convert a Map into a User.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String? ?? 'User',
      age: map['age'] as int? ?? 25,
      gender: map['gender'] as String? ?? 'Other',
      height: (map['height'] as num? ?? 170.0).toDouble(),
      weight: (map['weight'] as num? ?? 70.0).toDouble(),
    );
  }

  UserModel copyWith({
    int? id,
    String? name,
    int? age,
    String? gender,
    double? height,
    double? weight,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
    );
  }
}
