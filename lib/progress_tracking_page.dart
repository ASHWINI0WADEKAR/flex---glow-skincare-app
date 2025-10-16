import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ProgressTrackingPage extends StatefulWidget {
  @override
  _ProgressTrackingPageState createState() => _ProgressTrackingPageState();
}

class _ProgressTrackingPageState extends State<ProgressTrackingPage> {
  List<Map<String, dynamic>> _progressData = [];
  
  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }
  
  _loadProgressData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString('progress_data');
    if (data != null) {
      setState(() {
        _progressData = List<Map<String, dynamic>>.from(json.decode(data));
      });
    } else {
      // Sample data for demonstration
      _progressData = [
        {
          'date': '2024-01-01',
          'acne': 25.0,
          'pigmentation': 40.0,
          'wrinkles': 15.0,
          'overall_score': 75.0,
        },
        {
          'date': '2024-01-15',
          'acne': 20.0,
          'pigmentation': 35.0,
          'wrinkles': 12.0,
          'overall_score': 78.0,
        },
        {
          'date': '2024-02-01',
          'acne': 15.0,
          'pigmentation': 30.0,
          'wrinkles': 10.0,
          'overall_score': 82.0,
        },
      ];
    }
  }
  
  _saveProgressData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('progress_data', json.encode(_progressData));
  }
  
  double _calculateImprovement(String metric) {
    if (_progressData.length < 2) return 0.0;
    
    double first = _progressData.first[metric] ?? 0.0;
    double last = _progressData.last[metric] ?? 0.0;
    
    if (metric == 'overall_score') {
      return last - first; // Higher is better for overall score
    } else {
      return first - last; // Lower is better for skin issues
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
                    Text(
                      "Progress Tracking",
                      style: TextStyle(
                        color: Color(0xFF6F4E37),
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Progress Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Overall Progress Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.trending_up, color: Color(0xFF8B5A3C), size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  "Overall Progress",
                                  style: TextStyle(
                                    color: Color(0xFF6F4E37),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            
                            if (_progressData.isNotEmpty) ...[
                              // Current Score
                              Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Color(0xFF8B5A3C).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Current Skin Health Score",
                                      style: TextStyle(
                                        color: Color(0xFF6F4E37),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      "${_progressData.last['overall_score'].toStringAsFixed(1)}%",
                                      style: TextStyle(
                                        color: Color(0xFF8B5A3C),
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              
                              // Improvement Stats
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatCard(
                                      "Improvement",
                                      "${_calculateImprovement('overall_score').toStringAsFixed(1)}%",
                                      Icons.arrow_upward,
                                      Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildStatCard(
                                      "Days Tracked",
                                      "${_progressData.length}",
                                      Icons.calendar_today,
                                      Color(0xFF8B5A3C),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Individual Metrics
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.analytics, color: Color(0xFF8B5A3C), size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  "Detailed Metrics",
                                  style: TextStyle(
                                    color: Color(0xFF6F4E37),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            
                            if (_progressData.isNotEmpty) ...[
                              _buildMetricProgress("Acne", "acne"),
                              _buildMetricProgress("Pigmentation", "pigmentation"),
                              _buildMetricProgress("Wrinkles", "wrinkles"),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Progress Timeline
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Color(0xFFFAF7F2).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFFCB997E).withOpacity(0.2),
                              blurRadius: 15,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.timeline, color: Color(0xFF8B5A3C), size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  "Progress Timeline",
                                  style: TextStyle(
                                    color: Color(0xFF6F4E37),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            
                            ..._progressData.map((data) => _buildTimelineItem(data)).toList(),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Tips Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Color(0xFFE3F2FD).withOpacity(0.8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lightbulb, color: Colors.blue, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  "Progress Tips",
                                  style: TextStyle(
                                    color: Colors.blue.shade700,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "• Take photos in consistent lighting for accurate tracking\n• Be patient - skin improvements take 4-6 weeks to show\n• Maintain your skincare routine consistently\n• Track your progress weekly for best results",
                              style: TextStyle(
                                color: Colors.blue.shade700,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Color(0xFF6F4E37),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildMetricProgress(String name, String key) {
    if (_progressData.isEmpty) return SizedBox();
    
    double current = _progressData.last[key] ?? 0.0;
    double improvement = _calculateImprovement(key);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: Color(0xFF6F4E37),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Text(
                    "${current.toStringAsFixed(1)}%",
                    style: TextStyle(
                      color: Color(0xFF8B5A3C),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: improvement > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          improvement > 0 ? Icons.arrow_downward : Icons.arrow_upward,
                          size: 12,
                          color: improvement > 0 ? Colors.green : Colors.red,
                        ),
                        Text(
                          "${improvement.abs().toStringAsFixed(1)}%",
                          style: TextStyle(
                            color: improvement > 0 ? Colors.green : Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: current / 100,
            backgroundColor: Color(0xFFCB997E).withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              current < 20 ? Colors.green : current < 40 ? Colors.orange : Colors.red,
            ),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
  
  Widget _buildTimelineItem(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Color(0xFF8B5A3C),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['date'],
                  style: TextStyle(
                    color: Color(0xFF6F4E37),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "Skin Health Score: ${data['overall_score'].toStringAsFixed(1)}%",
                  style: TextStyle(
                    color: Color(0xFF8B5A3C),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
