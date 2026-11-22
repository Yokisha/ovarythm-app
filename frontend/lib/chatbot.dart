import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> messages = [];

  Future<void> _sendMessage() async {
    if (_controller.text.isNotEmpty) {
      setState(() {
        // Add the user message and a loading message for the bot
        messages.add({'user': _controller.text, 'bot': 'Thinking...'});
      });

      String userMessage = _controller.text;
      _controller.clear();  // Clear the text field after sending the message

      try {
        final response = await http.post(
          Uri.parse("http://localhost:8000/chat"), // Ensure your API is running
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"message": userMessage}),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          setState(() {
            messages.last['bot'] = data["response"];  // Update the bot's message
          });
        } else {
          setState(() {
            messages.last['bot'] = "Error: Unable to fetch response.";
          });
        }
      } catch (e) {
        setState(() {
          messages.last['bot'] = "Error: $e";  // In case of network error
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'ChatBot',
          style: GoogleFonts.deliusSwashCaps(
            textStyle: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 151, 119, 119),
            ),
          ),
        ),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/login.png"), // Add your own image
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(top: 135, bottom: 100),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User message
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 130, 66, 66),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              messages[index]['user']!,
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                          ),
                        ),
                        // Bot message
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 151, 119, 119),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              messages[index]['bot']!,
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 38.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 151, 119, 119),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: GoogleFonts.poppins(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Ask something...',
                            hintStyle: GoogleFonts.poppins(color: Colors.white54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (_) => _sendMessage(),  // Sends the message when the enter key is pressed
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,  // On press, send the message
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
