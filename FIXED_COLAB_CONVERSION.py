# FIXED TensorFlow Lite Conversion Code for Google Colab
# Run this in Google Colab after your model training

import tensorflow as tf
import json
from google.colab import files
import os

# 1. Load your trained model
try:
    model = tf.keras.models.load_model('/content/drive/MyDrive/fast_skin_model.h5')
    print("✓ Model loaded successfully!")
    print(f"Model input shape: {model.input_shape}")
    print(f"Model output shape: {model.output_shape}")
except Exception as e:
    print(f"❌ Error loading model: {e}")
    print("Make sure your model was saved correctly")

# 2. Create class labels (matching your dataset)
class_labels = [
    "acne",
    "eczema", 
    "infection",
    "malign",
    "normal",
    "pigmentation",
    "redness"
]

# Save class labels
with open('/content/drive/MyDrive/skin_classes.json', 'w') as f:
    json.dump(class_labels, f)
print("✓ Class labels saved!")

# 3. Convert to TensorFlow Lite with error handling
try:
    # Create converter
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    
    # Set optimization flags
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    
    # Optional: Set representative dataset for better quantization
    # converter.representative_dataset = representative_data_gen
    
    # Convert the model
    print("🔄 Converting model to TensorFlow Lite...")
    tflite_model = converter.convert()
    print("✓ Model converted successfully!")
    
    # Save the TensorFlow Lite model
    tflite_path = '/content/drive/MyDrive/skin_detection_mobile.tflite'
    with open(tflite_path, 'wb') as f:
        f.write(tflite_model)
    print(f"✓ TensorFlow Lite model saved to: {tflite_path}")
    
    # Check file size
    file_size = os.path.getsize(tflite_path) / (1024 * 1024)
    print(f"📊 Model size: {file_size:.2f} MB")
    
except Exception as e:
    print(f"❌ Conversion error: {e}")
    print("Trying alternative conversion method...")
    
    try:
        # Alternative method - less optimization
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        tflite_model = converter.convert()
        
        with open('/content/drive/MyDrive/skin_detection_mobile.tflite', 'wb') as f:
            f.write(tflite_model)
        print("✓ Model converted with alternative method!")
        
    except Exception as e2:
        print(f"❌ Alternative conversion also failed: {e2}")

# 4. Download files to your computer
try:
    print("\n📥 Downloading files...")
    files.download('/content/drive/MyDrive/skin_detection_mobile.tflite')
    files.download('/content/drive/MyDrive/skin_classes.json')
    print("✓ Files downloaded successfully!")
    print("\n🎉 COMPLETE! Now you can integrate these files into your Flutter app.")
    
except Exception as e:
    print(f"❌ Download error: {e}")
    print("You can manually download from Google Drive instead")

# 5. Verification
print("\n📋 INTEGRATION CHECKLIST:")
print("1. ✓ Download skin_detection_mobile.tflite")
print("2. ✓ Download skin_classes.json") 
print("3. 📱 Place both files in Flutter app's assets/models/ folder")
print("4. 🔧 Update pubspec.yaml to enable tflite_flutter")
print("5. 🔄 Replace FastSkinAIService with real TensorFlow Lite inference")