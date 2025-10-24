import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class FruitClassifier {
  Interpreter? _interpreter;

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model/fruit_classifier_model.tflite');

    } catch (e) {
      print('Failed to load model: $e');
      rethrow;
    }
  }

  bool get isModelLoaded => _interpreter != null;

  Future<String> classifyImage(File imageFile) async {
    if (!isModelLoaded) {
      return 'Model not loaded yet. Please wait a moment and try again.';
    }

    final rawImage = img.decodeImage(await imageFile.readAsBytes());
    if (rawImage == null) return 'Invalid image';

    final resized = img.copyResize(rawImage, width: 150, height: 150);

    var input = Float32List(1 * 150 * 150 * 3);
    var buffer = Float32List.view(input.buffer);
    int pixelIndex = 0;

    for (int y = 0; y < 150; y++) {
      for (int x = 0; x < 150; x++) {
        final pixel = resized.getPixel(x, y);
        buffer[pixelIndex++] = pixel.r / 255.0;
        buffer[pixelIndex++] = pixel.g / 255.0;
        buffer[pixelIndex++] = pixel.b / 255.0;
      }
    }

    var inputTensor = input.reshape([1, 150, 150, 3]);

    var outputTensor = Float32List(1).reshape([1, 1]);

    _interpreter!.run(inputTensor, outputTensor);

    final predictedValue = outputTensor[0][0];

    return 'Predicted value: $predictedValue';
  }

}

