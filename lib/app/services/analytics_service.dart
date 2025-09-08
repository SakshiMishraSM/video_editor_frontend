import 'package:get/get.dart';

class AnalyticsService extends GetxService {
  
  Future<AnalyticsService> init() async {
    return this;
  }

  // Track events
  void trackEvent(String eventName, {Map<String, dynamic>? parameters}) {
    // Implementation for analytics tracking
    print('Analytics Event: $eventName with parameters: $parameters');
  }

  void trackVideoExport({
    required String format,
    required String quality,
    required double duration,
  }) {
    trackEvent('video_export', parameters: {
      'format': format,
      'quality': quality,
      'duration': duration,
    });
  }

  void trackTemplateUsage(String templateId) {
    trackEvent('template_used', parameters: {
      'template_id': templateId,
    });
  }

  void trackProjectCreated() {
    trackEvent('project_created');
  }

  void trackEffectApplied(String effectName) {
    trackEvent('effect_applied', parameters: {
      'effect_name': effectName,
    });
  }

  void trackFilterApplied(String filterName) {
    trackEvent('filter_applied', parameters: {
      'filter_name': filterName,
    });
  }
}
