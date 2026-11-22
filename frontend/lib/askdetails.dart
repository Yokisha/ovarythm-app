import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:my_flutter_app/userprovider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AskDetails extends StatefulWidget {
  const AskDetails({super.key});

  @override
  State<AskDetails> createState() => _AskDetailsState();
}

class _AskDetailsState extends State<AskDetails> {
  final _formKey = GlobalKey<FormState>();
  String? _menstrualCycleAnswer;
  String? _menopauseAnswer;
  String? _sexuallyActiveAnswer;
  String? _pregnantAnswer;

  // Controllers for the text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _lastPeriodController = TextEditingController();

  // Controllers for past cycle lengths
  final TextEditingController _pastCycle1Controller = TextEditingController();
  final TextEditingController _pastCycle2Controller = TextEditingController();
  final TextEditingController _pastCycle3Controller = TextEditingController();
  final TextEditingController _pastCycle4Controller = TextEditingController();
  final TextEditingController _pastCycle5Controller = TextEditingController();

  // Focus nodes for navigation
  final FocusNode _ageFocusNode = FocusNode();
  final FocusNode _weightFocusNode = FocusNode();
  final FocusNode _heightFocusNode = FocusNode();
  final FocusNode _lastPeriodFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double fontSize = screenWidth > 600 ? 33 : 25; // Adjust font size for larger screens
    double padding = screenWidth > 600 ? 30.0 : 20.0; // Adjust padding for larger screens

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 80,
        centerTitle: true,
        title: Text(
          'Personal Details',
          style: GoogleFonts.deliusSwashCaps(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: const Color.fromARGB(255, 137, 87, 87),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/login.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    _buildTextField(
                      controller: _nameController,
                      label: 'Name',
                      nextFocusNode: _ageFocusNode,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _ageController,
                      label: 'Age',
                      nextFocusNode: _weightFocusNode,
                      focusNode: _ageFocusNode,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _weightController,
                      label: 'Weight (Kg)',
                      nextFocusNode: _heightFocusNode,
                      focusNode: _weightFocusNode,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _heightController,
                      label: 'Height (cm)',
                      nextFocusNode: _lastPeriodFocusNode,
                      focusNode: _heightFocusNode,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(
                      controller: _lastPeriodController,
                      label: 'Last Period Date (Year-Month-Date)',
                    ),
                    // // Past Cycle Lengths
                    // const SizedBox(height: 16),
                    // _buildTextField(
                    //   controller: _pastCycle1Controller,
                    //   label: 'Usual Past Cycle Length 1',
                    //   keyboardType: TextInputType.number,
                    // ),
                    // const SizedBox(height: 16),
                    // _buildTextField(
                    //   controller: _pastCycle2Controller,
                    //   label: 'Usual Past Cycle Length 2',
                    //   keyboardType: TextInputType.number,
                    // ),
                    // const SizedBox(height: 16),
                    // _buildTextField(
                    //   controller: _pastCycle3Controller,
                    //   label: 'Usual Past Cycle Length 3',
                    //   keyboardType: TextInputType.number,
                    // ),
                    // const SizedBox(height: 16),
                    // _buildTextField(
                    //   controller: _pastCycle4Controller,
                    //   label: 'Usual Past Cycle Length 4',
                    //   keyboardType: TextInputType.number,
                    // ),
                    // const SizedBox(height: 16),
                    // _buildTextField(
                    //   controller: _pastCycle5Controller,
                    //   label: 'Usual Past Cycle Length 5',
                    //   keyboardType: TextInputType.number,
                    // ),
                    const SizedBox(height: 16),
                    _buildRadioGroup(
                      label: 'Is your menstrual cycle regular?',
                      groupValue: _menstrualCycleAnswer,
                      onChanged: (value) {
                        setState(() {
                          _menstrualCycleAnswer = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildRadioGroup(
                      label: 'Are you experiencing menopause?',
                      groupValue: _menopauseAnswer,
                      onChanged: (value) {
                        setState(() {
                          _menopauseAnswer = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildRadioGroup(
                      label: 'Are you sexually active?',
                      groupValue: _sexuallyActiveAnswer,
                      onChanged: (value) {
                        setState(() {
                          _sexuallyActiveAnswer = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildRadioGroup(
                      label: 'Are you pregnant?',
                      groupValue: _pregnantAnswer,
                      onChanged: (value) {
                        setState(() {
                          _pregnantAnswer = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _saveAndSubmitDetails();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill in all the fields'),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 137, 87, 87),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                        child: const Text(
                          'Submit',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    FocusNode? focusNode,
    FocusNode? nextFocusNode,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onFieldSubmitted: (value) {
        FocusScope.of(context).requestFocus(nextFocusNode);
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
  }) {
    return GestureDetector(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );

        if (pickedDate != null) {
          setState(() {
            controller.text = "${pickedDate.toLocal()}".split(' ')[0]; // Format the date
          });
        }
      },
      child: AbsorbPointer(
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: () async {
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );

                if (pickedDate != null) {
                  setState(() {
                    controller.text = "${pickedDate.toLocal()}".split(' ')[0]; // Format the date
                  });
                }
              },
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildRadioGroup({
    required String label,
    required String? groupValue,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text('Yes'),
                value: 'Yes',
                groupValue: groupValue,
                onChanged: onChanged,
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text('No'),
                value: 'No',
                groupValue: groupValue,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _saveAndSubmitDetails() {
    final user = Provider.of<UserProvider>(context, listen: false).user;

    // Make sure user is logged in before saving
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User is not logged in')),
      );
      return;
    }

    // Save data to Firestore
    FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'name': _nameController.text,
      'age': _ageController.text,
      'weight': _weightController.text,
      'height': _heightController.text,
      'lastPeriod': _lastPeriodController.text,
      'menstrualCycle': _menstrualCycleAnswer,
      'menopause': _menopauseAnswer,
      'sexuallyActive': _sexuallyActiveAnswer,
      'pregnant': _pregnantAnswer,
      // 'pastCycle1': _pastCycle1Controller.text,
      // 'pastCycle2': _pastCycle2Controller.text,
      // 'pastCycle3': _pastCycle3Controller.text,
      // 'pastCycle4': _pastCycle4Controller.text,
      // 'pastCycle5': _pastCycle5Controller.text,
    }, SetOptions(merge: true));

    Navigator.pushReplacementNamed(
      context,
      'mainPage',
      arguments: {
        'name': _nameController.text,
        'age': _ageController.text,
        'weight': _weightController.text,
        'height': _heightController.text,
        'lastPeriod': _lastPeriodController.text,
        'menstrualCycle': _menstrualCycleAnswer,
        'menopause': _menopauseAnswer,
        'sexuallyActive': _sexuallyActiveAnswer,
        'pregnant': _pregnantAnswer,
        // 'pastCycle1': _pastCycle1Controller.text,
        // 'pastCycle2': _pastCycle2Controller.text,
        // 'pastCycle3': _pastCycle3Controller.text,
        // 'pastCycle4': _pastCycle4Controller.text,
        // 'pastCycle5': _pastCycle5Controller.text,
      },
    );
  }
}
