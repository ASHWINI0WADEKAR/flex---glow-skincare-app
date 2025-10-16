# 🚀 Skin Detection Model Training - Google Colab Notebook
# Copy this entire content to a new Google Colab notebook

"""
SKIN DETECTION MODEL TRAINING
=============================

This notebook trains a custom skin condition detection model using TensorFlow.
Perfect for replacing expired Roboflow subscriptions!

BEFORE YOU START:
1. Upload your organized dataset to Google Drive
2. Enable GPU in Colab: Runtime > Change runtime type > GPU
3. Run cells in order

Author: AI Assistant
Date: 2024
"""

# =============================================================================
# CELL 1: Setup and Imports
# =============================================================================

!pip install tensorflow==2.13.0
!pip install opencv-python
!pip install pillow
!pip install matplotlib
!pip install scikit-learn
!pip install seaborn

import tensorflow as tf
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
import os
import cv2
from PIL import Image
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, confusion_matrix
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.applications import MobileNetV2, EfficientNetB0
from tensorflow.keras.layers import Dense, GlobalAveragePooling2D, Dropout
from tensorflow.keras.models import Model
from tensorflow.keras.optimizers import Adam
from tensorflow.keras.callbacks import EarlyStopping, ReduceLROnPlateau
import zipfile
from google.colab import drive, files

print("✅ All packages imported successfully!")
print(f"TensorFlow version: {tf.__version__}")
print(f"GPU available: {tf.config.list_physical_devices('GPU')}")

# =============================================================================
# CELL 2: Mount Google Drive and Setup
# =============================================================================

# Mount Google Drive
drive.mount('/content/drive')

# Define paths (UPDATE THESE PATHS TO MATCH YOUR DRIVE STRUCTURE)
DRIVE_PATH = '/content/drive/MyDrive/SkinDetection'
DATASET_PATH = f'{DRIVE_PATH}/datasets/processed'
MODEL_SAVE_PATH = f'{DRIVE_PATH}/models'

# Create directories if they don't exist
os.makedirs(MODEL_SAVE_PATH, exist_ok=True)

# Configuration
IMG_SIZE = 224
BATCH_SIZE = 32
EPOCHS = 50
LEARNING_RATE = 0.001

# Skin condition classes
CLASSES = ['acne', 'pigmentation', 'pimples', 'dark_circles', 'wrinkles', 'dryness', 'normal']
NUM_CLASSES = len(CLASSES)

print(f"✅ Setup complete!")
print(f"Dataset path: {DATASET_PATH}")
print(f"Model save path: {MODEL_SAVE_PATH}")
print(f"Classes: {CLASSES}")

# =============================================================================
# CELL 3: Data Loading and Preprocessing
# =============================================================================

def load_and_preprocess_data():
    """Load and preprocess the skin condition dataset"""
    
    # Initialize data generators with augmentation
    train_datagen = ImageDataGenerator(
        rescale=1./255,
        rotation_range=20,
        width_shift_range=0.2,
        height_shift_range=0.2,
        horizontal_flip=True,
        zoom_range=0.2,
        brightness_range=[0.8, 1.2],
        validation_split=0.2
    )
    
    val_datagen = ImageDataGenerator(
        rescale=1./255,
        validation_split=0.2
    )
    
    test_datagen = ImageDataGenerator(rescale=1./255)
    
    # Load training data
    train_generator = train_datagen.flow_from_directory(
        f'{DATASET_PATH}/train',
        target_size=(IMG_SIZE, IMG_SIZE),
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='training',
        classes=CLASSES,
        shuffle=True
    )
    
    # Load validation data
    validation_generator = val_datagen.flow_from_directory(
        f'{DATASET_PATH}/train',
        target_size=(IMG_SIZE, IMG_SIZE),
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        subset='validation',
        classes=CLASSES,
        shuffle=False
    )
    
    # Load test data (if available)
    test_generator = None
    if os.path.exists(f'{DATASET_PATH}/test'):
        test_generator = test_datagen.flow_from_directory(
            f'{DATASET_PATH}/test',
            target_size=(IMG_SIZE, IMG_SIZE),
            batch_size=BATCH_SIZE,
            class_mode='categorical',
            classes=CLASSES,
            shuffle=False
        )
    
    return train_generator, validation_generator, test_generator

# Load data
train_gen, val_gen, test_gen = load_and_preprocess_data()

print(f"✅ Data loaded successfully!")
print(f"Training samples: {train_gen.samples}")
print(f"Validation samples: {val_gen.samples}")
if test_gen:
    print(f"Test samples: {test_gen.samples}")

# =============================================================================
# CELL 4: Model Architecture
# =============================================================================

def create_skin_detection_model():
    """Create a skin detection model using transfer learning"""
    
    # Load pre-trained MobileNetV2 as base model
    base_model = MobileNetV2(
        weights='imagenet',
        include_top=False,
        input_shape=(IMG_SIZE, IMG_SIZE, 3)
    )
    
    # Freeze base model layers (transfer learning)
    base_model.trainable = False
    
    # Add custom classification head
    x = base_model.output
    x = GlobalAveragePooling2D()(x)
    x = Dropout(0.3)(x)
    x = Dense(128, activation='relu')(x)
    x = Dropout(0.2)(x)
    predictions = Dense(NUM_CLASSES, activation='softmax')(x)
    
    # Create the model
    model = Model(inputs=base_model.input, outputs=predictions)
    
    # Compile model
    model.compile(
        optimizer=Adam(learning_rate=LEARNING_RATE),
        loss='categorical_crossentropy',
        metrics=['accuracy', 'top_2_accuracy']
    )
    
    return model

# Create model
model = create_skin_detection_model()
model.summary()

print("✅ Model created successfully!")

# =============================================================================
# CELL 5: Training Configuration
# =============================================================================

# Define callbacks
callbacks = [
    EarlyStopping(
        monitor='val_accuracy',
        patience=10,
        restore_best_weights=True,
        verbose=1
    ),
    ReduceLROnPlateau(
        monitor='val_loss',
        factor=0.5,
        patience=5,
        min_lr=1e-7,
        verbose=1
    )
]

print("✅ Training configuration ready!")

# =============================================================================
# CELL 6: Model Training
# =============================================================================

print("🚀 Starting model training...")

# Calculate steps per epoch
steps_per_epoch = train_gen.samples // BATCH_SIZE
validation_steps = val_gen.samples // BATCH_SIZE

# Train the model
history = model.fit(
    train_gen,
    steps_per_epoch=steps_per_epoch,
    epochs=EPOCHS,
    validation_data=val_gen,
    validation_steps=validation_steps,
    callbacks=callbacks,
    verbose=1
)

print("✅ Training completed!")

# =============================================================================
# CELL 7: Training Results Visualization
# =============================================================================

def plot_training_history(history):
    """Plot training and validation metrics"""
    
    fig, axes = plt.subplots(2, 2, figsize=(15, 10))
    
    # Plot accuracy
    axes[0, 0].plot(history.history['accuracy'], label='Training Accuracy')
    axes[0, 0].plot(history.history['val_accuracy'], label='Validation Accuracy')
    axes[0, 0].set_title('Model Accuracy')
    axes[0, 0].set_xlabel('Epoch')
    axes[0, 0].set_ylabel('Accuracy')
    axes[0, 0].legend()
    axes[0, 0].grid(True)
    
    # Plot loss
    axes[0, 1].plot(history.history['loss'], label='Training Loss')
    axes[0, 1].plot(history.history['val_loss'], label='Validation Loss')
    axes[0, 1].set_title('Model Loss')
    axes[0, 1].set_xlabel('Epoch')
    axes[0, 1].set_ylabel('Loss')
    axes[0, 1].legend()
    axes[0, 1].grid(True)
    
    # Plot top-2 accuracy
    if 'top_2_accuracy' in history.history:
        axes[1, 0].plot(history.history['top_2_accuracy'], label='Training Top-2 Accuracy')
        axes[1, 0].plot(history.history['val_top_2_accuracy'], label='Validation Top-2 Accuracy')
        axes[1, 0].set_title('Top-2 Accuracy')
        axes[1, 0].set_xlabel('Epoch')
        axes[1, 0].set_ylabel('Accuracy')
        axes[1, 0].legend()
        axes[1, 0].grid(True)
    
    # Plot learning rate
    if 'lr' in history.history:
        axes[1, 1].plot(history.history['lr'])
        axes[1, 1].set_title('Learning Rate')
        axes[1, 1].set_xlabel('Epoch')
        axes[1, 1].set_ylabel('Learning Rate')
        axes[1, 1].set_yscale('log')
        axes[1, 1].grid(True)
    
    plt.tight_layout()
    plt.show()

# Plot training results
plot_training_history(history)

# Print final metrics
final_train_acc = history.history['accuracy'][-1]
final_val_acc = history.history['val_accuracy'][-1]

print(f"\n📊 Final Training Results:")
print(f"Training Accuracy: {final_train_acc:.4f}")
print(f"Validation Accuracy: {final_val_acc:.4f}")

# =============================================================================
# CELL 8: Model Evaluation
# =============================================================================

def evaluate_model(model, test_generator):
    """Evaluate model performance"""
    
    if test_generator is None:
        print("No test data available, using validation data for evaluation")
        test_generator = val_gen
    
    # Get predictions
    predictions = model.predict(test_generator, verbose=1)
    predicted_classes = np.argmax(predictions, axis=1)
    
    # Get true labels
    true_classes = test_generator.classes
    
    # Classification report
    print("\n📈 Classification Report:")
    report = classification_report(
        true_classes, 
        predicted_classes, 
        target_names=CLASSES,
        output_dict=True
    )
    print(classification_report(true_classes, predicted_classes, target_names=CLASSES))
    
    # Confusion Matrix
    cm = confusion_matrix(true_classes, predicted_classes)
    
    plt.figure(figsize=(10, 8))
    sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', 
                xticklabels=CLASSES, yticklabels=CLASSES)
    plt.title('Confusion Matrix')
    plt.xlabel('Predicted Label')
    plt.ylabel('True Label')
    plt.show()
    
    return report, cm

# Evaluate the model
evaluation_report, confusion_mat = evaluate_model(model, test_gen)

# =============================================================================
# CELL 9: Convert to TensorFlow Lite
# =============================================================================

def convert_to_tflite(model, save_path):
    """Convert Keras model to TensorFlow Lite format"""
    
    try:
        # Create TensorFlow Lite converter
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        
        # Optimize for mobile deployment
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        
        # Convert the model
        tflite_model = converter.convert()
        
        # Save the model
        tflite_path = os.path.join(save_path, 'skin_model.tflite')
        with open(tflite_path, 'wb') as f:
            f.write(tflite_model)
        
        print(f"✅ TensorFlow Lite model saved to: {tflite_path}")
        
        # Get model size
        model_size = len(tflite_model) / 1024 / 1024  # MB
        print(f"📦 Model size: {model_size:.2f} MB")
        
        return tflite_path
        
    except Exception as e:
        print(f"❌ Error converting to TensorFlow Lite: {e}")
        return None

# Convert to TensorFlow Lite
tflite_path = convert_to_tflite(model, MODEL_SAVE_PATH)

# =============================================================================
# CELL 10: Save Model and Download
# =============================================================================

# Save Keras model
keras_model_path = os.path.join(MODEL_SAVE_PATH, 'skin_model.h5')
model.save(keras_model_path)
print(f"✅ Keras model saved to: {keras_model_path}")

# Save class labels
labels_path = os.path.join(MODEL_SAVE_PATH, 'labels.txt')
with open(labels_path, 'w') as f:
    for label in CLASSES:
        f.write(f"{label}\n")
print(f"✅ Labels saved to: {labels_path}")

# Save training history
history_path = os.path.join(MODEL_SAVE_PATH, 'training_history.npy')
np.save(history_path, history.history)
print(f"✅ Training history saved to: {history_path}")

# Create model info file
info_path = os.path.join(MODEL_SAVE_PATH, 'model_info.txt')
with open(info_path, 'w') as f:
    f.write("SKIN DETECTION MODEL INFO\n")
    f.write("=" * 40 + "\n")
    f.write(f"Model Type: MobileNetV2 Transfer Learning\n")
    f.write(f"Input Size: {IMG_SIZE}x{IMG_SIZE}x3\n")
    f.write(f"Classes: {', '.join(CLASSES)}\n")
    f.write(f"Number of Classes: {NUM_CLASSES}\n")
    f.write(f"Training Accuracy: {final_train_acc:.4f}\n")
    f.write(f"Validation Accuracy: {final_val_acc:.4f}\n")
    f.write(f"Training Samples: {train_gen.samples}\n")
    f.write(f"Validation Samples: {val_gen.samples}\n")
    f.write(f"Epochs Trained: {len(history.history['accuracy'])}\n")

print(f"✅ Model info saved to: {info_path}")

# =============================================================================
# CELL 11: Download Files (Optional)
# =============================================================================

print("\n🎯 TRAINING COMPLETED SUCCESSFULLY!")
print("\n📁 Files created:")
print(f"  • TensorFlow Lite model: {tflite_path}")
print(f"  • Keras model: {keras_model_path}")
print(f"  • Class labels: {labels_path}")
print(f"  • Training history: {history_path}")
print(f"  • Model info: {info_path}")

print("\n📥 To download files to your computer, run:")
print("files.download('/content/drive/MyDrive/SkinDetection/models/skin_model.tflite')")
print("files.download('/content/drive/MyDrive/SkinDetection/models/labels.txt')")

# Uncomment to auto-download
# files.download(tflite_path)
# files.download(labels_path)

print("\n🚀 NEXT STEPS:")
print("1. Download the .tflite model file")
print("2. Add it to your Flutter app's assets/models/ folder")
print("3. Update your pubspec.yaml to include the model")
print("4. Use the RealSkinAnalysisService in your app")
print("5. Test with real images!")

# =============================================================================
# CELL 12: Test Model with Sample Images
# =============================================================================

def test_model_prediction(model, image_path, class_names):
    """Test model prediction on a single image"""
    
    try:
        # Load and preprocess image
        image = cv2.imread(image_path)
        image = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
        image = cv2.resize(image, (IMG_SIZE, IMG_SIZE))
        image = image.astype('float32') / 255.0
        image = np.expand_dims(image, axis=0)
        
        # Make prediction
        predictions = model.predict(image, verbose=0)
        predicted_class_idx = np.argmax(predictions[0])
        confidence = predictions[0][predicted_class_idx]
        predicted_class = class_names[predicted_class_idx]
        
        # Display results
        plt.figure(figsize=(10, 6))
        
        # Show image
        plt.subplot(1, 2, 1)
        plt.imshow(image[0])
        plt.title(f'Input Image')
        plt.axis('off')
        
        # Show predictions
        plt.subplot(1, 2, 2)
        plt.bar(class_names, predictions[0])
        plt.title(f'Predictions\nPredicted: {predicted_class} ({confidence:.2f})')
        plt.xticks(rotation=45)
        plt.ylabel('Confidence')
        
        plt.tight_layout()
        plt.show()
        
        return predicted_class, confidence
        
    except Exception as e:
        print(f"Error testing image: {e}")
        return None, None

# Test with sample images (if available)
sample_images_path = f'{DATASET_PATH}/test'
if os.path.exists(sample_images_path):
    print("\n🧪 Testing model with sample images...")
    
    # Get one image from each class
    for class_name in CLASSES:
        class_path = os.path.join(sample_images_path, class_name)
        if os.path.exists(class_path):
            images = os.listdir(class_path)
            if images:
                sample_image = os.path.join(class_path, images[0])
                predicted_class, confidence = test_model_prediction(model, sample_image, CLASSES)
                print(f"Actual: {class_name}, Predicted: {predicted_class}, Confidence: {confidence:.3f}")

print("\n🎉 ALL DONE! Your skin detection model is ready to use!")