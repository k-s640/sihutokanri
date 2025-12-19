enum UserRole { manager, staff }

enum StaffSection { hall, kitchen, both }

class User {
  final String id;
  final String name;
  final UserRole role;
  final StaffSection? section; // Nullable for managers

  const User({
    required this.id,
    required this.name,
    required this.role,
    this.section,
  });
}
