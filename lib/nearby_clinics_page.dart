import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'nearby_clinics_service.dart';

class NearbyClinicsPage extends StatefulWidget {
  @override
  _NearbyClinicsPageState createState() => _NearbyClinicsPageState();
}

class _NearbyClinicsPageState extends State<NearbyClinicsPage> {
  List<Clinic> _clinics = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNearbyClinics();
  }

  Future<void> _loadNearbyClinics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final clinics = await NearbyClinicsService.findNearbyClinics();
      setState(() {
        _clinics = clinics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _callClinic(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not make phone call'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _openMaps(Clinic clinic) async {
    // Use Google Maps directions URL for better user experience
    final encodedAddress = Uri.encodeComponent(clinic.address);
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$encodedAddress');
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback to search URL with coordinates
      final fallbackUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${clinic.latitude},${clinic.longitude}');
      if (await canLaunchUrl(fallbackUri)) {
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      } else {
        // Final fallback to address search
        final finalFallbackUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedAddress');
        if (await canLaunchUrl(finalFallbackUri)) {
          await launchUrl(finalFallbackUri, mode: LaunchMode.externalApplication);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open maps'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _openShareLink(String shareLink) async {
    final uri = Uri.parse(shareLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open share link'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5E6D3),
              Color(0xFFE8D5C4),
              Color(0xFFDDBEA9),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back, color: Color(0xFF8B5A3C)),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Nearby Dermatology Clinics",
                            style: TextStyle(
                              color: Color(0xFF6F4E37),
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "Find professional skin care near you",
                            style: TextStyle(
                              color: Color(0xFF8B5A3C),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _loadNearbyClinics,
                      icon: Icon(Icons.refresh, color: Color(0xFF8B5A3C)),
                      style: IconButton.styleFrom(
                        backgroundColor: Color(0xFFF8F3ED),
                        shape: CircleBorder(),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5A3C)),
            ),
            const SizedBox(height: 16),
            Text(
              'Finding nearby clinics...',
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading clinics',
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(
                color: Color(0xFF8B5A3C),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadNearbyClinics,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF8B5A3C),
                foregroundColor: Colors.white,
              ),
              child: Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_clinics.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off,
              size: 64,
              color: Color(0xFF8B5A3C),
            ),
            const SizedBox(height: 16),
            Text(
              'No clinics found',
              style: TextStyle(
                color: Color(0xFF6F4E37),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try expanding your search area',
              style: TextStyle(
                color: Color(0xFF8B5A3C),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _clinics.length,
      itemBuilder: (context, index) {
        final clinic = _clinics[index];
        return _buildClinicCard(clinic);
      },
    );
  }

  Widget _buildClinicCard(Clinic clinic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFFAF7F2).withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFCB997E).withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with name and status
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinic.name,
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          clinic.isOpen ? Icons.schedule : Icons.schedule_outlined,
                          size: 16,
                          color: clinic.isOpen ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          clinic.isOpen ? 'Open Now' : 'Closed',
                          style: TextStyle(
                            color: clinic.isOpen ? Colors.green : Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF8B5A3C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star,
                      size: 16,
                      color: Color(0xFF8B5A3C),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      clinic.rating.toString(),
                      style: TextStyle(
                        color: Color(0xFF8B5A3C),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Address
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 16,
                color: Color(0xFF8B5A3C),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  clinic.address,
                  style: TextStyle(
                    color: Color(0xFF6F4E37),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Distance
          Row(
            children: [
              Icon(
                Icons.directions_walk,
                size: 16,
                color: Color(0xFF8B5A3C),
              ),
              const SizedBox(width: 8),
              Text(
                '${clinic.distance.toStringAsFixed(1)} km away',
                style: TextStyle(
                  color: Color(0xFF8B5A3C),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _callClinic(clinic.phone),
                  icon: Icon(Icons.phone, size: 16),
                  label: Text('Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFF8B5A3C),
                    side: BorderSide(color: Color(0xFF8B5A3C)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openMaps(clinic),
                  icon: Icon(Icons.directions, size: 16),
                  label: Text('Directions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF8B5A3C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              if (clinic.shareLink != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openShareLink(clinic.shareLink!),
                    icon: Icon(Icons.share, size: 16),
                    label: Text('Share'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF8B5A3C),
                      side: BorderSide(color: Color(0xFF8B5A3C)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
