import 'package:flutter/material.dart';
import '../services/hybrid_skin_analysis_service.dart';

/// Widget to display skin analysis capabilities and status
class SkinAnalysisStatusWidget extends StatelessWidget {
  const SkinAnalysisStatusWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: Future.value(HybridSkinAnalysisService.getAnalysisCapabilities()),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final capabilities = snapshot.data!;
        final hasRealAI = capabilities['hasRealAI'] as bool;
        final supportedConditions = capabilities['supportedConditions'] as List<String>;

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasRealAI ? Icons.smart_toy : Icons.computer,
                      color: hasRealAI ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Skin Analysis System',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                _buildStatusRow(
                  'Real AI Detection',
                  hasRealAI ? 'Active' : 'Not Available',
                  hasRealAI ? Colors.green : Colors.orange,
                  hasRealAI ? Icons.check_circle : Icons.warning,
                ),
                
                _buildStatusRow(
                  'Computer Vision',
                  'Active',
                  Colors.green,
                  Icons.check_circle,
                ),
                
                const SizedBox(height: 16),
                
                Text(
                  'Supported Conditions:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6F4E37),
                  ),
                ),
                const SizedBox(height: 8),
                
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: supportedConditions.map((condition) => Chip(
                    label: Text(
                      condition.replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor: Color(0xFFD2A679).withOpacity(0.3),
                    labelStyle: TextStyle(color: Color(0xFF6F4E37)),
                  )).toList(),
                ),
                
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: hasRealAI ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: hasRealAI ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasRealAI ? 'Using Real AI Detection' : 'Using Computer Vision Analysis',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: hasRealAI ? Colors.green.shade700 : Colors.orange.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasRealAI 
                          ? 'Your app is using a trained AI model for accurate skin analysis with real detection percentages.'
                          : 'Your app is using advanced image processing techniques for skin analysis. For even better accuracy, consider training a custom AI model.',
                        style: TextStyle(
                          fontSize: 12,
                          color: hasRealAI ? Colors.green.shade600 : Colors.orange.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(String label, String status, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                status,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}