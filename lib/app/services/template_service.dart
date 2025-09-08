import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/data/models/slide_model.dart';
import '../data/models/template_model.dart';
import '../data/repositories/template_repository.dart';

class TemplateService extends GetxService {
  final TemplateRepository _templateRepository = Get.find<TemplateRepository>();

  Future<TemplateService> init() async {
    return this;
  }

  // Process template data
  Future<Map<String, dynamic>> processTemplate(TemplateModel template) async {
    try {
      final processedSlides = <Map<String, dynamic>>[];
      
      for (final slide in template.slides) {
        final processedSlide = await _processSlide(slide);
        processedSlides.add(processedSlide);
      }
      
      return {
        'success': true,
        'data': {
          'id': template.id,
          'name': template.name,
          'slides': processedSlides,
          'settings': template.settings.toJson(),
        },
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> _processSlide(SlideModel slide) async {
    final processedLayers = <Map<String, dynamic>>[];
    
    for (final layer in slide.layers) {
      final processedLayer = {
        'id': layer.id,
        'type': layer.type.name,
        'name': layer.name,
        'transform': layer.transform.toJson(),
        'properties': layer.properties.toJson(),
        'isPlaceholder': layer.isPlaceholder,
        'placeholderType': layer.placeholderType,
        'placeholderText': layer.placeholderText,
      };
      processedLayers.add(processedLayer);
    }
    
    return {
      'id': slide.id,
      'name': slide.name,
      'duration': slide.duration,
      'background': slide.background.toJson(),
      'layers': processedLayers,
    };
  }

  // Apply template to project
  Future<Map<String, dynamic>> applyTemplateToProject(String templateId, Map<String, dynamic> projectData) async {
    try {
      final template = await _templateRepository.getTemplate(templateId);
      if (!template['success']) {
        return template;
      }
      
      final templateData = TemplateModel.fromJson(template['data']);
      final appliedProject = await _applyTemplate(templateData, projectData);
      
      return {
        'success': true,
        'data': appliedProject,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> _applyTemplate(TemplateModel template, Map<String, dynamic> projectData) async {
    // Convert template slides to project layers
    final layers = <Map<String, dynamic>>[];
    double currentTime = 0.0;
    
    for (final slide in template.slides) {
      for (final layer in slide.layers) {
        final projectLayer = {
          'id': layer.id,
          'type': layer.type.name,
          'name': layer.name,
          'mediaUrl': layer.mediaUrl,
          'startTime': currentTime,
          'endTime': currentTime + slide.duration,
          'transform': layer.transform.toJson(),
          'properties': layer.properties.toJson(),
          'isPlaceholder': layer.isPlaceholder,
          'placeholderType': layer.placeholderType,
        };
        layers.add(projectLayer);
      }
      currentTime += slide.duration;
    }
    
    return {
      ...projectData,
      'templateId': template.id,
      'layers': layers,
      'settings': {
        ...projectData['settings'] ?? {},
        'width': template.settings.width,
        'height': template.settings.height,
        'fps': template.settings.fps,
        'backgroundColor': template.settings.backgroundColor,
      },
    };
  }

  // Replace placeholders
  Future<Map<String, dynamic>> replacePlaceholders(Map<String, dynamic> projectData, Map<String, dynamic> replacements) async {
    try {
      final layers = List<Map<String, dynamic>>.from(projectData['layers'] ?? []);
      
      for (int i = 0; i < layers.length; i++) {
        final layer = layers[i];
        if (layer['isPlaceholder'] == true) {
          final placeholderType = layer['placeholderType'];
          if (replacements.containsKey(placeholderType)) {
            layers[i] = {
              ...layer,
              'mediaUrl': replacements[placeholderType]['url'],
              'isPlaceholder': false,
              'properties': {
                ...layer['properties'],
                if (placeholderType == 'text') 'text': replacements[placeholderType]['value'],
              },
            };
          }
        }
      }
      
      return {
        'success': true,
        'data': {
          ...projectData,
          'layers': layers,
        },
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Generate template preview
  Future<Map<String, dynamic>> generatePreview(TemplateModel template) async {
    try {
      // Simulate preview generation
      await Future.delayed(Duration(seconds: 2));
      
      final previewUrl = 'https://example.com/previews/${template.id}.mp4';
      
      return {
        'success': true,
        'data': {
          'previewUrl': previewUrl,
          'thumbnailUrl': 'https://example.com/thumbnails/${template.id}.jpg',
          'duration': template.totalDuration,
        },
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }
}
