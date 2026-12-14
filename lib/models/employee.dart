class Employee {
  final int? id;
  final String name;
  final String role;
  final double baseSalary;
  final double bonus;
  final double deduction;
  final bool isPaid;

  Employee({
    this.id,
    required this.name,
    required this.role,
    required this.baseSalary,
    required this.bonus,
    required this.deduction,
    this.isPaid = false,
  });

  double get netSalary => baseSalary + bonus - deduction;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'base_salary': baseSalary,
      'bonus': bonus,
      'deduction': deduction,
      'is_paid': isPaid ? 1 : 0,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'] as int?,
      name: map['name'] as String,
      role: map['role'] as String,
      baseSalary: (map['base_salary'] as num).toDouble(),
      bonus: (map['bonus'] as num).toDouble(),
      deduction: (map['deduction'] as num).toDouble(),
      isPaid: (map['is_paid'] as int) == 1,
    );
  }
}