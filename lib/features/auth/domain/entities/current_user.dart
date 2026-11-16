class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.employeeId,
    required this.email,
    required this.name,
    required this.role,
    required this.isActive,
    required this.profile,
  });

  final String id;
  final String employeeId;
  final String email;
  final String name;
  final String role;
  final bool isActive;
  final CurrentUserProfile profile;
}

class CurrentUserProfile {
  const CurrentUserProfile({
    this.phone,
    this.company,
    this.branch,
    required this.isDeviceBound,
  });

  final String? phone;
  final Company? company;
  final Branch? branch;
  final bool isDeviceBound;
}

class Company {
  const Company({required this.id, required this.name, this.code});

  final int id;
  final String name;
  final String? code;
}

class Branch {
  const Branch({required this.id, required this.name});

  final int id;
  final String name;
}
