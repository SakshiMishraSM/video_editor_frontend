import 'package:get/get.dart';
import '../../data/models/layer_model.dart';

class LayerController extends GetxController {
  RxList<LayerModel> layers = <LayerModel>[].obs;
  RxList<String> selectedLayers = <String>[].obs;
  Rx<LayerModel?> selectedLayer = Rx<LayerModel?>(null);
  RxString blendMode = 'Normal'.obs;

  void addLayer(LayerModel layer) {
    layers.add(layer);
  }

  void removeLayer(String layerId) {
    layers.removeWhere((layer) => layer.id == layerId);
    selectedLayers.remove(layerId);
    if (selectedLayer.value?.id == layerId) {
      selectedLayer.value = null;
    }
  }

  void selectLayer(String layerId) {
    selectedLayer.value = layers.firstWhere((layer) => layer.id == layerId);
  }

  void selectAllLayers() {
    selectedLayers.assignAll(layers.map((layer) => layer.id));
  }

  void deselectAllLayers() {
    selectedLayers.clear();
    selectedLayer.value = null;
  }

  void deleteSelectedLayers() {
    for (String layerId in selectedLayers) {
      removeLayer(layerId);
    }
  }

  void reorderLayers(int oldIndex, int newIndex) {
    final layer = layers.removeAt(oldIndex);
    layers.insert(newIndex, layer);
  }

  void toggleLayerVisibility(String layerId, bool visible) {
    final index = layers.indexWhere((layer) => layer.id == layerId);
    if (index >= 0) {
      layers[index] = layers[index].copyWith(visible: visible);
    }
  }

  void setBlendMode(String mode) {
    blendMode.value = mode;
  }

  void addVideoLayer() {
    // Implementation for adding video layer
  }

  void addImageLayer() {
    // Implementation for adding image layer
  }

  void addTextLayer() {
    // Implementation for adding text layer
  }

  void addAudioLayer() {
    // Implementation for adding audio layer
  }

  void addStickerLayer() {
    // Implementation for adding sticker layer
  }
}
