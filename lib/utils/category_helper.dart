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
          'serviceName': 'Facial',
          'subServices': [
            {
              'service': 'Bridal Facial',
              'details': [
                {
                  'detailsName': 'Gold Facial',
                  'detailsImage1': 'assets/images/services/gold_facial.png',
                  'detailsImage2': 'assets/images/beautician/facial1.jpg',
                  'detailsDescription':
                      'Luxurious gold facial for radiant, glowing skin, ideal for brides seeking a luminous look on their special day.',
                },
                {
                  'detailsName': 'Diamond Facial',
                  'detailsImage1': 'assets/images/services/diamond_facial.png',
                  'detailsImage2': 'assets/images/beautician/facial2.jpg',
                  'detailsDescription':
                      'Premium diamond facial that rejuvenates and brightens the skin, providing a luxurious experience for brides.',
                },
              ],
            },
            {
              'service': 'Normal Facial',
              'details': [
                {
                  'detailsName': 'Normal Facial',
                  'detailsImage1': 'assets/images/services/normal_facial.png',
                  'detailsImage2': 'assets/images/beautician/facial3.jpg',
                  'detailsDescription':
                      'A basic cleansing and rejuvenating facial to maintain healthy skin, improve texture, and restore natural radiance. Ideal for regular skincare maintenance.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Makeup',
          'subServices': [
            {
              'service': 'Bridal Makeup',
              'details': [
                {
                  'detailsName': 'HD Bridal',
                  'detailsImage1': 'assets/images/services/hd_bridal.png',
                  'detailsImage2': 'assets/images/beautician/makeup1.png',
                  'detailsDescription':
                      'High-definition bridal makeup for a flawless and camera-ready look that lasts all day and night.',
                },
                {
                  'detailsName': 'Airbrush Bridal',
                  'detailsImage1': 'assets/images/services/airbrush_bridal.png',
                  'detailsImage2': 'assets/images/beautician/makeup2.png',
                  'detailsDescription':
                      'Lightweight, long-lasting airbrush makeup perfect for brides seeking a smooth and natural finish.',
                },
              ],
            },
            {
              'service': 'Party Makeup',
              'details': [
                {
                  'detailsName': 'Light Party',
                  'detailsImage1': 'assets/images/services/light_party.png',
                  'detailsImage2': 'assets/images/beautician/makeup3.png',
                  'detailsDescription':
                      'Subtle and elegant makeup for casual parties or daytime events, enhancing your natural features.',
                },
                {
                  'detailsName': 'Heavy Party',
                  'detailsImage1': 'assets/images/services/heavy_party.png',
                  'detailsImage2': 'assets/images/beautician/makeup4.jpg',
                  'detailsDescription':
                      'Bold and glamorous makeup suitable for weddings, evening events, or festive occasions.',
                },
              ],
            },
            {
              'service': 'Normal Makeup',
              'details': [
                {
                  'detailsName': 'Normal Makeup',
                  'detailsImage1': 'assets/images/services/normal_makeup.png',
                  'detailsImage2': 'assets/images/beautician/makeup5.png',
                  'detailsDescription':
                      'Everyday makeup look focused on enhancing natural features using lightweight products. Perfect for work, casual outings, or day-to-day wear.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Waxing',
          'subServices': [
            {
              'service': 'Full Body Waxing',
              'details': [
                {
                  'detailsName': 'Full Body Waxing',
                  'detailsImage1': 'assets/images/services/full_waxing.png',
                  'detailsImage2': 'assets/images/beautician/waxing1.png',
                  'detailsDescription':
                      'Complete hair removal from head to toe (hands, legs and underarms only), ensuring smooth and soft skin for an extended period.',
                },
              ],
            },
            {
              'service': 'Half Body Waxing',
              'details': [
                {
                  'detailsName': 'Half Body Waxing',
                  'detailsImage1': 'assets/images/services/half_waxing.png',
                  'detailsImage2': 'assets/images/beautician/waxing2.png',
                  'detailsDescription':
                      'Hair removal from either the upper half (Hands and underarms only) or lower half (legs only) of the body, providing a quick and effective solution for smooth skin.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Manicure',
          'subServices': [
            {
              'service': 'Basic Manicure',
              'details': [
                {
                  'detailsName': 'Basic Manicure',
                  'detailsImage1': 'assets/images/services/basic_manicure.png',
                  'detailsImage2': 'assets/images/beautician/manicure.jpg',
                  'detailsDescription':
                      'A simple manicure that includes nail shaping, cuticle care, and a basic polish application for a neat and tidy appearance.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Pedicure',
          'subServices': [
            {
              'service': 'Basic Pedicure',
              'details': [
                {
                  'detailsName': 'Basic Pedicure',
                  'detailsImage1': 'assets/images/services/basic_pedicure.png',
                  'detailsImage2': 'assets/images/beautician/pedicure.jpg',
                  'detailsDescription':
                      'A simple pedicure that includes nail shaping, cuticle care, and a basic polish application for clean and well-groomed feet.',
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
          'serviceName': 'Furniture Repairs',
          'subServices': [
            {
              'service': 'Door & Window Repairs',
              'details': [
                {
                  'detailsName': 'Door/Window Alignment & Lock Repair',
                  'detailsImage1': 'assets/images/services/door_alignment.png',
                  'detailsImage2': 'assets/images/carpenter/doors.jpg',
                  'detailsDescription':
                      'Adjusting door hinges, locks, handles, or fixing jammed windows. Suitable for minor fixes. Labor charge per fitting or per day depending on number of jobs.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Custom Furniture Making',
          'subServices': [
            {
              'service': 'Wardrobe / Bed / Table Making',
              'details': [
                {
                  'detailsName': 'Custom Wardrobe/Bed/Cabinet Work',
                  'detailsImage1': 'assets/images/services/custom_wardrobe.png',
                  'detailsImage2': 'assets/images/carpenter/wardrobe.png',
                  'detailsDescription':
                      'Furniture crafted as per client\'s design and dimensions. Cost calculated per sq. ft. — ₹900–₹1500 for wardrobes, ₹800–₹1400 for beds and tables. Material can be client-supplied or procured by the carpenter.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Installation & Fittings',
          'subServices': [
            {
              'service': 'Door/Window Installation',
              'details': [
                {
                  'detailsName': 'New Door/Window Fitting',
                  'detailsImage1':
                      'assets/images/services/door_installation.png',
                  'detailsImage2': 'assets/images/carpenter/doors.jpg',
                  'detailsDescription':
                      'Installation of wooden doors or windows with hinges, stoppers, and handles. Charged per unit or as part of a day-based package for multiple fittings.',
                },
              ],
            },
            {
              'service': 'Shelf/Furniture Fittings',
              'details': [
                {
                  'detailsName': 'Wall Shelf & Wooden Fittings',
                  'detailsImage1': 'assets/images/services/shelf_fitting.png',
                  'detailsImage2': 'assets/images/carpenter/wardrobe.png',
                  'detailsDescription':
                      'Mounting shelves, wall hooks, curtain rods, etc. Pricing typically ranges ₹100–₹500 per fitting, or bundled into day labor charges for bulk jobs.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Day-Based Carpenter',
          'subServices': [
            {
              'service': 'Hire for a Day',
              'details': [
                {
                  'detailsName': 'Skilled Carpenter (8 Hours)',
                  'detailsImage1': 'assets/images/services/carpenter_day.png',
                  'detailsImage2': 'assets/images/carpenter/sofa.png',
                  'detailsDescription':
                      'Skilled carpenter available for general tasks like repair, fittings, assembly, or measurements. Day labor rate ranges ₹600 – ₹1200 depending on skill and job type. Tools typically brought by the carpenter.',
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
          'serviceName': 'AC Services',
          'subServices': [
            {
              'service': 'AC Installation',
              'details': [
                {
                  'detailsName': 'Window AC',
                  'detailsImage1': 'assets/images/services/window_ac.png',
                  'detailsImage2': 'assets/images/electrician/ac_window.png',
                  'detailsDescription':
                      'Installation of a window AC unit, including securing the unit in the window frame, sealing gaps, and connecting power safely.',
                },
                {
                  'detailsName': 'Split AC',
                  'detailsImage1': 'assets/images/services/split_ac.png',
                  'detailsImage2': 'assets/images/electrician/ac_split.png',
                  'detailsDescription':
                      'Professional installation of indoor and outdoor split AC units, ensuring proper mounting, refrigerant line connection, and power setup.',
                },
              ],
            },
            {
              'service': 'AC Maintenance',
              'details': [
                {
                  'detailsName': 'General Service (Cleaning, Filters)',
                  'detailsImage1': 'assets/images/services/ac_service.png',
                  'detailsImage2': 'assets/images/electrician/ac_service.png',
                  'detailsDescription':
                      'Routine cleaning of filters, condenser coils, and blower to maintain optimal airflow and prevent dust buildup.',
                },
                {
                  'detailsName': 'Cooling Efficiency Check',
                  'detailsImage1': 'assets/images/services/ac_cooling.png',
                  'detailsImage2': 'assets/images/electrician/ac_cooling.png',
                  'detailsDescription':
                      'Performance evaluation to ensure the AC is cooling effectively and efficiently, identifying potential issues affecting performance.',
                },
                {
                  'detailsName': 'Electrical Component Check',
                  'detailsImage1': 'assets/images/services/ac_component.png',
                  'detailsImage2': 'assets/images/electrician/ac_component.png',
                  'detailsDescription':
                      'Inspection of electrical parts like capacitors, contactors, and wiring to ensure safety and prevent malfunction.',
                },
                {
                  'detailsName': 'AC Gas Filling',
                  'detailsImage1': 'assets/images/services/ac_gas.png',
                  'detailsImage2': 'assets/images/electrician/ac_gas.png',
                  'detailsDescription':
                      'Recharging the refrigerant gas to restore cooling performance and compensate for any leakage or depletion.',
                },
              ],
            },
            {
              'service': 'AC Repair',
              'details': [
                {
                  'detailsName': 'Compressor Repair/Replacement',
                  'detailsImage1': 'assets/images/services/ac_compressor.png',
                  'detailsImage2':
                      'assets/images/electrician/ac_compressor.png',
                  'detailsDescription':
                      'Diagnosing and repairing or replacing faulty AC compressors to restore cooling function and system reliability.',
                },
                {
                  'detailsName': 'Fan Repair',
                  'detailsImage1': 'assets/images/services/ac_fan.png',
                  'detailsImage2': 'assets/images/electrician/ac_fan.png',
                  'detailsDescription':
                      'Repair or replacement of malfunctioning AC fan motors or blades to ensure proper air circulation and unit performance.',
                },
                {
                  'detailsName': 'Leak Repair',
                  'detailsImage1': 'assets/images/services/ac_leak.png',
                  'detailsImage2': 'assets/images/electrician/ac_leak.png',
                  'detailsDescription':
                      'Detection and sealing of refrigerant leaks in coils or pipelines to prevent cooling loss and maintain efficiency.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Washing Machine Services',
          'subServices': [
            {
              'service': 'Washing Machine Installation',
              'details': [
                {
                  'detailsName': 'Front Load Washing Machine',
                  'detailsImage1': 'assets/images/services/front_load_wm.png',
                  'detailsImage2': 'assets/images/electrician/wm_front.jpg',
                  'detailsDescription':
                      'Installation of front load washing machines with proper alignment, water inlet connection, drainage setup, and safety checks.',
                },
                {
                  'detailsName': 'Top Load Washing Machine',
                  'detailsImage1': 'assets/images/services/top_load_wm.png',
                  'detailsImage2': 'assets/images/electrician/wm_top.png',
                  'detailsDescription':
                      'Top load washing machine installation including hose connections, levelling, and checking power and drainage systems.',
                },
              ],
            },
            {
              'service': 'Washing Machine Maintenance',
              'details': [
                {
                  'detailsName': 'Cleaning & Descaling',
                  'detailsImage1': 'assets/images/services/wm_cleaning.png',
                  'detailsImage2': 'assets/images/electrician/wm_cleaning.png',
                  'detailsDescription':
                      'Internal cleaning of drum, gasket, and dispenser areas along with descaling to remove lime and detergent buildup.',
                },
              ],
            },
            {
              'service': 'Washing Machine Repair',
              'details': [
                {
                  'detailsName': 'Drum Repair',
                  'detailsImage1': 'assets/images/services/wm_drum.png',
                  'detailsImage2': 'assets/images/electrician/wm_drum.png',
                  'detailsDescription':
                      'Fixing issues related to noisy, unbalanced, or non-rotating drums caused by wear and tear or faulty components.',
                },
                {
                  'detailsName': 'Motor Repair',
                  'detailsImage1': 'assets/images/services/wm_motor.png',
                  'detailsImage2': 'assets/images/electrician/wm_motor.png',
                  'detailsDescription':
                      'Diagnosis and repair of motor-related problems, including burnt-out motors, belt issues, or reduced spinning power.',
                },
                {
                  'detailsName': 'Water Leakage Issue',
                  'detailsImage1': 'assets/images/services/wm_leak.png',
                  'detailsImage2': 'assets/images/electrician/wm_leak.png',
                  'detailsDescription':
                      'Identifying and fixing leaks from hoses, drum seals, or internal pipes to prevent water damage and restore function.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Fridge Services',
          'subServices': [
            {
              'service': 'Fridge Repair',
              'details': [
                {
                  'detailsName': 'Cooling Issue Repair',
                  'detailsImage1': 'assets/images/services/fridge_cooling.png',
                  'detailsImage2':
                      'assets/images/electrician/fridge_cooling.png',
                  'detailsDescription':
                      'Diagnosis and repair of poor or uneven cooling problems due to faulty compressors, fans, or thermostats.',
                },
                {
                  'detailsName': 'Electrical Circuit Repair',
                  'detailsImage1':
                      'assets/images/services/fridge_electrical.png',
                  'detailsImage2':
                      'assets/images/electrician/fridge_electrical.png',
                  'detailsDescription':
                      'Fixing electrical faults such as damaged wiring, relay issues, or PCB malfunctions affecting fridge performance.',
                },
                {
                  'detailsName': 'Door Seal Replacement',
                  'detailsImage1': 'assets/images/services/fridge_seal.png',
                  'detailsImage2': 'assets/images/electrician/fridge_seal.png',
                  'detailsDescription':
                      'Replacement of worn-out or loose door gaskets to ensure proper sealing and energy-efficient cooling.',
                },
              ],
            },
            {
              'service': 'Fridge Maintenance',
              'details': [
                {
                  'detailsName': 'Cleaning (Evaporator, Condenser Coils, etc.)',
                  'detailsImage1': 'assets/images/services/fridge_cleaning.png',
                  'detailsImage2':
                      'assets/images/electrician/fridge_cleaning.png',
                  'detailsDescription':
                      'Cleaning of evaporator and condenser coils, vents, and compartments to improve cooling performance and hygiene.',
                },
                {
                  'detailsName': 'Defrosting Issues',
                  'detailsImage1': 'assets/images/services/fridge_defrost.png',
                  'detailsImage2':
                      'assets/images/electrician/fridge_defrost.png',
                  'detailsDescription':
                      'Resolving defrosting system problems including faulty timers, heaters, or sensors that cause ice buildup.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Fan Services',
          'subServices': [
            {
              'service': 'Fan Installation',
              'details': [
                {
                  'detailsName': 'Ceiling Fan',
                  'detailsImage1': 'assets/images/services/ceiling_fan.png',
                  'detailsImage2': 'assets/images/electrician/fan.png',
                  'detailsDescription':
                      'Installation of ceiling fans including mounting, wiring, and balancing for optimal airflow.',
                },
              ],
            },
            {
              'service': 'Fan Repair',
              'details': [
                {
                  'detailsName': 'Motor Repair',
                  'detailsImage1': 'assets/images/services/fan_motor.png',
                  'detailsImage2': 'assets/images/electrician/fan_motors.png',
                  'detailsDescription':
                      'Repairing or replacing faulty fan motors to restore functionality and performance.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Switch Board Services',
          'subServices': [
            {
              'service': 'Switch Board Installation',
              'details': [
                {
                  'detailsName': 'Switch Board Installation/Replacement',
                  'detailsImage1':
                      'assets/images/services/switch_board_install.png',
                  'detailsImage2': 'assets/images/electrician/switch_board.png',
                  'detailsDescription':
                      'Installation of new switch boards with proper wiring, grounding, and safety measures.',
                },
              ],
            },
            {
              'service': 'Switch Board Repair',
              'details': [
                {
                  'detailsName': 'Faulty Switch Repair',
                  'detailsImage1': 'assets/images/services/switch_repair.png',
                  'detailsImage2': 'assets/images/electrician/switch.png',
                  'detailsDescription':
                      'Repairing faulty switches or connections within the switch board to restore electrical flow.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Book a Visit',
          'subServices': [
            {
              'service': 'Book a Visit',
              'details': [
                {
                  'detailsName': 'Book a Visit',
                  'detailsImage1': 'assets/images/services/book_visit.png',
                  'detailsImage2': 'assets/images/electrician/electrician.png',
                  'detailsDescription':
                      'Schedule a visit from a qualified electrician for any electrical work, including installations, repairs, or maintenance tasks. The electrician will assess the situation and provide solutions based on your needs.',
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
          'serviceName': 'House Cleaning',
          'subServices': [
            {
              'service': 'House Cleaning',
              'details': [
                {
                  'detailsName': 'One-Time Cleaning',
                  'detailsImage1':
                      'assets/images/services/one_time_cleaning.png',
                  'detailsImage2': 'assets/images/househelp/house_cleaning.png',
                  'detailsDescription':
                      'Use case: Customer needs househelp for a day (like post-party cleaning, heavy work). Pricing is for single task like house cleaning, dish washing etc.',
                },
                {
                  'detailsName': 'Cleaning Trial - 7 Days',
                  'detailsImage1': 'assets/images/services/cleaning_trial.png',
                  'detailsImage2': 'assets/images/househelp/house_cleaning.png',
                  'detailsDescription':
                      'Use case: Customer wants to try before committing to a full month. Trial period may be slightly higher than daily rate',
                },
                {
                  'detailsName': 'Monthly Booking - 1 Month',
                  'detailsImage1':
                      'assets/images/services/monthly_cleaning.png',
                  'detailsImage2': 'assets/images/househelp/house_cleaning.png',
                  'detailsDescription':
                      'Use case: Regular cleaning with the flexibility of a monthly commitment. Offers better value than daily or weekly bookings, with consistent scheduling and service quality.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Dish Washing',
          'subServices': [
            {
              'service': 'Dish Washing',
              'details': [
                {
                  'detailsName': 'One-Time Dish Washing',
                  'detailsImage1': 'assets/images/services/one_time_dish.png',
                  'detailsImage2': 'assets/images/househelp/dish_washing.jpg',
                  'detailsDescription':
                      'Use case: Customer needs help with dishwashing for a specific occasion or single task. Ensures dishes are thoroughly cleaned and sanitized to maintain kitchen hygiene.',
                },
                {
                  'detailsName': 'Monthly Dish Washing - 1 Month',
                  'detailsImage1': 'assets/images/services/monthly_dish.png',
                  'detailsImage2': 'assets/images/househelp/dish_washing.jpg',
                  'detailsDescription':
                      'Use case: Regular dishwashing service on a monthly commitment. Offers better value and consistency in kitchen cleanliness and hygiene.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Cooking',
          'subServices': [
            {
              'service': 'Cooking',
              'details': [
                {
                  'detailsName': 'One-Time Cooking',
                  'detailsImage1':
                      'assets/images/services/one_time_cooking.png',
                  'detailsImage2': 'assets/images/househelp/cooking.jpg',
                  'detailsDescription':
                      'Use case: Customer needs hygienic meal preparation for a specific day or event. Ideal for busy days or special occasions.',
                },
                {
                  'detailsName': 'Monthly Cooking - 1 Month',
                  'detailsImage1': 'assets/images/services/monthly_cooking.png',
                  'detailsImage2': 'assets/images/househelp/cooking.jpg',
                  'detailsDescription':
                      'Use case: Daily meal preparation with monthly commitment. Ensures hygienic, timely meals and well-maintained kitchen space.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Bathroom Cleaning',
          'subServices': [
            {
              'service': 'Bathroom Cleaning',
              'details': [
                {
                  'detailsName': 'One-Time Bathroom Cleaning',
                  'detailsImage1':
                      'assets/images/services/one_time_bathroom.png',
                  'detailsImage2': 'assets/images/househelp/bathroom.jpg',
                  'detailsDescription':
                      'Use case: Customer needs a deep clean of bathroom for one-time need such as guest arrival or post-event cleaning.',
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
          'serviceName': 'Painting & Flooring',
          'subServices': [
            {
              'service': 'Wall Painting',
              'details': [
                {
                  'detailsName': 'Wall Painting',
                  'detailsImage1': 'assets/images/services/wall_painting.png',
                  'detailsImage2': 'assets/images/painter/room_painting.png',
                  'detailsDescription':
                      'Use case: Ideal for customers looking to repaint their entire home. A skilled house painter ensures a smooth, even finish, uses high-quality paints, and delivers long-lasting results that protect surfaces from wear and weather damage.',
                },
              ],
            },
            {
              'service': 'Tiling Work',
              'details': [
                {
                  'detailsName': 'Wall/Floor Tile Installation',
                  'detailsImage1': 'assets/images/services/tiling.png',
                  'detailsImage2': 'assets/images/painter/tile.png',
                  'detailsDescription':
                      'Installation of tiles on bathroom walls, kitchen backsplashes, or floors. Includes surface preparation, alignment, cutting, and grouting for a clean and durable finish. Pricing will be taken for Tiling a 15x15 ft room (labor only).',
                },
              ],
            },
            {
              'service': 'Marble Flooring',
              'details': [
                {
                  'detailsName': 'Marble Floor Installation',
                  'detailsImage1': 'assets/images/services/marble_flooring.png',
                  'detailsImage2': 'assets/images/painter/marble.png',
                  'detailsDescription':
                      'Installation of marble slabs on floors in residential or commercial spaces. Includes surface preparation, precise leveling, cutting, and polishing for a smooth, luxurious finish. Pricing will be taken for laying marble in a 15x15 ft room (labor only).',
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
          'serviceName': 'Tap Services',
          'subServices': [
            {
              'service': 'Tap Installation/Repair',
              'details': [
                {
                  'detailsName': 'New Tap Fitting',
                  'detailsImage1': 'assets/images/services/new_tap.png',
                  'detailsImage2': 'assets/images/plumber/tap_fitting.png',
                  'detailsDescription':
                      'Installation of new taps in kitchen, bathroom, or utility areas. Includes connection to existing water lines and sealing. Charged per fitting or part of day-based work.',
                },
                {
                  'detailsName': 'Leaking Tap Repair',
                  'detailsImage1': 'assets/images/services/leaking_tap.png',
                  'detailsImage2': 'assets/images/plumber/leak_tap.png',
                  'detailsDescription':
                      'Fixing dripping or loose taps due to washer damage, corrosion, or faulty installation. Pricing ₹100–₹300 per repair or bundled under day labor.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Pipe & Leakage Work',
          'subServices': [
            {
              'service': 'Pipe Leakage Repair',
              'details': [
                {
                  'detailsName': 'Leak Detection & Sealing',
                  'detailsImage1': 'assets/images/services/leak_detection.png',
                  'detailsImage2': 'assets/images/plumber/pipe_fitting.png',
                  'detailsDescription':
                      'Identifying and repairing leaks in PVC, GI, or CPVC pipelines using sealant or part replacements. Charged per leak point or by hour/day if multiple leaks exist.',
                },
              ],
            },
            {
              'service': 'New Pipe Installation',
              'details': [
                {
                  'detailsName': 'Water Line Setup / Extension',
                  'detailsImage1': 'assets/images/services/new_pipe.png',
                  'detailsImage2': 'assets/images/plumber/house_plumbing.png',
                  'detailsDescription':
                      'Laying new water pipelines or extending connections in kitchen/bathroom. Pricing based on pipe length, fittings used, and labor time.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Bathroom Plumbing',
          'subServices': [
            {
              'service': 'Western/Indian Toilet Flush Installation',
              'details': [
                {
                  'detailsName': 'Western/Indian Toilet Setup',
                  'detailsImage1': 'assets/images/services/toilet_setup.png',
                  'detailsImage2': 'assets/images/plumber/west_toilet.png',
                  'detailsDescription':
                      'Installation of toilet units, flush tanks (manual/automatic), and pipe connections. Charged per unit ₹500–₹1200 depending on model and fittings.',
                },
              ],
            },
            {
              'service': 'Shower, Jet, and Mixer Fitting',
              'details': [
                {
                  'detailsName': 'Bath Fittings Installation',
                  'detailsImage1': 'assets/images/services/shower_fitting.png',
                  'detailsImage2': 'assets/images/plumber/shower.png',
                  'detailsDescription':
                      'Installation of showers, health faucets, hand sprays, and mixer taps. Charges based on per item or included in day-based rate.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Water Tank Services',
          'subServices': [
            {
              'service': 'Water Tank Installation',
              'details': [
                {
                  'detailsName': 'Overhead Water Tank Setup',
                  'detailsImage1':
                      'assets/images/services/water_tank_setup.png',
                  'detailsImage2': 'assets/images/plumber/water_tank.png',
                  'detailsDescription':
                      'Installation of plastic or cement water tanks with inlet/outlet pipe fitting and float valve setup. Per tank charge based on size and pipe complexity.',
                },
              ],
            },
          ],
        },
        {
          'serviceName': 'Day-Based Plumber',
          'subServices': [
            {
              'service': 'Hire Plumber for a Day',
              'details': [
                {
                  'detailsName': 'Skilled Plumber (8 Hours)',
                  'detailsImage1': 'assets/images/services/day_plumber.png',
                  'detailsImage2': 'assets/images/plumber/bathroom_fitting.png',
                  'detailsDescription':
                      'Hire a plumber for a full day (8 hours) for multiple tasks including fittings, repairs, or installations. Charges range from ₹600 to ₹1000 per day depending on job type and experience.',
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
              'service': 'Katha Pooja',
              'details': [
                {
                  'detailsName': 'Katha Pooja',
                  'detailsImage1': 'assets/images/services/katha_pooja.png',
                  'detailsImage2': 'assets/images/priest/katha_pooja.png',
                  'detailsDescription':
                      'Use case: Katha Pooja is a devotional ritual involving the narration of sacred scriptures, prayers, and offerings. It is performed to invoke divine blessings, spiritual well-being, and inner peace in homes and gatherings.',
                },
              ],
            },
            {
              'service': 'Rudrabhishek Pooja',
              'details': [
                {
                  'detailsName': 'Rudrabhishek Pooja',
                  'detailsImage1': 'assets/images/services/rudrabhishek.png',
                  'detailsImage2': 'assets/images/priest/rudra_pooja.png',
                  'detailsDescription':
                      'Use case: Rudrabhishek is a powerful Vedic pooja dedicated to Lord Shiva. It involves offerings and mantra chanting to seek protection, good health, prosperity, and removal of negative energies.',
                },
              ],
            },
            {
              'service': 'Shanti Paath',
              'details': [
                {
                  'detailsName': 'Shanti Paath',
                  'detailsImage1': 'assets/images/services/shanti_paath.png',
                  'detailsImage2': 'assets/images/priest/shanti_paath.png',
                  'detailsDescription':
                      'Use case: Shanti Paath is a peace invocation ritual involving recitation of the Shanti mantra. It helps calm the environment, brings mental clarity, and promotes positive spiritual vibrations in the space.',
                },
              ],
            },
            {
              'service': 'Shaadi Pooja',
              'details': [
                {
                  'detailsName': 'Wedding Rituals & Pooja',
                  'detailsImage1': 'assets/images/services/shaadi_pooja.png',
                  'detailsImage2': 'assets/images/priest/shaadi.png',
                  'detailsDescription':
                      'Traditional Hindu wedding rituals including Ganesh Sthapana, Mandap Pooja, Kanyadaan, Havan, and Mangal Pheras performed by a qualified priest to ensure sacredness and divine blessings for the couple.',
                },
              ],
            },
            {
              'service': 'Sundar Kand Paath',
              'details': [
                {
                  'detailsName': 'Sundar Kand Recitation',
                  'detailsImage1': 'assets/images/services/sundar_kand.png',
                  'detailsImage2': 'assets/images/priest/sundar_kaand.png',
                  'detailsDescription':
                      'A spiritual recitation of the Sundar Kand chapter from the Ramayana, invoking Lord Hanuman\'s blessings for strength, protection, and the removal of obstacles and negativity from life and home.',
                },
              ],
            },
            {
              'service': 'Grihpravesh Pooja',
              'details': [
                {
                  'detailsName': 'New Home Ceremony',
                  'detailsImage1': 'assets/images/services/grihpravesh.png',
                  'detailsImage2': 'assets/images/priest/grihpravesh_pooja.png',
                  'detailsDescription':
                      'Use case: Grihpravesh is performed when entering a new home to purify the space and invite blessings. Ensures a positive start in the new house, with prosperity, happiness, and divine protection.',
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
                  'detailsImage2': 'assets/images/tutor/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
                {
                  'detailsName': 'Class 2',
                  'detailsImage1': 'assets/images/services/class2.png',
                  'detailsImage2': 'assets/images/tutor/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 to 2 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
                {
                  'detailsName': 'Class 3',
                  'detailsImage1': 'assets/images/services/class3.png',
                  'detailsImage2': 'assets/images/tutor/first_class.png',
                  'detailsDescription':
                      'Education in classes 1 to 2 builds foundational skills in language, math, and motor development. It fosters curiosity, confidence, and sets the stage for lifelong learning.',
                },
                {
                  'detailsName': 'Class 4',
                  'detailsImage1': 'assets/images/services/class4.png',
                  'detailsImage2': 'assets/images/tutor/first_class.png',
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
                  'detailsImage2': 'assets/images/tutor/third_class.jpg',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
                {
                  'detailsName': 'Class 6',
                  'detailsImage1': 'assets/images/services/class6.png',
                  'detailsImage2': 'assets/images/tutor/third_class.jpg',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
                {
                  'detailsName': 'Class 7',
                  'detailsImage1': 'assets/images/services/class7.png',
                  'detailsImage2': 'assets/images/tutor/third_class.jpg',
                  'detailsDescription':
                      'Focuses on reading, writing, and mathematics. Strengthens core academic skills, boosts cognitive development, and prepares students for upper primary education.',
                },
                {
                  'detailsName': 'Class 8',
                  'detailsImage1': 'assets/images/services/class8.png',
                  'detailsImage2': 'assets/images/tutor/third_class.jpg',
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
                  'detailsImage1': 'assets/images/services/class9_science.png',
                  'detailsImage2': 'assets/images/tutor/tenth_class_s.png',
                  'detailsDescription':
                      'Focuses on physics, chemistry, biology, and environmental science. Builds strong conceptual clarity, supports exam preparation, and lays the groundwork for higher studies in science.',
                },
                {
                  'detailsName': 'Class 9 (Maths)',
                  'detailsImage1': 'assets/images/services/class9_maths.png',
                  'detailsImage2': 'assets/images/tutor/tenth_class_m.png',
                  'detailsDescription':
                      'Focuses on algebra, geometry, and basic calculus. Builds strong mathematical foundation, enhances problem-solving skills, and prepares for advanced mathematics.',
                },
                {
                  'detailsName': 'Class 10 (Science)',
                  'detailsImage1': 'assets/images/services/class10_science.png',
                  'detailsImage2': 'assets/images/tutor/tenth_class_s.png',
                  'detailsDescription':
                      'Focuses on physics, chemistry, biology, and environmental science. Builds strong conceptual clarity, supports exam preparation, and lays the groundwork for higher studies in science.',
                },
                {
                  'detailsName': 'Class 10 (Maths)',
                  'detailsImage1': 'assets/images/services/class10_maths.png',
                  'detailsImage2': 'assets/images/tutor/tenth_class_m.png',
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
