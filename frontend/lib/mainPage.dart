import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  DateTime? _lastPeriodDate;
  final List<TextEditingController> _cycleLengthControllers =
      List.generate(5, (index) => TextEditingController()); // 5 controllers for 5 cycle lengths
  final bool _hasSymptoms = false;

  Map<String, String?> symptoms = {
    "Back Pain": null,
    "Abdominal Pain": null,
    "Irregular Bowel Movements": null,
    "Mood Swings": null,
    "Appetite Change": null,
    "Leg Pain": null,
    "Headache": null,
    "Nauseous/Vomiting": null,
  };

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _focusedDay = DateTime.now();
  }

  void _pickLastPeriodDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _lastPeriodDate = pickedDate;
      });
    }
  }

  void _saveToFirestore() {
    if (_lastPeriodDate == null ||
        _cycleLengthControllers.any((controller) => controller.text.isEmpty) ||
        symptoms.values.any((value) => value == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields!")),
      );
      return;
    }

    List<double> cycleLengths = _cycleLengthControllers
        .map((controller) => double.tryParse(controller.text) ?? 0.0) // Convert to double
        .toList();

    FirebaseFirestore.instance.collection('user_data').add({
      'last_period_date': _lastPeriodDate?.toIso8601String(),
      'cycle_lengths': cycleLengths,
      'has_symptoms': _hasSymptoms,
      'symptoms': symptoms,
      'timestamp': FieldValue.serverTimestamp(),
    });

    Navigator.pop(context);
  }

  Widget _buildYesNoQuestion(String question, String? selectedValue, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text("Yes"),
                value: "Yes",
                groupValue: selectedValue,
                onChanged: (value) {
                  setState(() {
                    onChanged(value!);
                  });
                },
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text("No"),
                value: "No",
                groupValue: selectedValue,
                onChanged: (value) {
                  setState(() {
                    onChanged(value!);
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSymptomsSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Are you experiencing any of these symptoms?", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Column(
          children: symptoms.keys.map((symptom) {
            return _buildYesNoQuestion(symptom, symptoms[symptom], (value) {
              setState(() {
                symptoms[symptom] = value;
              });
            });
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _showPredictionPage() async {
    // Get cycle lengths from the text controllers and convert them to double
    List<double> cycleLengths = _cycleLengthControllers
        .map((controller) => double.tryParse(controller.text) ?? 0.0) // Convert to double
        .toList();

    // Check if exactly five cycle lengths are provided
    if (cycleLengths.length != 5 || cycleLengths.any((length) => length == 0.0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please provide exactly five valid cycle lengths.")),
      );
      return;
    }

    // Prepare the request body for the API
    final Map<String, dynamic> requestBody = {
      'cycle_lengths': cycleLengths, // Now sending as List<double>
    };

    // Replace with your actual API URL
    final url = Uri.parse('http://127.0.0.1:8001/predict_period');

    try {
      // Send POST request to the API
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      // Log the request and response for debugging
      print("Request URL: $url");
      print("Request Body: $requestBody");
      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      // Check if the request was successful
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final String nextPeriodDate = data['predicted_next_period_date'];
        final String ovulationDate = data['predicted_ovulation_date'];
     final double nextPeriodCycleLength = (data['predicted_next_period_cycle_length'] as num).toDouble();


        // Find active symptoms for the prediction message
        List<String> activeSymptoms = symptoms.keys.where((symptom) => symptoms[symptom] == 'Yes').toList();
        String symptomsMessage = activeSymptoms.isEmpty
            ? 'No symptoms detected.'
            : 'You might experience ${activeSymptoms.join(', ')} next period.';

        // Show the dialog with predictions
        showDialog(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: Colors.transparent,
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  image: DecorationImage(
                    image: AssetImage('assets/signup.png'), // Background image for the prediction box
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Prediction for Your Next Period",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    Text(
                      symptomsMessage,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Predicted Next Period Cycle Length: $nextPeriodCycleLength days",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "Predicted Next Period Date: $nextPeriodDate",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "Predicted Ovulation Date: $ovulationDate",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 151, 119, 119),
                      ),
                      child: const Text("Close", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      } else {
        // Handle API errors
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to get prediction. Status code: ${response.statusCode}")),
        );
      }
    } catch (e) {
      // Handle network or other errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String todayDate = DateFormat('EEEE, MMM d, y').format(DateTime.now());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'OvaRythm',
          style: GoogleFonts.deliusSwashCaps(
            textStyle: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 151, 119, 119),
            ),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.account_circle_rounded),
          color: const Color.fromARGB(255, 151, 119, 119),
          iconSize: 30,
          onPressed: () {
            Navigator.pushNamed(context, 'details');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            color: const Color.fromARGB(255, 151, 119, 119),
            iconSize: 30,
            onPressed: () {
              Navigator.pushNamed(context, 'login');
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/login.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 150),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 151, 119, 119),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => Dialog(
                        backgroundColor: Colors.transparent,
                        child: SingleChildScrollView(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              image: DecorationImage(
                                image: AssetImage('assets/signup.png'),
                                fit: BoxFit.cover,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  "Input Data",
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 15),
                                Text(
                                  "Enter your last period date and cycle lengths",
                                  style: const TextStyle(fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 20),
                                GestureDetector(
                                  onTap: () => _pickLastPeriodDate(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(255, 151, 119, 119),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      _lastPeriodDate == null
                                          ? 'Select Last Period Date'
                                          : DateFormat.yMMMd().format(_lastPeriodDate!),
                                      style: const TextStyle(fontSize: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ...List.generate(5, (index) { // Updated to 5 text fields
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 15),
                                    child: TextField(
                                      controller: _cycleLengthControllers[index],
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Cycle Length ${index + 1}',
                                        hintText: 'Enter cycle length in days',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(height: 20),
                                _buildSymptomsSelection(),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: _showPredictionPage,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(255, 151, 119, 119),
                                  ),
                                  child: const Text("Predict Now", style: TextStyle(color: Colors.white)),
                                ),
                                const SizedBox(height: 15),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color.fromARGB(255, 151, 119, 119),
                                  ),
                                  child: const Text("Close", style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'Tap here to know about your next period',
                    style: GoogleFonts.deliusSwashCaps(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 50),
                child: Text(
                  todayDate,
                  style: GoogleFonts.deliusSwashCaps(
                    fontSize: 29,
                    color: const Color.fromARGB(255, 151, 119, 119),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 151, 119, 119),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020, 1, 1),
                    lastDay: DateTime.utc(2100, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) {
                      return isSameDay(_selectedDay, day);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    onPageChanged: (focusedDay) {
                      setState(() {
                        _focusedDay = focusedDay;
                      });
                    },
                    headerStyle: HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    calendarStyle: CalendarStyle(
                      todayTextStyle: const TextStyle(color: Colors.white),
                      todayDecoration: BoxDecoration(
                        color: const Color.fromARGB(255, 151, 119, 119),
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: const Color.fromARGB(255, 151, 119, 119),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, 'chatbot'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 151, 119, 119),
                  ),
                  child: const Text('Chatbot', style: TextStyle(fontSize: 20, color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}