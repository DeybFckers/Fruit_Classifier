import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fruit_classifier/Services/ml_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:io';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late FruitClassifier classifier;
  PlatformFile? pickedFile;
  final formKey = GlobalKey<FormState>();
  final filenameController = TextEditingController();
  String scanResult = "";

  Future selectFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result == null) {
        Fluttertoast.showToast(msg: "No file selected");
        return;
      }

      setState(() {
        pickedFile = result.files.first;
        filenameController.text = pickedFile!.name;
      });
    } catch (e) {
      Fluttertoast.showToast(msg: "Error picking file: $e");
    }
  }

  @override
  void dispose() {
    filenameController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    classifier = FruitClassifier();
    classifier.loadModel().catchError((error) {
      Fluttertoast.showToast(msg: "Failed to load model: $error");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/bg.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Welcome to Fruit Classifier',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    Form(
                      key: formKey,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: filenameController,
                              readOnly: true,
                              decoration: InputDecoration(
                                hintText: 'File name',
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: BorderSide(color: Colors.green, width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  borderSide: BorderSide(color: Colors.green, width: 3),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: (){
                                selectFile();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)
                                )
                              ),
                              child: Text('Upload an Image',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      width: 150,
                      height: 150,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.green,
                            width: 2,
                          )
                      ),
                      child: pickedFile != null
                          ? Image.file(
                        File(pickedFile!.path!),
                        fit: BoxFit.cover,
                      )
                          : Center(
                        child: Text(
                          "No image selected",
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async{
                        if (formKey.currentState!.validate() && pickedFile != null) {
                          final result = await classifier.classifyImage(File(pickedFile!.path!));
                          setState(() {
                            scanResult = result;
                          });;
                        } else {
                          Fluttertoast.showToast(msg: "Please upload an image first");
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)
                          )
                      ),
                      child: Text('Scan now',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ),
                    SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Result:',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      height: 100,
                      width: double.infinity,
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.green,
                            width: 2,
                        )
                      ),
                      child: Text(
                        scanResult,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

