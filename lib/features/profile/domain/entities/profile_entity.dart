class MyUserEntity {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? profilePicUrl;
  final String? profilePicLocalPath; // NEW FIELD
  final List<String> greenFlags;
  final List<String> redFlags;
  final bool downloaded;

  const MyUserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.profilePicUrl,
    this.profilePicLocalPath, // NEW FIELD
    required this.greenFlags,
    required this.redFlags,
    this.downloaded = false,
  });

  MyUserEntity copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? profilePicUrl,
    String? profilePicLocalPath, // NEW FIELD
    List<String>? greenFlags,
    List<String>? redFlags,
    bool? downloaded,
  }) {
    return MyUserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePicUrl: profilePicUrl ?? this.profilePicUrl,
      profilePicLocalPath: profilePicLocalPath ?? this.profilePicLocalPath,
      // NEW
      greenFlags: greenFlags ?? this.greenFlags,
      redFlags: redFlags ?? this.redFlags,
      downloaded: downloaded ?? this.downloaded,
    );
  }
}
