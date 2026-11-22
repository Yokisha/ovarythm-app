import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:my_flutter_app/userprovider.dart';
import 'package:my_flutter_app/mainpage.dart';

class Details extends StatefulWidget {
  final String documentId;

  const Details({super.key, required this.documentId, required Map details});

  @override
  _DetailsState createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late Map<String, dynamic> details = {};
  String userName = ''; // Variable to store the user's name

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  // Fetch the user details and their name from Firestore
  Future<void> _fetchDetails() async {
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      DocumentSnapshot snapshot = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();

      if (snapshot.exists) {
        setState(() {
          details = snapshot.data() as Map<String, dynamic> ?? {};
          userName = details['name'] ?? 'User'; // Set the user's name
        });
      }
    } catch (e) {
      print("Error fetching document: $e");
    }
  }

  // Edit a specific field in the user's profile
  void _editField(String field) {
    if (field == 'lastPeriod') {
      _pickDate(); // If it's the 'lastPeriod' field, show the date picker
    } else {
      TextEditingController controller = TextEditingController(text: details[field] ?? '');

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: Text('Edit $field', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(hintText: 'Enter new $field'),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  // Update the local map and Firestore with the new value
                  setState(() {
                    details[field] = controller.text.trim(); // Update the local state with the trimmed text
                  });

                  // Update the Firestore document with the new value
                  try {
                    final user = Provider.of<UserProvider>(context, listen: false).user;
                    await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
                      field: controller.text.trim(), // Trim input to avoid unexpected spaces
                    });
                    Navigator.of(context).pop(); // Close the dialog
                  } catch (e) {
                    print("Error updating Firestore: $e");
                  }
                },
                child: const Text('Save'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(), // Close the dialog without saving
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      );
    }
  }

  // Show a date picker and update the 'lastPeriod' field
  void _pickDate() async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null) {
      setState(() {
        details['lastPeriod'] = selectedDate.toLocal().toString().split(' ')[0]; // Format date as yyyy-mm-dd
      });

      // Update Firestore with the new 'lastPeriod' value
      try {
        final user = Provider.of<UserProvider>(context, listen: false).user;
        await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
          'lastPeriod': selectedDate.toLocal().toString().split(' ')[0], // Save the date in yyyy-mm-dd format
        });
      } catch (e) {
        print("Error updating Firestore: $e");
      }
    }
  }

  // Submit the edited data back to Firestore
  void _submitData() async {
    try {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).update(details);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainPage()));
    } catch (e) {
      print("Error saving data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: details.isEmpty
          ? const Center(child: CircularProgressIndicator()) // Show loading indicator while data is being fetched
          : Container( // Set background image here
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/signup.png'),
                  fit: BoxFit.cover, // Make the image cover the whole screen
                ),
              ),
              child: SingleChildScrollView(  // Wrap the whole body with SingleChildScrollView
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Custom header with "Welcome back" and user's name, including the back button
                      Padding(
                        padding: const EdgeInsets.only(top: 50), // Adjust padding for top position
                        child: Center(
                          child: Container(
                            padding: EdgeInsets.all(20), // Customize the padding inside the box
                            width: double.infinity, // Make the box as wide as the screen
                            height: 300, // Customize the height of the box
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 151, 119, 119), // Background color of the box
                              borderRadius: BorderRadius.circular(20), // Rounded corners
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center, // Vertically center the content
                              crossAxisAlignment: CrossAxisAlignment.center, // Horizontally center the content
                              children: [
                                // Back Arrow Button inside the box
                                Align(
                                  alignment: Alignment.topLeft,
                                  child: IconButton(
                                    icon: Icon(Icons.arrow_back, color: const Color.fromARGB(255, 24, 23, 23)),
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(builder: (context) => MainPage()),
                                      );
                                    },
                                  ),
                                ),
                                Text(
                                  'Hello',
                                  style: GoogleFonts.deliusSwashCaps(fontSize: 20, fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  userName, // User's name on the next line
                                  style: GoogleFonts.deliusSwashCaps(fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 10), // Add space between name and logo
                                Image.asset(
                                  'assets/logoo.png', // Path to the logo image
                                  height: 50, // Set the height of the logo (adjust as needed)
                                ),
                                const SizedBox(height: 20), // Add space between logo and stats
                                // Add Weight, Age, and Height fields
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildStatCard('Weight', details['weight'] ?? 'N/A', 'weight'),
                                    _buildStatCard('Age', details['age'] ?? 'N/A', 'age'),
                                    _buildStatCard('Height', details['height'] ?? 'N/A', 'height'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20), // Add some space below the welcome section
                      // Display additional fields
                      _buildDetailCard('Last Period Date', details['lastPeriod'] ?? 'N/A', 'lastPeriod'),
                      _buildDetailCard('Menopause', details['menopause'] ?? 'N/A', 'menopause'),
                      _buildDetailCard('Sexually Active', details['sexuallyActive'] ?? 'N/A', 'sexuallyActive'),
                      _buildDetailCard('Pregnant', details['pregnant'] ?? 'N/A', 'pregnant'),
                      _buildDetailCard('Is Period Cycle Regular?', details['menstrualCycle'] ?? 'N/A', 'menstrualCycle'),
                      const SizedBox(height: 15),
                      Center(
                        child: ElevatedButton(
                          onPressed: _submitData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 151, 119, 119),
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 0, // Remove elevation
                          ),
                          child: const Text(
                            'Submit',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  // Build a stat card for Weight, Age, and Height
  Widget _buildStatCard(String label, String value, String field) {
    return GestureDetector(
      onTap: () => _editField(field),
      child: Card(
        color: const Color.fromARGB(255, 151, 119, 119), // Match background color
        elevation: 0, // No elevation
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              Text(value, style: GoogleFonts.poppins(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  // Build a detail card for other fields like Last Period
  Widget _buildDetailCard(String label, String value, String field) {
    return GestureDetector(
      onTap: () => _editField(field),
      child: Card(
        color: const Color.fromARGB(255, 200, 177, 186).withOpacity(0), // Match background color
        elevation: 0, // No elevation
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: ListTile(
          title: Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          subtitle: Text(value, style: GoogleFonts.poppins(fontSize: 16)),
          trailing: const Icon(Icons.edit, color: Colors.grey),
        ),
      ),
    );
  }
}
