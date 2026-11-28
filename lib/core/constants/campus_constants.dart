import '../../models/section_model.dart';
import '../../models/location_model.dart';
import '../../models/waypoint_model.dart';

class CampusConstants {
  // COMSATS University Islamabad, Wah Campus base coordinates
  // Lat: 33.7845° N, Lng: 72.8228° E (Wah Cantt)
  static const double comsatsWahLat = 33.7845;
  static const double comsatsWahLng = 72.8228;

  // Predefined Simulated Starting Points for Indoor Demo (SRS Requirement)
  static final Map<String, WaypointModel> simulatedStartingPoints = {
    'Campus Main Gate': WaypointModel(
      lat: 33.78385,
      lng: 72.82215,
      label: 'Campus Main Gate (Security Checkpost)',
    ),
    'Admin Block Entrance': WaypointModel(
      lat: 33.78420,
      lng: 72.82260,
      label: 'Admin Block Entrance (Foyer)',
    ),
    'Student Service Center': WaypointModel(
      lat: 33.78465,
      lng: 72.82310,
      label: 'Student Service Center Plaza',
    ),
  };

  // At least 6 sections according to competition criteria
  static final List<SectionModel> initialSections = [
    SectionModel(
      id: 'sec_academic_blocks',
      name: 'Academic Blocks',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    SectionModel(
      id: 'sec_laboratories',
      name: 'Laboratories',
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    SectionModel(
      id: 'sec_departments',
      name: 'Academic Departments',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    SectionModel(
      id: 'sec_administration',
      name: 'Administration & Services',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    SectionModel(
      id: 'sec_campus_facilities',
      name: 'Campus Facilities',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    SectionModel(
      id: 'sec_food_sports',
      name: 'Cafeteria & Sports Complex',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  static final List<LocationModel> initialLocations = [
    // 1. Academic Blocks
    LocationModel(
      id: 'loc_cs_101',
      sectionId: 'sec_academic_blocks',
      sectionName: 'Academic Blocks',
      name: 'CS-101 Lecture Hall',
      buildingFloor: 'CS Block — 1st Floor',
      roomDescription: 'Introductory Computing Lecture Hall, North Wing',
      latitude: 33.78470,
      longitude: 72.82295,
      teacherName: 'Dr. Tariq Mahmood (HOD CS)',
      searchKeywords: [
        'cs101',
        'lecture hall',
        'computer science',
        'first floor',
      ],
      routeWaypoints: [
        WaypointModel(
          lat: 33.78400,
          lng: 72.82230,
          label: 'Main Boulevard Walkway',
        ),
        WaypointModel(
          lat: 33.78435,
          lng: 72.82265,
          label: 'CS Block West Entry',
        ),
        WaypointModel(
          lat: 33.78460,
          lng: 72.82285,
          label: 'Ground Floor Corridor',
        ),
        WaypointModel(
          lat: 33.78470,
          lng: 72.82295,
          label: 'Staircase to CS-101',
        ),
      ],
      directionSteps: [
        'Start at Campus Gate and proceed north along the central avenue.',
        'Turn slightly right towards CS Block entrance walkway.',
        'Enter through the main glass revolving door of the CS Block.',
        'Walk past the department reception desk and take the immediate right corridor.',
        'CS-101 is located directly opposite the faculty lounge on the left.',
      ],
    ),
    LocationModel(
      id: 'loc_cs_204',
      sectionId: 'sec_academic_blocks',
      sectionName: 'Academic Blocks',
      name: 'CS-204 Theory Hall',
      buildingFloor: 'CS Block — 2nd Floor',
      roomDescription: 'Senior Computing Theory Classroom, East Wing',
      latitude: 33.78485,
      longitude: 72.82320,
      teacherName: 'Engr. Sarah Khan',
      searchKeywords: [
        'cs204',
        'second floor',
        'software engineering',
        'theory',
      ],
      routeWaypoints: [
        WaypointModel(lat: 33.78400, lng: 72.82230, label: 'Central Walkway'),
        WaypointModel(
          lat: 33.78440,
          lng: 72.82270,
          label: 'CS Block North Stairs',
        ),
        WaypointModel(
          lat: 33.78475,
          lng: 72.82300,
          label: '2nd Floor Hallway Junction',
        ),
        WaypointModel(lat: 33.78485, lng: 72.82320, label: 'Room 204 Entrance'),
      ],
      directionSteps: [
        'Head north from starting point towards the academic complex.',
        'Enter CS Block and take the central staircase up to the 2nd Floor.',
        'Turn left at the top of the stairs into the East Wing hallway.',
        'Walk 25 meters down the corridor; Room CS-204 is the second door on your right.',
      ],
    ),

    // 2. Laboratories
    LocationModel(
      id: 'loc_ai_lab',
      sectionId: 'sec_laboratories',
      sectionName: 'Laboratories',
      name: 'AI & Robotics Lab',
      buildingFloor: 'Engineering Complex — Ground Floor',
      roomDescription:
          'Artificial Intelligence, Deep Learning & Robotics Research Center',
      latitude: 33.78510,
      longitude: 72.82350,
      teacherName: 'Dr. Muhammad Usman (AI Lead)',
      searchKeywords: [
        'ai lab',
        'robotics',
        'machine learning',
        'gpu workstation',
      ],
      routeWaypoints: [
        WaypointModel(
          lat: 33.78410,
          lng: 72.82240,
          label: 'Central Plaza Fountain',
        ),
        WaypointModel(
          lat: 33.78460,
          lng: 72.82290,
          label: 'Engineering Block Arch',
        ),
        WaypointModel(lat: 33.78495, lng: 72.82330, label: 'Tech Lab Corridor'),
        WaypointModel(
          lat: 33.78510,
          lng: 72.82350,
          label: 'AI Lab Biometric Door',
        ),
      ],
      directionSteps: [
        'Walk through the central lawn towards the Engineering Complex.',
        'Enter the Engineering wing ground level glass entrance.',
        'Follow signs pointing towards Advanced Technology Research Labs.',
        'The AI & Robotics Lab is the secured double-door facility at the end of the wing.',
      ],
    ),
    LocationModel(
      id: 'loc_se_lab',
      sectionId: 'sec_laboratories',
      sectionName: 'Laboratories',
      name: 'Software Engineering Lab',
      buildingFloor: 'CS Block — Ground Floor (G-08)',
      roomDescription:
          'Equipped with 60 High-Performance Workstations for Development & Testing',
      latitude: 33.78475,
      longitude: 72.82270,
      teacherName: 'Prof. Asim Farooq',
      searchKeywords: [
        'se lab',
        'software engineering',
        'computer lab',
        'programming lab',
      ],
      routeWaypoints: [
        WaypointModel(lat: 33.78400, lng: 72.82230, label: 'Main Walkway'),
        WaypointModel(
          lat: 33.78435,
          lng: 72.82260,
          label: 'CS Block West Foyer',
        ),
        WaypointModel(
          lat: 33.78475,
          lng: 72.82270,
          label: 'Lab G-08 Glass Entrance',
        ),
      ],
      directionSteps: [
        'Proceed into CS Block ground floor.',
        'Take an immediate left from the central foyer.',
        'Software Engineering Lab (G-08) is the large glass lab room directly ahead.',
      ],
    ),

    // 3. Academic Departments
    LocationModel(
      id: 'loc_cs_dept',
      sectionId: 'sec_departments',
      sectionName: 'Academic Departments',
      name: 'Department of Computer Science',
      buildingFloor: 'CS Block — Ground Floor',
      roomDescription:
          'Faculty offices, student coordination desk, and chairperson secretariat',
      latitude: 33.78460,
      longitude: 72.82280,
      teacherName: 'Dr. Tariq Mahmood (HOD)',
      searchKeywords: ['hod', 'cs department', 'chairperson', 'faculty'],
      routeWaypoints: [
        WaypointModel(lat: 33.78400, lng: 72.82230, label: 'Main Boulevard'),
        WaypointModel(lat: 33.78440, lng: 72.82265, label: 'CS Block Foyer'),
        WaypointModel(
          lat: 33.78460,
          lng: 72.82280,
          label: 'HOD Office Reception',
        ),
      ],
      directionSteps: [
        'Enter CS Block through main entrance.',
        'The Department Secretariat is immediately on the right wing.',
      ],
    ),
    LocationModel(
      id: 'loc_ee_dept',
      sectionId: 'sec_departments',
      sectionName: 'Academic Departments',
      name: 'Department of Electrical Engineering',
      buildingFloor: 'EE Block — 1st Floor',
      roomDescription:
          'Faculty offices, telecommunication & power engineering division',
      latitude: 33.78520,
      longitude: 72.82310,
      teacherName: 'Dr. Faisal Riaz',
      searchKeywords: ['ee', 'electrical engineering', 'faculty', 'telecom'],
      routeWaypoints: [
        WaypointModel(lat: 33.78410, lng: 72.82250, label: 'Central Walkway'),
        WaypointModel(lat: 33.78480, lng: 72.82290, label: 'EE Block Foyer'),
        WaypointModel(
          lat: 33.78520,
          lng: 72.82310,
          label: 'EE Department Office',
        ),
      ],
      directionSteps: [
        'Walk towards the Engineering quadrangle.',
        'Enter EE Block and take the stairs to the 1st floor.',
      ],
    ),

    // 4. Administration & Services
    LocationModel(
      id: 'loc_director_office',
      sectionId: 'sec_administration',
      sectionName: 'Administration & Services',
      name: 'Campus Director Secretariat',
      buildingFloor: 'Admin Block — Executive Wing (1st Floor)',
      roomDescription: 'Principal Executive Office & Conference Boardroom',
      latitude: 33.78430,
      longitude: 72.82265,
      teacherName: 'Director Office Secretariat',
      searchKeywords: ['director', 'executive', 'admin', 'principal'],
      routeWaypoints: [
        WaypointModel(
          lat: 33.78390,
          lng: 72.82220,
          label: 'Main Gate Boulevard',
        ),
        WaypointModel(lat: 33.78420, lng: 72.82260, label: 'Admin Block Porch'),
        WaypointModel(
          lat: 33.78430,
          lng: 72.82265,
          label: 'Executive Wing Stairs',
        ),
      ],
      directionSteps: [
        'Enter the iconic Admin Block directly opposite the campus main lawn.',
        'Proceed up the central executive staircase to the 1st Floor.',
        'The Director Secretariat is on the right.',
      ],
    ),
    LocationModel(
      id: 'loc_registrar',
      sectionId: 'sec_administration',
      sectionName: 'Administration & Services',
      name: 'Admissions & Student Affairs Office',
      buildingFloor: 'Admin Block — Ground Floor',
      roomDescription:
          'Fee collection, admissions facilitation, student records and verification',
      latitude: 33.78415,
      longitude: 72.82255,
      teacherName: 'Student Affairs In-charge',
      searchKeywords: ['admissions', 'fee', 'student affairs', 'registrar'],
      routeWaypoints: [
        WaypointModel(lat: 33.78390, lng: 72.82220, label: 'Main Entrance'),
        WaypointModel(
          lat: 33.78415,
          lng: 72.82255,
          label: 'Student Affairs Windows',
        ),
      ],
      directionSteps: [
        'From Main Gate, walk directly to Admin Block ground floor right entrance.',
      ],
    ),

    // 5. Campus Facilities
    LocationModel(
      id: 'loc_cs_dept',
      sectionId: 'sec_departments',
      sectionName: 'Academic Departments',
      name: 'Department of Computer Science',
      buildingFloor: 'CS Block — Ground Floor',
      roomDescription:
          'Faculty offices, student coordination desk, and chairperson secretariat',
      latitude: 33.78460,
      longitude: 72.82280,
      teacherName: 'Dr. Tariq Mahmood (HOD)',
      searchKeywords: ['hod', 'cs department', 'chairperson', 'faculty'],
      routeWaypoints: [
        WaypointModel(lat: 33.78400, lng: 72.82230, label: 'Main Boulevard'),
        WaypointModel(lat: 33.78440, lng: 72.82265, label: 'CS Block Foyer'),
        WaypointModel(
          lat: 33.78460,
          lng: 72.82280,
          label: 'HOD Office Reception',
        ),
      ],
      directionSteps: [
        'Enter CS Block through main entrance.',
        'The Department Secretariat is immediately on the right wing.',
      ],
    ),
    LocationModel(
      id: 'loc_ee_dept',
      sectionId: 'sec_departments',
      sectionName: 'Academic Departments',
      name: 'Department of Electrical Engineering',
      buildingFloor: 'EE Block — 1st Floor',
      roomDescription:
          'Faculty offices, telecommunication & power engineering division',
      latitude: 33.78520,
      longitude: 72.82310,
      teacherName: 'Dr. Faisal Riaz',
      searchKeywords: ['ee', 'electrical engineering', 'faculty', 'telecom'],
      routeWaypoints: [
        WaypointModel(lat: 33.78410, lng: 72.82250, label: 'Central Walkway'),
        WaypointModel(lat: 33.78480, lng: 72.82290, label: 'EE Block Foyer'),
        WaypointModel(
          lat: 33.78520,
          lng: 72.82310,
          label: 'EE Department Office',
        ),
      ],
      directionSteps: [
        'Walk towards the Engineering quadrangle.',
        'Enter EE Block and take the stairs to the 1st floor.',
      ],
    ),

    // 4. Administration & Services
    LocationModel(
      id: 'loc_director_office',
      sectionId: 'sec_administration',
      sectionName: 'Administration & Services',
      name: 'Campus Director Secretariat',
      buildingFloor: 'Admin Block — Executive Wing (1st Floor)',
      roomDescription: 'Principal Executive Office & Conference Boardroom',
      latitude: 33.78430,
      longitude: 72.82265,
      teacherName: 'Director Office Secretariat',
      searchKeywords: ['director', 'executive', 'admin', 'principal'],
      routeWaypoints: [
        WaypointModel(
          lat: 33.78390,
          lng: 72.82220,
          label: 'Main Gate Boulevard',
        ),
        WaypointModel(lat: 33.78420, lng: 72.82260, label: 'Admin Block Porch'),
        WaypointModel(
          lat: 33.78430,
          lng: 72.82265,
          label: 'Executive Wing Stairs',
        ),
      ],
      directionSteps: [
        'Enter the iconic Admin Block directly opposite the campus main lawn.',
        'Proceed up the central executive staircase to the 1st Floor.',
        'The Director Secretariat is on the right.',
      ],
    ),
    LocationModel(
      id: 'loc_registrar',
      sectionId: 'sec_administration',
      sectionName: 'Administration & Services',
      name: 'Admissions & Student Affairs Office',
      buildingFloor: 'Admin Block — Ground Floor',
      roomDescription:
          'Fee collection, admissions facilitation, student records and verification',
      latitude: 33.78415,
      longitude: 72.82255,
      teacherName: 'Student Affairs In-charge',
      searchKeywords: ['admissions', 'fee', 'student affairs', 'registrar'],
      routeWaypoints: [
        WaypointModel(lat: 33.78390, lng: 72.82220, label: 'Main Entrance'),
        WaypointModel(
          lat: 33.78415,
          lng: 72.82255,
          label: 'Student Affairs Windows',
        ),
      ],
      directionSteps: [
        'From Main Gate, walk directly to Admin Block ground floor right entrance.',
      ],
    ),

    // 5. Campus Facilities
    LocationModel(
      id: 'loc_library',
      sectionId: 'sec_campus_facilities',
      sectionName: 'Campus Facilities',
      name: 'Central Campus Library',
      buildingFloor: 'Library Building — 2 Levels',
      roomDescription:
          'Digital catalog, quiet study carrels, journal section & book issuance',
      latitude: 33.78530,
      longitude: 72.82220,
      teacherName: 'Chief Librarian Office',
      searchKeywords: [
        'library',
        'books',
        'quiet study',
        'digital library',
        'issuance',
      ],
      routeWaypoints: [
        WaypointModel(
          lat: 33.78410,
          lng: 72.82220,
          label: 'West Campus Avenue',
        ),
        WaypointModel(
          lat: 33.78470,
          lng: 72.82215,
          label: 'Library Green Lawn',
        ),
        WaypointModel(
          lat: 33.78510,
          lng: 72.82218,
          label: 'Library Outer Ramp',
        ),
        WaypointModel(
          lat: 33.78530,
          lng: 72.82220,
          label: 'Library Turnstiles',
        ),
      ],
      directionSteps: [
        'Walk west towards the peaceful academic quadrangle.',
        'Follow the pedestrian brick pathway leading to the Central Library dome.',
        'Walk up the access ramp and enter through the RFID electronic turnstiles.',
      ],
    ),
    LocationModel(
      id: 'loc_auditorium',
      sectionId: 'sec_campus_facilities',
      sectionName: 'Campus Facilities',
      name: 'Main Auditorium & Convention Hall',
      buildingFloor: 'Convention Complex — Ground Floor',
      roomDescription:
          '1000-seat amphitheater for VisioSpark events, conferences & seminars',
      latitude: 33.78390,
      longitude: 72.82360,
      teacherName: 'Events & Protocol Directorate',
      searchKeywords: [
        'auditorium',
        'visiospark',
        'event hall',
        'seminar',
        'conference',
      ],
      routeWaypoints: [
        WaypointModel(lat: 33.78390, lng: 72.82250, label: 'East Boulevard'),
        WaypointModel(
          lat: 33.78390,
          lng: 72.82310,
          label: 'Auditorium Plaza Stairs',
        ),
        WaypointModel(
          lat: 33.78390,
          lng: 72.82360,
          label: 'Grand Lobby Entrance',
        ),
      ],
      directionSteps: [
        'From the main gate, take the wide east pathway along the auditorium gardens.',
        'Ascend the ceremonial front steps of the Convention Complex.',
        'Enter through the central double doors into the main auditorium foyer.',
      ],
    ),

    // 6. Cafeteria & Sports Complex
    LocationModel(
      id: 'loc_cafeteria',
      sectionId: 'sec_food_sports',
      sectionName: 'Cafeteria & Sports Complex',
      name: 'Central Student Cafeteria',
      buildingFloor: 'Student Amenities Center — Ground Floor',
      roomDescription:
          'Dining hall, tea bar, student seating plaza, and tuck shop',
      latitude: 33.78490,
      longitude: 72.82190,
      teacherName: 'Student Cafeteria Management',
      searchKeywords: ['cafeteria', 'food', 'lunch', 'tea', 'dining'],
      routeWaypoints: [
        WaypointModel(lat: 33.78410, lng: 72.82220, label: 'West Pathway'),
        WaypointModel(lat: 33.78460, lng: 72.82200, label: 'Amenities Court'),
        WaypointModel(
          lat: 33.78490,
          lng: 72.82190,
          label: 'Cafeteria Main Entrance',
        ),
      ],
      directionSteps: [
        'Head towards the west campus court behind the library lawn.',
        'Enter through the glass arches of the Student Amenities Center.',
      ],
    ),
    LocationModel(
      id: 'loc_sports_ground',
      sectionId: 'sec_food_sports',
      sectionName: 'Cafeteria & Sports Complex',
      name: 'Sports Complex & Cricket Ground',
      buildingFloor: 'Outdoor Campus Pavilion',
      roomDescription:
          'Cricket field, basketball court, gymnasium and athletics track',
      latitude: 33.78560,
      longitude: 72.82380,
      teacherName: 'Directorate of Physical Education',
      searchKeywords: ['sports', 'cricket', 'gym', 'ground', 'basketball'],
      routeWaypoints: [
        WaypointModel(lat: 33.78420, lng: 72.82270, label: 'North Walkway'),
        WaypointModel(lat: 33.78500, lng: 72.82340, label: 'Sports Arena Gate'),
        WaypointModel(lat: 33.78560, lng: 72.82380, label: 'Pavilion Entrance'),
      ],
      directionSteps: [
        'Follow the north-east perimeter road towards the campus pavilion.',
        'The sports complex entrance is directly ahead.',
      ],
    ),

    // 6. Cafeteria & Sports Complex
    LocationModel(
      id: 'loc_cafeteria',
      sectionId: 'sec_food_sports',
      sectionName: 'Cafeteria & Sports Complex',
      name: 'Central Student Cafeteria',
      buildingFloor: 'Student Amenities Center — Ground Floor',
      roomDescription:
          'Dining hall, tea bar, student seating plaza, and tuck shop',
      latitude: 33.78490,
      longitude: 72.82190,
      teacherName: 'Student Cafeteria Management',
      searchKeywords: ['cafeteria', 'food', 'lunch', 'tea', 'dining'],
      routeWaypoints: [
        WaypointModel(lat: 33.78410, lng: 72.82220, label: 'West Pathway'),
        WaypointModel(lat: 33.78460, lng: 72.82200, label: 'Amenities Court'),
        WaypointModel(
          lat: 33.78490,
          lng: 72.82190,
          label: 'Cafeteria Main Entrance',
        ),
      ],
      directionSteps: [
        'Head towards the west campus court behind the library lawn.',
        'Enter through the glass arches of the Student Amenities Center.',
      ],
    ),
    LocationModel(
      id: 'loc_sports_ground',
      sectionId: 'sec_food_sports',
      sectionName: 'Cafeteria & Sports Complex',
      name: 'Sports Complex & Cricket Ground',
      buildingFloor: 'Outdoor Campus Pavilion',
      roomDescription:
          'Cricket field, basketball court, gymnasium and athletics track',
      latitude: 33.78560,
      longitude: 72.82380,
      teacherName: 'Directorate of Physical Education',
      searchKeywords: ['sports', 'cricket', 'gym', 'ground', 'basketball'],
      routeWaypoints: [
        WaypointModel(lat: 33.78420, lng: 72.82270, label: 'North Walkway'),
        WaypointModel(lat: 33.78500, lng: 72.82340, label: 'Sports Arena Gate'),
        WaypointModel(lat: 33.78560, lng: 72.82380, label: 'Pavilion Entrance'),
      ],
      directionSteps: [
        'Follow the north-east perimeter road towards the campus pavilion.',
        'The sports complex entrance is directly ahead.',
      ],
    ),
  ];
}
