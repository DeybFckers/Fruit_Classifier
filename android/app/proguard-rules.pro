# Keep TensorFlow Lite classes (required for tflite_flutter)
-keep class org.tensorflow.lite.** { *; }
-keep class org.tensorflow.lite.gpu.** { *; }

# Don’t warn about TensorFlow internal references
-dontwarn org.tensorflow.lite.**
