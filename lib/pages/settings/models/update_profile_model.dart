/// Схемаи Swagger `UpdateUserProfileDto`: about + gender (enum: 0 ё 1).
enum Gender {
  male(0),
  female(1);

  const Gender(this.value);
  final int value;
}

class UpdateProfileModel {
  const UpdateProfileModel({required this.about, required this.gender});

  final String about;
  final Gender gender;

  Map<String, dynamic> toJson() => {'about': about, 'gender': gender.value};
}
