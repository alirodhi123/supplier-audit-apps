class SessionModel {
  final String host;
  final String db;
  final String username;
  final String password;
  final int uid;
  final String? role;
  final String? namauser;
  final String? factory;

  SessionModel({
    required this.host,
    required this.db,
    required this.username,
    required this.password,
    required this.uid,
    this.role,
    this.namauser,
    this.factory
  });

  Map<String, dynamic> toJson() => {
    "host": host,
    "db": db,
    "username": username,
    "uid": uid,
    "role": role,
    "namauser": namauser,  
    "factory": factory,   // ✔ WAJIB! Jangan lupa ini
  };

  factory SessionModel.fromJson(Map<String, dynamic> json, String password) {
    return SessionModel(
      host: json["host"],
      db: json["db"],
      username: json["username"],
      password: password,
      uid: json["uid"],
      role: json["role"],
      namauser: json["namauser"],
      factory: json["factory"],
    );
  }
}