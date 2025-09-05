// lib/utils/category_helper.dart
import 'package:equatable/equatable.dart';

/// Enum for available worker categories
enum WorkerCategory {
  beautician,
  electrician,
  plumber,
  priest,
  househelp,
  carpenter, // Note: keeping original spelling as provided
  tutor,
  painter,
}

/// Model class to hold individual service detail information
class ServiceDetailInfo extends Equatable {
  final String detailsName;
  final String detailsImage1;
  final String detailsImage2;
  final String detailsDescription;
  final double? charge;
  final double? overCharge;

  const ServiceDetailInfo({
    required this.detailsName,
    required this.detailsImage1,
    required this.detailsImage2,
    required this.detailsDescription,
    this.charge,
    this.overCharge,
  });

  @override
  List<Object?> get props => [
    detailsName,
    detailsImage1,
    detailsImage2,
    detailsDescription,
    charge,
    overCharge,
  ];

  ServiceDetailInfo copyWith({
    String? detailsName,
    String? detailsImage1,
    String? detailsImage2,
    String? detailsDescription,
    double? charge,
    double? overCharge,
  }) {
    return ServiceDetailInfo(
      detailsName: detailsName ?? this.detailsName,
      detailsImage1: detailsImage1 ?? this.detailsImage1,
      detailsImage2: detailsImage2 ?? this.detailsImage2,
      detailsDescription: detailsDescription ?? this.detailsDescription,
      charge: charge ?? this.charge,
      overCharge: overCharge ?? this.overCharge,
    );
  }
}

/// Model class to hold sub service information
class SubServiceInfo extends Equatable {
  final String service;
  final List<ServiceDetailInfo> details;

  const SubServiceInfo({required this.service, required this.details});

  @override
  List<Object?> get props => [service, details];

  SubServiceInfo copyWith({String? service, List<ServiceDetailInfo>? details}) {
    return SubServiceInfo(
      service: service ?? this.service,
      details: details ?? this.details,
    );
  }

  /// Get detail by name
  ServiceDetailInfo? getDetailByName(String detailName) {
    try {
      return details.firstWhere(
        (detail) =>
            detail.detailsName.toLowerCase() == detailName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}

/// Model class to hold individual service information
class ServiceInfo extends Equatable {
  final String serviceName;
  final List<SubServiceInfo> subServices;

  const ServiceInfo({required this.serviceName, required this.subServices});

  @override
  List<Object?> get props => [serviceName, subServices];

  ServiceInfo copyWith({
    String? serviceName,
    List<SubServiceInfo>? subServices,
  }) {
    return ServiceInfo(
      serviceName: serviceName ?? this.serviceName,
      subServices: subServices ?? this.subServices,
    );
  }

  /// Get sub service by name
  SubServiceInfo? getSubServiceByName(String subServiceName) {
    try {
      return subServices.firstWhere(
        (subService) =>
            subService.service.toLowerCase() == subServiceName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get all details from all sub services
  List<ServiceDetailInfo> getAllDetails() {
    return subServices.expand((subService) => subService.details).toList();
  }
}

/// Model class to hold complete category information with all services
class CategoryInfo extends Equatable {
  final String name;
  final String displayName;
  final List<ServiceInfo> services;

  const CategoryInfo({
    required this.name,
    required this.displayName,
    required this.services,
  });

  @override
  List<Object?> get props => [name, displayName, services];

  CategoryInfo copyWith({
    String? name,
    String? displayName,
    List<ServiceInfo>? services,
  }) {
    return CategoryInfo(
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      services: services ?? this.services,
    );
  }

  /// Get service by index (0-based)
  ServiceInfo? getServiceByIndex(int index) {
    if (index < 0 || index >= services.length) return null;
    return services[index];
  }

  /// Get service by name
  ServiceInfo? getServiceByName(String serviceName) {
    try {
      return services.firstWhere(
        (service) =>
            service.serviceName.toLowerCase() == serviceName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get all service names
  List<String> getServiceNames() {
    return services.map((service) => service.serviceName).toList();
  }
}

/// Utility class to handle category information with predefined services
class CategoryHelper {
  // Private constructor to prevent instantiation
  CategoryHelper._();

  /// Predefined service data for all categories
  static const Map<WorkerCategory, Map<String, dynamic>> _categoryData = {
    WorkerCategory.beautician: {
      'displayName': 'Beautician',
      'services': [
        {
          'serviceName': 'Beauty Services',
          'subServices': [
            {
              'service': 'Beauty Services',
              'details': [
                {
                  'detailsName': 'Haircut',
                  'detailsImage1': 'assets/images/services/haircut.png',
                  'detailsImage2': 'assets/images/beautician.jpg',
                  'detailsDescription':
                      'A good haircut enhances a persons features, complementing their face shape and personality. For girls, it can add style, volume, and elegance, while for boys, it creates a sharp, confident look.',
                },
                {
                  'detailsName': 'Facial',
                  'detailsImage1': 'assets/images/services/facial.png',
                  'detailsImage2': 'assets/images/beautician.jpg',
                  'detailsDescription':
                      'A good facial enhances natural beauty, promoting clear, glowing skin. For girls, it creates a youthful, radiant appearance, while for boys, it helps maintain healthy, refreshed skin with a smooth finish.',
                },
                {
                  'detailsName': 'Waxing',
                  'detailsImage1': 'assets/images/services/waxing.png',
                  'detailsImage2': 'assets/images/beautician.jpg',
                  'detailsDescription':
                      'Waxing removes hair from the root, providing smoother skin, longer-lasting results, and less regrowth, while exfoliating dead skin cells.',
                },
                {
                  'detailsName': 'Face Makeup',
                  'detailsImage1': 'assets/images/services/makeup.png',
                  'detailsImage2': 'assets/images/beautician.jpg',
                  'detailsDescription':
                      'Good makeup enhances natural features, boosts confidence, and creates a polished look. It helps even out skin tone, hides imperfections, and allows self-expression, making you feel more put-together and radiant.',
                },
                {
                  'detailsName': 'Manicure and Pedicure',
                  'detailsImage1': 'assets/images/services/manicure.png',
                  'detailsImage2': 'assets/images/beautician.jpg',
                  'detailsDescription':
                      'Manicure and pedicure are beauty treatments for hands and feet, involving nail care, skin exfoliation, and moisturizing, promoting relaxation, hygiene, and a polished appearance.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.carpenter: {
      'displayName': 'Carpenter',
      'services': [
        {
          'serviceName': 'Furniture Services',
          'subServices': [
            {
              'service': 'Furniture Services',
              'details': [
                {
                  'detailsName': 'Sofa',
                  'detailsImage1': 'assets/images/services/sofa.png',
                  'detailsImage2': 'assets/images/carpenter.jpg',
                  'detailsDescription':
                      'Homemade sofas offer personalized design, cost-effectiveness, and unique comfort. They allow customization in size, fabric, and style, creating a cozy, tailored addition to any home.',
                },
                {
                  'detailsName': 'Doors',
                  'detailsImage1': 'assets/images/services/doors.png',
                  'detailsImage2': 'assets/images/carpenter.jpg',
                  'detailsDescription':
                      'Homemade doors offer custom design, durability, and cost savings. They provide a unique, personalized touch to your home, allowing flexibility in materials, style, and size.',
                },
                {
                  'detailsName': 'Windows',
                  'detailsImage1': 'assets/images/services/window.png',
                  'detailsImage2': 'assets/images/carpenter.jpg',
                  'detailsDescription':
                      'Homemade windows provide better insulation, energy efficiency, and customization. They offer unique designs, ensuring improved natural light, ventilation, and a personalized aesthetic for your home',
                },
                {
                  'detailsName': 'Wardrobes',
                  'detailsImage1': 'assets/images/services/wardrobe.png',
                  'detailsImage2': 'assets/images/carpenter.jpg',
                  'detailsDescription':
                      'Homemade wardrobes offer custom storage solutions, maximizing space and organization. They allow personalized designs, fit perfectly in any room, and are often more affordable and durable than store-bought options.',
                },
                {
                  'detailsName': 'Table and Chairs',
                  'detailsImage1': 'assets/images/services/chair.png',
                  'detailsImage2': 'assets/images/carpenter.jpg',
                  'detailsDescription':
                      'Homemade dining tables offer personalized design, ensuring a perfect fit for your space. They are cost-effective, customizable in size and material, and provide a unique, durable, and stylish addition to your home.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.electrician: {
      'displayName': 'Electrician',
      'services': [
        {
          'serviceName': 'Electrical Services',
          'subServices': [
            {
              'service': 'Electrical Services',
              'details': [
                {
                  'detailsName': 'AC Repairing/Installation',
                  'detailsImage1': 'assets/images/services/ac.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'AC repairing involves diagnosing and fixing issues such as low cooling, leaks, or electrical problems. It ensures efficient performance, improves energy efficiency, and extends the lifespan of the unit',
                },
                {
                  'detailsName': 'Fans Repairing/Installation',
                  'detailsImage1': 'assets/images/services/fan.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Fans repairing involves diagnosing and fixing issues like motor failure, wiring problems, or blade damage. Technicians clean, lubricate, and replace parts to restore functionality.',
                },
                {
                  'detailsName': 'Switch Board Repairing/Installation',
                  'detailsImage1': 'assets/images/services/switch_board.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Switchboard installation involves setting up electrical panels that distribute power to various circuits in a building. Technicians wire, secure, and test the system to ensure safe and efficient operation.',
                },
                {
                  'detailsName': 'House Wiring',
                  'detailsImage1': 'assets/images/services/house_wire.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Calling a professional for house wiring ensures safety, compliance with regulations, and expert troubleshooting. Professionals deliver quality work, preventing electrical hazards, reducing risks, and ensuring long-term reliability of your electrical system.',
                },
                {
                  'detailsName': 'Washing Machine Repairing',
                  'detailsImage1': 'assets/images/services/washing_machine.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Washing machine repairing involves diagnosing and fixing issues like motor failure, drain problems, or malfunctioning controls. Technicians clean, replace faulty parts, and ensure the appliance runs efficiently and safely.',
                },
                {
                  'detailsName': 'Cooler Repairing',
                  'detailsImage1': 'assets/images/services/cooler.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Cooler repairing involves diagnosing and fixing issues like low cooling, water leaks, or motor problems. Technicians clean, replace parts, and ensure the cooler operates efficiently, providing effective cooling.',
                },
                {
                  'detailsName': 'Table Fan Repairing',
                  'detailsImage1': 'assets/images/services/table_fan.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Table fan repairing involves diagnosing and fixing issues like motor failure, blade imbalance, or electrical problems. Technicians clean, lubricate, and replace parts to restore functionality and ensure safe operation.',
                },
                {
                  'detailsName': 'Inverter Repairing',
                  'detailsImage1': 'assets/images/services/invertor.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Inverter repairing involves diagnosing and fixing issues like battery failure, circuit problems, or inverter faults. Technicians clean, replace components, and ensure the system operates efficiently, providing reliable backup power.',
                },
                {
                  'detailsName': 'Fridge Repairing',
                  'detailsImage1': 'assets/images/services/fridge.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'Fridge repairing involves diagnosing and fixing issues like cooling problems, leaks, or electrical faults. Technicians clean, replace parts, and ensure the refrigerator operates efficiently, preserving food quality.',
                },
                {
                  'detailsName': 'TV Repairing/Installation',
                  'detailsImage1': 'assets/images/services/tv.png',
                  'detailsImage2': 'assets/images/electrician.jpg',
                  'detailsDescription':
                      'TV repairing involves diagnosing and fixing issues like screen damage, sound problems, or connectivity issues. Technicians clean, replace parts, and ensure the TV operates efficiently, restoring viewing quality.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.househelp: {
      'displayName': 'House Help',
      'services': [
        {
          'serviceName': 'House Help Services',
          'subServices': [
            {
              'service': 'House Help Services',
              'details': [
                {
                  'detailsName': 'House Cleaning',
                  'detailsImage1': 'assets/images/services/house_cleaning.png',
                  'detailsImage2': 'assets/images/househelp.png',
                  'detailsDescription':
                      'A good maid ensures thorough cleaning, maintaining a tidy and hygienic home environment, reducing allergens, and creating a comfortable, organized living space.',
                },
                {
                  'detailsName': 'Dish Washing',
                  'detailsImage1': 'assets/images/services/dish_washing.png',
                  'detailsImage2': 'assets/images/househelp.png',
                  'detailsDescription':
                      'A good maid efficiently handles dishwashing, ensuring dishes are thoroughly cleaned and sanitized. This helps maintain kitchen hygiene, prevents the buildup of bacteria, and contributes to a neat, organized home environment.',
                },
                {
                  'detailsName': 'Cooking',
                  'detailsImage1': 'assets/images/services/cooking.png',
                  'detailsImage2': 'assets/images/househelp.png',
                  'detailsDescription':
                      'A good maid ensures hygienic food preparation, proper cooking techniques, and timely meals, contributing to healthy, delicious dishes and a well-maintained kitchen.',
                },
                {
                  'detailsName': 'Bathroom Cleaning',
                  'detailsImage1': 'assets/images/services/bathroom.png',
                  'detailsImage2': 'assets/images/househelp.png',
                  'detailsDescription':
                      'A good maid ensures bathroom cleaning is thorough, preventing mold and bacteria buildup. This promotes hygiene, freshens the space, and maintains a pleasant, safe environment for daily use.',
                },
                {
                  'detailsName': 'Laundry',
                  'detailsImage1': 'assets/images/services/laundry.png',
                  'detailsImage2': 'assets/images/househelp.png',
                  'detailsDescription':
                      'A good maid ensures laundry is handled with care, sorting clothes, using appropriate detergents, and maintaining fabric quality. This extends garment life, prevents damage, and keeps clothes fresh and neatly organized.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.painter: {
      'displayName': 'Painter',
      'services': [
        {
          'serviceName': 'Painting Services',
          'subServices': [
            {
              'service': 'Painting Services',
              'details': [
                {
                  'detailsName': 'Painting House',
                  'detailsImage1': 'assets/images/services/house_painting.png',
                  'detailsImage2': 'assets/images/painter.jpg',
                  'detailsDescription':
                      'A skilled house painter ensures a smooth, even finish, uses high-quality paints, and provides long-lasting results, enhancing your homes appearance and protecting surfaces from wear and weather damage.',
                },
                {
                  'detailsName': 'Painting Small Rooms',
                  'detailsImage1': 'assets/images/services/room_painting.png',
                  'detailsImage2': 'assets/images/painter.jpg',
                  'detailsDescription':
                      'Painting a small room involves prepping surfaces, applying primer, and using precise strokes to ensure smooth, even coverage for a refreshed, vibrant look.',
                },
                {
                  'detailsName': 'Painting Windows/Gates',
                  'detailsImage1': 'assets/images/services/gate_painting.png',
                  'detailsImage2': 'assets/images/painter.jpg',
                  'detailsDescription':
                      'Painting a metal gate or window involves cleaning, priming, and applying rust-resistant paint to ensure durability, smooth finish, and protection from weather damage.',
                },
                {
                  'detailsName': 'Labourer',
                  'detailsImage1': 'assets/images/services/labour.png',
                  'detailsImage2': 'assets/images/painter.jpg',
                  'detailsDescription':
                      'Hiring skilled labor for your house construction ensures precise workmanship, reduces the risk of errors, and contributes to the overall structural integrity and longevity of your home.',
                },
                {
                  'detailsName': 'Mistri',
                  'detailsImage1': 'assets/images/services/mistri.png',
                  'detailsImage2': 'assets/images/painter.jpg',
                  'detailsDescription':
                      'Booking a skilled mistri for house construction ensures quality craftsmanship, timely completion, and adherence to safety standards, preventing costly mistakes and ensuring a durable, well-built home.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.plumber: {
      'displayName': 'Plumber',
      'services': [
        {
          'serviceName': 'Plumbing Services',
          'subServices': [
            {
              'service': 'Plumbing Services',
              'details': [
                {
                  'detailsName': 'Tap Repairing/Installation',
                  'detailsImage1': 'assets/images/services/tap_fitting.png',
                  'detailsImage2': 'assets/images/plumber.jpg',
                  'detailsDescription':
                      'Tap repairing involves fixing damaged taps by applying new fittings or replacing sections. It restores functionality, ensuring secure water flow for various household tasks.',
                },
                {
                  'detailsName': 'Pipe Leakage Repairing',
                  'detailsImage1': 'assets/images/services/pipe_fitting.png',
                  'detailsImage2': 'assets/images/plumber.jpg',
                  'detailsDescription':
                      'Pipe leakage repairing involves locating and fixing leaks by sealing, replacing damaged sections, or using specialized compounds to prevent further water damage.',
                },
                {
                  'detailsName': 'Water Tank Fitting',
                  'detailsImage1': 'assets/images/services/water_tank.png',
                  'detailsImage2': 'assets/images/plumber.jpg',
                  'detailsDescription':
                      'Booking a professional to install your house water tank ensures proper setup, safety, and efficiency. Experts guarantee leak-proof fittings, correct placement, and adherence to local regulations, preventing future issues and damage.',
                },
                {
                  'detailsName': 'House Plumbing',
                  'detailsImage1': 'assets/images/services/house_plumbing.png',
                  'detailsImage2': 'assets/images/plumber.jpg',
                  'detailsDescription':
                      'Professional house plumbing ensures proper installation, leak prevention, and efficient water flow. Experts guarantee safe, durable systems, complying with regulations and avoiding costly repairs or water damage in the future.',
                },
                {
                  'detailsName': 'Bathroom Fitting',
                  'detailsImage1':
                      'assets/images/services/bathroom_fitting.png',
                  'detailsImage2': 'assets/images/plumber.jpg',
                  'detailsDescription':
                      'Bathroom plumbing involves installing and maintaining pipes, faucets, and fixtures, ensuring proper water flow, drainage, and preventing leaks or blockages for efficient functionality.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.priest: {
      'displayName': 'Priest',
      'services': [
        {
          'serviceName': 'Religious Services',
          'subServices': [
            {
              'service': 'Religious Services',
              'details': [
                {
                  'detailsName': 'Katha Pooja',
                  'detailsImage1': 'assets/images/services/katha_pooja.png',
                  'detailsImage2': 'assets/images/priest.jpg',
                  'detailsDescription':
                      'Katha Pooja is a devotional ritual where sacred stories from scriptures are narrated, accompanied by prayers and offerings, to invoke divine blessings, peace, and spiritual growth.',
                },
                {
                  'detailsName': 'Rudrabhishek Pooja',
                  'detailsImage1': 'assets/images/services/rudra_pooja.png',
                  'detailsImage2': 'assets/images/priest.jpg',
                  'detailsDescription':
                      'Rudra Abhishek Pooja is a powerful Vedic ritual dedicated to Lord Shiva, involving sacred offerings, chants, and mantras to invoke divine blessings, protection, and prosperity.',
                },
                {
                  'detailsName': 'Shanti Paath',
                  'detailsImage1': 'assets/images/services/shanti_paath.png',
                  'detailsImage2': 'assets/images/priest.jpg',
                  'detailsDescription':
                      'Shanti Paath Puja is a Hindu ritual that involves chanting the Shanti Paath mantra, a Sanskrit prayer for peace. The Shanti Paath mantra is said to calm the mind, overcome ego, and bring about spiritual energies and positive vibes.',
                },
                {
                  'detailsName': 'Festive Pooja',
                  'detailsImage1': 'assets/images/services/festive_pooja.png',
                  'detailsImage2': 'assets/images/priest.jpg',
                  'detailsDescription':
                      'Diwali Puja is a Hindu religious ritual to honor Goddess Lakshmi, symbolizing prosperity, happiness, and the triumph of light over darkness.',
                },
                {
                  'detailsName': 'Grihpravesh Pooja',
                  'detailsImage1':
                      'assets/images/services/grihpravesh_pooja.png',
                  'detailsImage2': 'assets/images/priest.jpg',
                  'detailsDescription':
                      'Grihpravesh Puja is a traditional Hindu ceremony performed when entering a new home, seeking blessings for prosperity, health, and happiness in the new abode.',
                },
              ],
            },
          ],
        },
      ],
    },
    WorkerCategory.tutor: {
      'displayName': 'Tutor',
      'services': [
        {
          'serviceName': 'Primary Classes (1-4)',
          'subServices': [
            {
              'service': 'Primary Classes (1-4)',
              'details': [
                {
                  'detailsName': 'Class 1',
                  'detailsImage1': 'assets/images/services/class1.png',
                  'detailsImage2': 'assets/images/services/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
                {
                  'detailsName': 'Class 2',
                  'detailsImage1': 'assets/images/services/class2.png',
                  'detailsImage2': 'assets/images/services/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 to 2 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
                {
                  'detailsName': 'Class 3',
                  'detailsImage1': 'assets/images/services/class3.png',
                  'detailsImage2': 'assets/images/services/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 to 2 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
                {
                  'detailsName': 'Class 4',
                  'detailsImage1': 'assets/images/services/class4.png',
                  'detailsImage2': 'assets/images/services/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 to 2 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Junior Classes (5-8)',
          'subServices': [
            {
              'service': 'Junior Classes (5-8)',
              'details': [
                {
                  'detailsName': 'Class 5',
                  'detailsImage1': 'assets/images/services/class5.png',
                  'detailsImage2': 'assets/images/services/third_class.png',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
                {
                  'detailsName': 'Class 6',
                  'detailsImage1': 'assets/images/services/class6.png',
                  'detailsImage2': 'assets/images/services/third_class.png',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
                {
                  'detailsName': 'Class 7',
                  'detailsImage1': 'assets/images/services/class7.png',
                  'detailsImage2': 'assets/images/services/third_class.png',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
                {
                  'detailsName': 'Class 8',
                  'detailsImage1': 'assets/images/services/class8.png',
                  'detailsImage2': 'assets/images/services/third_class.png',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Board Classes (9-10)',
          'subServices': [
            {
              'service': 'Board Classes (9-10)',
              'details': [
                {
                  'detailsName': 'Class 9 (Science)',
                  'detailsImage1': 'assets/images/services/class9s.png',
                  'detailsImage2': 'assets/images/services/tenth_class_s.png',
                  'detailsDescription':
                      'Focuses on physics, chemistry, biology, and environmental science. Builds strong conceptual clarity, supports exam preparation, and lays the groundwork for higher studies in science.',
                },
                {
                  'detailsName': 'Class 9 (Maths)',
                  'detailsImage1': 'assets/images/services/class9m.png',
                  'detailsImage2': 'assets/images/services/tenth_class_m.png',
                  'detailsDescription':
                      'Focuses on algebra, geometry, and basic calculus. Builds strong mathematical foundation, enhances problem-solving skills, and prepares for advanced mathematics.',
                },
                {
                  'detailsName': 'Class 10 (Science)',
                  'detailsImage1': 'assets/images/services/class10s.png',
                  'detailsImage2': 'assets/images/services/tenth_class_s.png',
                  'detailsDescription':
                      'Focuses on physics, chemistry, biology, and environmental science. Builds strong conceptual clarity, supports exam preparation, and lays the groundwork for higher studies in science.',
                },
                {
                  'detailsName': 'Class 10 (Maths)',
                  'detailsImage1': 'assets/images/services/class10m.png',
                  'detailsImage2': 'assets/images/services/tenth_class_m.png',
                  'detailsDescription':
                      'Class 10 math is crucial for building foundational skills in algebra, geometry, and statistics. It strengthens problem-solving abilities, supports future studies in science and engineering, and helps in everyday life applications.',
                },
              ],
            },
          ],
        },
      ],
    },
  };

  /// Get category information by WorkerCategory enum
  static CategoryInfo getCategoryInfo(WorkerCategory category) {
    final data = _categoryData[category]!;
    final List<ServiceInfo> services =
        (data['services'] as List<Map<String, dynamic>>).map((serviceData) {
          final List<SubServiceInfo> subServices =
              (serviceData['subServices'] as List<Map<String, dynamic>>).map((
                subServiceData,
              ) {
                final List<ServiceDetailInfo> details =
                    (subServiceData['details'] as List<Map<String, dynamic>>)
                        .map(
                          (detailData) => ServiceDetailInfo(
                            detailsName: detailData['detailsName']! as String,
                            detailsImage1:
                                detailData['detailsImage1']! as String,
                            detailsImage2:
                                detailData['detailsImage2']! as String,
                            detailsDescription:
                                detailData['detailsDescription']! as String,
                            charge: detailData['charge'] as double?,
                            overCharge: detailData['overCharge'] as double?,
                          ),
                        )
                        .toList();

                return SubServiceInfo(
                  service: subServiceData['service']! as String,
                  details: details,
                );
              }).toList();

          return ServiceInfo(
            serviceName: serviceData['serviceName']! as String,
            subServices: subServices,
          );
        }).toList();

    return CategoryInfo(
      name: category.name,
      displayName: data['displayName']! as String,
      services: services,
    );
  }

  /// Get category information by string name
  static CategoryInfo? getCategoryInfoByString(String categoryName) {
    try {
      final category = WorkerCategory.values.firstWhere(
        (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
      );
      return getCategoryInfo(category);
    } catch (e) {
      return null; // Return null if category not found
    }
  }

  /// Get all available categories
  static List<CategoryInfo> getAllCategories() {
    return WorkerCategory.values
        .map((category) => getCategoryInfo(category))
        .toList();
  }

  /// Get category display names list
  static List<String> getCategoryDisplayNames() {
    return WorkerCategory.values
        .map((category) => _categoryData[category]!['displayName']! as String)
        .toList();
  }

  /// Get category names list
  static List<String> getCategoryNames() {
    return WorkerCategory.values.map((category) => category.name).toList();
  }

  /// Check if a category exists
  static bool isValidCategory(String categoryName) {
    return WorkerCategory.values.any(
      (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
    );
  }

  /// Get default category (first one)
  static CategoryInfo getDefaultCategory() {
    return getCategoryInfo(WorkerCategory.beautician);
  }

  /// Convert string to WorkerCategory enum
  static WorkerCategory? stringToCategory(String categoryName) {
    try {
      return WorkerCategory.values.firstWhere(
        (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Convert WorkerCategory enum to string
  static String categoryToString(WorkerCategory category) {
    return category.name;
  }

  /// Get services list by category name
  static List<String> getServicesByCategoryName(String categoryName) {
    try {
      final category = WorkerCategory.values.firstWhere(
        (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
      );
      final categoryInfo = getCategoryInfo(category);
      return categoryInfo.services
          .map((service) => service.serviceName)
          .toList();
    } catch (e) {
      return []; // Return empty list if category not found
    }
  }

  /// Get services list by category name (returns first 6 services)
  static List<String> getServicesByCategoryNameLimited(String categoryName) {
    try {
      final category = WorkerCategory.values.firstWhere(
        (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
      );
      final categoryInfo = getCategoryInfo(category);
      final services =
          categoryInfo.services.map((service) => service.serviceName).toList();
      // Return first 6 services or all if less than 6
      return services.take(6).toList();
    } catch (e) {
      return []; // Return empty list if category not found
    }
  }

  /// Get all detail names from all services in a category
  static List<String> getAllDetailsByCategoryName(String categoryName) {
    try {
      final category = WorkerCategory.values.firstWhere(
        (cat) => cat.name.toLowerCase() == categoryName.toLowerCase(),
      );
      final categoryInfo = getCategoryInfo(category);
      final List<String> allDetails = [];

      for (final service in categoryInfo.services) {
        for (final subService in service.subServices) {
          for (final detail in subService.details) {
            allDetails.add(detail.detailsName);
          }
        }
      }

      return allDetails;
    } catch (e) {
      return []; // Return empty list if category not found
    }
  }

  /// Get service details by service name within a category
  static List<ServiceDetailInfo> getServiceDetailsByName(
    String categoryName,
    String serviceName,
  ) {
    try {
      final categoryInfo = getCategoryInfoByString(categoryName);
      if (categoryInfo == null) return [];

      final service = categoryInfo.getServiceByName(serviceName);
      if (service == null) return [];

      return service.getAllDetails();
    } catch (e) {
      return [];
    }
  }
}
