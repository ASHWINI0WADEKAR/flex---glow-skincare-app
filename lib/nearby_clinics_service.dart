import 'package:geolocator/geolocator.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'dart:math';

class NearbyClinicsService {
  // Google Places API Key - Replace with your actual API key
  static const String _apiKey = 'YOUR_GOOGLE_PLACES_API_KEY';
  
  static Future<List<Clinic>> findNearbyClinics({
    double? latitude,
    double? longitude,
    int radius = 5000, // 5km radius
  }) async {
    try {
      // Get current location if not provided
      if (latitude == null || longitude == null) {
        final position = await _getCurrentLocation();
        latitude = position.latitude;
        longitude = position.longitude;
      }

      // Try to use Google Places API first
      if (_apiKey != 'YOUR_GOOGLE_PLACES_API_KEY') {
        return await _findClinicsWithGooglePlaces(latitude, longitude, radius);
      } else {
        // Fallback to local data
        return await _findClinicsWithLocalData(latitude, longitude, radius);
      }
    } catch (e) {
      print('Error finding nearby clinics: $e');
      // Return mock data for development/testing
      return _getMockClinics();
    }
  }

  static Future<List<Clinic>> _findClinicsWithGooglePlaces(
    double latitude, 
    double longitude, 
    int radius
  ) async {
    // This would use Google Places API
    // For now, return local data as fallback
    return await _findClinicsWithLocalData(latitude, longitude, radius);
  }

  static Future<List<Clinic>> _findClinicsWithLocalData(
    double latitude, 
    double longitude, 
    int radius
  ) async {
    // Get all available clinics
    final allClinics = _getAllClinics();
    
    // Filter clinics within radius and calculate distances
    final nearbyClinics = <Clinic>[];
    
    for (final clinic in allClinics) {
      final distance = _calculateDistance(
        latitude, longitude, 
        clinic.latitude, clinic.longitude
      );
      
      if (distance <= radius / 1000) { // Convert radius to km
        nearbyClinics.add(Clinic(
          name: clinic.name,
          address: clinic.address,
          phone: clinic.phone,
          rating: clinic.rating,
          distance: distance,
          isOpen: clinic.isOpen,
          placeId: clinic.placeId,
          latitude: clinic.latitude,
          longitude: clinic.longitude,
        ));
      }
    }
    
    // Sort by distance
    nearbyClinics.sort((a, b) => a.distance.compareTo(b.distance));
    
    return nearbyClinics;
  }

  static Future<Position> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }

  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // Earth's radius in kilometers
    
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);
    
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2);
    
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }

  static List<Clinic> _getAllClinics() {
    return [
      // Major cities with dermatology clinics
      Clinic(
        name: 'Skin Care Clinic',
        address: '123 Health Street, Medical District',
        phone: '+1-555-0123',
        rating: 4.5,
        distance: 0.0,
        isOpen: _isClinicOpen('Skin Care Clinic'),
        placeId: 'clinic1',
        latitude: 40.7128,
        longitude: -74.0060,
      ),
      Clinic(
        name: 'Dermatology Center',
        address: '456 Wellness Ave, Downtown',
        phone: '+1-555-0456',
        rating: 4.8,
        distance: 0.0,
        isOpen: _isClinicOpen('Dermatology Center'),
        placeId: 'clinic2',
        latitude: 40.7589,
        longitude: -73.9851,
      ),
      Clinic(
        name: 'Advanced Skin Solutions',
        address: '789 Beauty Blvd, Uptown',
        phone: '+1-555-0789',
        rating: 4.3,
        distance: 0.0,
        isOpen: _isClinicOpen('Advanced Skin Solutions'),
        placeId: 'clinic3',
        latitude: 40.7505,
        longitude: -73.9934,
      ),
      Clinic(
        name: 'City Dermatology',
        address: '321 Care Lane, Midtown',
        phone: '+1-555-0321',
        rating: 4.6,
        distance: 0.0,
        isOpen: _isClinicOpen('City Dermatology'),
        placeId: 'clinic4',
        latitude: 40.7614,
        longitude: -73.9776,
      ),
      Clinic(
        name: 'Beauty & Health Clinic',
        address: '654 Skin Street, Westside',
        phone: '+1-555-0654',
        rating: 4.2,
        distance: 0.0,
        isOpen: _isClinicOpen('Beauty & Health Clinic'),
        placeId: 'clinic5',
        latitude: 40.7489,
        longitude: -74.0089,
      ),
      Clinic(
        name: 'Professional Dermatology',
        address: '987 Treatment Ave, Eastside',
        phone: '+1-555-0987',
        rating: 4.7,
        distance: 0.0,
        isOpen: _isClinicOpen('Professional Dermatology'),
        placeId: 'clinic6',
        latitude: 40.7282,
        longitude: -73.7949,
      ),
      Clinic(
        name: 'Skin Health Center',
        address: '147 Medical Plaza, Northside',
        phone: '+1-555-0147',
        rating: 4.4,
        distance: 0.0,
        isOpen: _isClinicOpen('Skin Health Center'),
        placeId: 'clinic7',
        latitude: 40.7831,
        longitude: -73.9712,
      ),
      Clinic(
        name: 'Cosmetic Dermatology',
        address: '258 Beauty Lane, Southside',
        phone: '+1-555-0258',
        rating: 4.9,
        distance: 0.0,
        isOpen: _isClinicOpen('Cosmetic Dermatology'),
        placeId: 'clinic8',
        latitude: 40.6892,
        longitude: -74.0445,
      ),
      // Andheri East clinics
      Clinic(
        name: 'My Skin My Health - Dr. Pallavi Rathi',
        address: 'Pranik Chambers Unit No. A 407/408, A Wing, Saki Vihar Rd, opp. H.P petrol pump, Sag Baug, Marol, Saki Naka, Andheri East, Mumbai, Maharashtra 400072',
        phone: '084229 90990',
        rating: 4.8,
        distance: 0.0,
        isOpen: _isClinicOpen('My Skin My Health - Dr. Pallavi Rathi'),
        placeId: 'clinic9',
        latitude: 19.1136,
        longitude: 72.8644,
        shareLink: 'https://share.google/aVfVWF2o4pTVJJZwE',
      ),
      Clinic(
        name: 'Apple Diagnostic Centre',
        address: 'Ground Floor, Zenith CHS Plot No. 18 Opp Marol Maroshi Bus Depot Near Seven Hills Hospital, Bhavani Nagar Marol, Andheri East, Mumbai, Maharashtra 400059',
        phone: '080809 88585',
        rating: 4.5,
        distance: 0.0,
        isOpen: _isClinicOpen('Apple Diagnostic Centre'),
        placeId: 'clinic10',
        latitude: 19.1102,
        longitude: 72.8656,
        shareLink: 'https://share.google/fVOGcPYOYnrchjl3b',
      ),
      Clinic(
        name: 'Siddhesh Building Clinic',
        address: 'First Floor, Siddhesh Building, No 102, above Kotak Mahindra Bank, Andheri East, Mumbai, Maharashtra 400093',
        phone: '086575 69411',
        rating: 4.3,
        distance: 0.0,
        isOpen: _isClinicOpen('Siddhesh Building Clinic'),
        placeId: 'clinic11',
        latitude: 19.1137,
        longitude: 72.8697,
        shareLink: 'https://share.google/ZiMn9vWAlD8hJDx5X',
      ),
      Clinic(
        name: 'Silver Belle Clinic',
        address: '2nd Floor, Silver Belle, B3, Kanti Nagar Rd, above Hotel Saidev, Akal Society, J.B. Nagar, J B, Andheri East, Mumbai, Maharashtra 400059',
        phone: '080971 04590',
        rating: 4.4,
        distance: 0.0,
        isOpen: _isClinicOpen('Silver Belle Clinic'),
        placeId: 'clinic12',
        latitude: 19.1171,
        longitude: 72.8617,
        shareLink: 'https://share.google/abrXLn8w3NnWJtJZG',
      ),
    ];
  }

  static List<Clinic> _getMockClinics() {
    // Return a subset of clinics for fallback
    return _getAllClinics().take(4).toList();
  }

  // Helper function to determine if a clinic is open based on current time
  static bool _isClinicOpen(String clinicName) {
    final now = DateTime.now();
    final weekday = now.weekday; // 1=Monday, 7=Sunday
    final hour = now.hour;
    final minute = now.minute;
    final currentTimeInMinutes = hour * 60 + minute;

    // Specific hours for each clinic based on the information provided
    switch (clinicName) {
      case 'My Skin My Health - Dr. Pallavi Rathi':
        // Hours: Monday-Wednesday-Friday: 11am-8pm, Tuesday-Thursday-Saturday: 11am-8:30pm, Sunday: 12pm-2pm
        switch (weekday) {
          case 1: // Monday
          case 3: // Wednesday
          case 5: // Friday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20 * 60; // 11am-8pm
          case 2: // Tuesday
          case 4: // Thursday
          case 6: // Saturday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20.5 * 60; // 11am-8:30pm
          case 7: // Sunday
            return currentTimeInMinutes >= 12 * 60 && currentTimeInMinutes <= 14 * 60; // 12pm-2pm
          default:
            return false;
        }
      
      case 'Apple Diagnostic Centre':
        // Hours: Friday: 11:30am-1pm, 6-8pm, Saturday: 10:30am-1pm, 6-8pm, Sunday: Closed
        // Monday: 10:30am-1pm, 6-8pm, Tuesday: 10:30am-1pm, 6-8pm, Wednesday: 6-8pm, Thursday: 10:30am-1pm, 6-8pm
        switch (weekday) {
          case 1: // Monday
          case 2: // Tuesday
          case 4: // Thursday
            // 10:30am-1pm, 6-8pm
            return (currentTimeInMinutes >= 10.5 * 60 && currentTimeInMinutes <= 13 * 60) || 
                   (currentTimeInMinutes >= 18 * 60 && currentTimeInMinutes <= 20 * 60);
          case 3: // Wednesday
            // 6-8pm
            return currentTimeInMinutes >= 18 * 60 && currentTimeInMinutes <= 20 * 60;
          case 5: // Friday
            // 11:30am-1pm, 6-8pm
            return (currentTimeInMinutes >= 11.5 * 60 && currentTimeInMinutes <= 13 * 60) || 
                   (currentTimeInMinutes >= 18 * 60 && currentTimeInMinutes <= 20 * 60);
          case 6: // Saturday
            // 10:30am-1pm, 6-8pm
            return (currentTimeInMinutes >= 10.5 * 60 && currentTimeInMinutes <= 13 * 60) || 
                   (currentTimeInMinutes >= 18 * 60 && currentTimeInMinutes <= 20 * 60);
          case 7: // Sunday
            return false; // Closed
          default:
            return false;
        }
      
      case 'Siddhesh Building Clinic':
        // Hours: 10am-8pm every day
        return currentTimeInMinutes >= 10 * 60 && currentTimeInMinutes <= 20 * 60; // 10am-8pm
      
      case 'Silver Belle Clinic':
        // Hours: Friday: 6-8pm, Saturday: 11am-1pm, Sunday: Closed
        // Monday: 6-8pm, Tuesday: 11am-1pm, Wednesday: 6-8pm, Thursday: 11am-1pm
        switch (weekday) {
          case 1: // Monday
          case 3: // Wednesday
          case 5: // Friday
            // 6-8pm
            return currentTimeInMinutes >= 18 * 60 && currentTimeInMinutes <= 20 * 60; // 6-8pm
          case 2: // Tuesday
          case 4: // Thursday
          case 6: // Saturday
            // 11am-1pm
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 13 * 60; // 11am-1pm
          case 7: // Sunday
            return false; // Closed
          default:
            return false;
        }
      
      default:
        // Default hours for other clinics
        switch (weekday) {
          case 1: // Monday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20 * 60; // 11am-8pm
          case 2: // Tuesday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20.5 * 60; // 11am-8:30pm
          case 3: // Wednesday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20 * 60; // 11am-8pm
          case 4: // Thursday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20.5 * 60; // 11am-8:30pm
          case 5: // Friday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20 * 60; // 11am-8pm
          case 6: // Saturday
            return currentTimeInMinutes >= 11 * 60 && currentTimeInMinutes <= 20.5 * 60; // 11am-8:30pm
          case 7: // Sunday
            return currentTimeInMinutes >= 12 * 60 && currentTimeInMinutes <= 14 * 60; // 12pm-2pm
          default:
            return false;
        }
    }
  }
}

class Clinic {
  final String name;
  final String address;
  final String phone;
  final double rating;
  final double distance;
  final bool isOpen;
  final String placeId;
  final double latitude;
  final double longitude;
  final String? shareLink; // Link for sharing clinic information

  Clinic({
    required this.name,
    required this.address,
    required this.phone,
    required this.rating,
    required this.distance,
    required this.isOpen,
    required this.placeId,
    required this.latitude,
    required this.longitude,
    this.shareLink,
  });


}
