// REST API (openFDA) жауабынан алынатын дәрі анықтамасы
class DrugInfo {
  final String brandName; // Сауда атауы
  final String genericName; // Халықаралық атауы
  final String manufacturer; // Өндіруші
  final String purpose; // Мақсаты
  final String indications; // Қолдану көрсеткіштері
  final String dosage; // Қолдану тәсілі
  final String warnings; // Сақтандырулар

  DrugInfo({
    required this.brandName,
    required this.genericName,
    required this.manufacturer,
    required this.purpose,
    required this.indications,
    required this.dosage,
    required this.warnings,
  });

  // openFDA өрістері тізім түрінде келеді: ["мәтін"] -> бірінші элемент
  factory DrugInfo.fromJson(Map<String, dynamic> json) {
    String first(dynamic value) {
      if (value is List && value.isNotEmpty) return value.first.toString().trim();
      return '';
    }

    final openfda = (json['openfda'] as Map<String, dynamic>?) ?? {};
    return DrugInfo(
      brandName: first(openfda['brand_name']),
      genericName: first(openfda['generic_name']),
      manufacturer: first(openfda['manufacturer_name']),
      purpose: first(json['purpose']),
      indications: first(json['indications_and_usage']),
      dosage: first(json['dosage_and_administration']),
      warnings: first(json['warnings']),
    );
  }
}
