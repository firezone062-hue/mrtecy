import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static DatabaseService get instance => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'doctor_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Patients table
    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        firstName TEXT NOT NULL,
        lastName TEXT NOT NULL,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        emergencyContact TEXT NOT NULL,
        bloodType TEXT NOT NULL,
        allergies TEXT NOT NULL,
        medicalHistory TEXT NOT NULL,
        currentMedications TEXT NOT NULL,
        profileImageUrl TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Appointments table
    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        patientId TEXT NOT NULL,
        patientName TEXT NOT NULL,
        dateTime TEXT NOT NULL,
        consultationType TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        duration INTEGER NOT NULL DEFAULT 30,
        meetingLink TEXT,
        FOREIGN KEY (patientId) REFERENCES patients (id)
      )
    ''');

    // Prescriptions table
    await db.execute('''
      CREATE TABLE prescriptions (
        id TEXT PRIMARY KEY,
        patientId TEXT NOT NULL,
        doctorId TEXT NOT NULL,
        doctorName TEXT NOT NULL,
        dateIssued TEXT NOT NULL,
        medications TEXT NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        digitalSignature TEXT,
        pharmacyId TEXT,
        recommendedLabTests TEXT NOT NULL,
        expiryDate TEXT,
        FOREIGN KEY (patientId) REFERENCES patients (id)
      )
    ''');

    // Drugs table
    await db.execute('''
      CREATE TABLE drugs (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        genericName TEXT NOT NULL,
        category TEXT NOT NULL,
        dosages TEXT NOT NULL,
        frequencies TEXT NOT NULL,
        contraindications TEXT,
        sideEffects TEXT,
        manufacturer TEXT,
        price REAL
      )
    ''');

    // Clinical Notes table
    await db.execute('''
      CREATE TABLE clinical_notes (
        id TEXT PRIMARY KEY,
        patientId TEXT NOT NULL,
        appointmentId TEXT,
        doctorId TEXT NOT NULL,
        noteType TEXT NOT NULL,
        content TEXT NOT NULL,
        attachments TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (patientId) REFERENCES patients (id),
        FOREIGN KEY (appointmentId) REFERENCES appointments (id)
      )
    ''');

    // Insert sample drug data
    await _insertSampleDrugs(db);
  }

  Future<void> _insertSampleDrugs(Database db) async {
    final sampleDrugs = [
      {
        'id': 'drug_1',
        'name': 'Paracetamol',
        'genericName': 'Acetaminophen',
        'category': 'Analgesic',
        'dosages': jsonEncode(['500mg', '650mg', '1000mg']),
        'frequencies': jsonEncode(['Once daily', 'Twice daily', 'Three times daily', 'Four times daily']),
        'contraindications': 'Liver disease, alcohol abuse',
        'sideEffects': 'Nausea, rash, liver damage (with overdose)',
        'manufacturer': 'Generic',
        'price': 5.99
      },
      {
        'id': 'drug_2',
        'name': 'Amoxicillin',
        'genericName': 'Amoxicillin',
        'category': 'Antibiotic',
        'dosages': jsonEncode(['250mg', '500mg', '875mg']),
        'frequencies': jsonEncode(['Twice daily', 'Three times daily']),
        'contraindications': 'Penicillin allergy',
        'sideEffects': 'Diarrhea, nausea, skin rash',
        'manufacturer': 'Generic',
        'price': 12.50
      },
      {
        'id': 'drug_3',
        'name': 'Lisinopril',
        'genericName': 'Lisinopril',
        'category': 'ACE Inhibitor',
        'dosages': jsonEncode(['5mg', '10mg', '20mg', '40mg']),
        'frequencies': jsonEncode(['Once daily']),
        'contraindications': 'Pregnancy, bilateral renal artery stenosis',
        'sideEffects': 'Dry cough, hyperkalemia, angioedema',
        'manufacturer': 'Generic',
        'price': 8.75
      },
      {
        'id': 'drug_4',
        'name': 'Metformin',
        'genericName': 'Metformin',
        'category': 'Antidiabetic',
        'dosages': jsonEncode(['500mg', '850mg', '1000mg']),
        'frequencies': jsonEncode(['Once daily', 'Twice daily', 'Three times daily']),
        'contraindications': 'Kidney disease, liver disease',
        'sideEffects': 'Nausea, diarrhea, lactic acidosis (rare)',
        'manufacturer': 'Generic',
        'price': 15.25
      },
      {
        'id': 'drug_5',
        'name': 'Omeprazole',
        'genericName': 'Omeprazole',
        'category': 'Proton Pump Inhibitor',
        'dosages': jsonEncode(['20mg', '40mg']),
        'frequencies': jsonEncode(['Once daily', 'Twice daily']),
        'contraindications': 'Hypersensitivity to benzimidazoles',
        'sideEffects': 'Headache, nausea, diarrhea, vitamin B12 deficiency',
        'manufacturer': 'Generic',
        'price': 18.99
      }
    ];

    for (final drug in sampleDrugs) {
      await db.insert('drugs', drug);
    }
  }

  // Helper methods for converting between JSON and objects
  String _listToJson(List<dynamic> list) => jsonEncode(list);
  List<dynamic> _jsonToList(String json) => jsonDecode(json);

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}