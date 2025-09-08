import 'package:get/get.dart';
import 'dart:async';
import '../../data/models/draft_model.dart';
import '../../data/models/video_project_model.dart';
import '../../data/repositories/draft_repository.dart';
import '../../data/providers/local_storage_provider.dart';

class DraftController extends GetxController {
  final DraftRepository _draftRepository = Get.find<DraftRepository>();
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();

  // Draft management
  RxList<DraftModel> drafts = <DraftModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool autoSaveEnabled = true.obs;

  // Auto-save
  Timer? _autoSaveTimer;
  RxString autoSaveStatus = 'Saved'.obs;
  RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadDrafts();
    _startAutoSave();
  }

  @override
  void onClose() {
    _stopAutoSave();
    super.onClose();
  }

  // Load all drafts
  Future<void> loadDrafts() async {
    try {
      isLoading.value = true;
      
      // Load from local storage first
      final localDrafts = _localStorage.getDrafts();
      if (localDrafts.isNotEmpty) {
        drafts.assignAll(
          localDrafts.values
              .map((data) => DraftModel.fromJson(data))
              .toList()
        );
      }

      // Then sync with server
      final result = await _draftRepository.getUserDrafts();
      if (result['success']) {
        final serverDrafts = (result['data'] as List)
            .map((data) => DraftModel.fromJson(data))
            .toList();
        
        // Merge server drafts with local drafts
        _mergeDrafts(serverDrafts);
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to load drafts: $error');
    } finally {
      isLoading.value = false;
    }
  }

  // Create new draft
  Future<DraftModel> createDraft({
    required VideoProjectModel project,
    DraftType type = DraftType.manual,
    String? name,
  }) async {
    final draft = DraftModel(
      userId: project.userId,
      projectId: project.id,
      name: name ?? '${project.name} - Draft',
      type: type,
      data: project.toJson(),
      metadata: DraftMetadata(
        duration: project.totalDuration,
        layerCount: project.layers.length,
        fileSize: _calculateProjectSize(project),
      ),
    );

    await saveDraft(draft);
    return draft;
  }

  // Save draft
  Future<void> saveDraft(DraftModel draft) async {
    try {
      isSaving.value = true;
      autoSaveStatus.value = 'Saving...';

      // Save locally first
      await _localStorage.saveDraft(draft.id, draft.toJson());

      // Then save to server
      final result = await _draftRepository.createDraft(draft.toJson());
      
      if (result['success']) {
        // Update draft with server data if needed
        final serverDraft = DraftModel.fromJson(result['data']);
        draft = serverDraft;
        
        // Update in local list
        final index = drafts.indexWhere((d) => d.id == draft.id);
        if (index >= 0) {
          drafts[index] = draft;
        } else {
          drafts.add(draft);
        }
        
        autoSaveStatus.value = 'Saved';
      } else {
        autoSaveStatus.value = 'Save failed';
      }
    } catch (error) {
      autoSaveStatus.value = 'Save failed';
      Get.snackbar('Error', 'Failed to save draft: $error');
    } finally {
      isSaving.value = false;
    }
  }

  // Update existing draft
  Future<void> updateDraft(DraftModel draft) async {
    try {
      isSaving.value = true;
      autoSaveStatus.value = 'Saving...';

      // Update locally
      await _localStorage.saveDraft(draft.id, draft.toJson());

      // Update on server
      final result = await _draftRepository.updateDraft(draft.id, draft.toJson());
      
      if (result['success']) {
        final index = drafts.indexWhere((d) => d.id == draft.id);
        if (index >= 0) {
          drafts[index] = draft.copyWith(updatedAt: DateTime.now());
        }
        autoSaveStatus.value = 'Saved';
      } else {
        autoSaveStatus.value = 'Save failed';
      }
    } catch (error) {
      autoSaveStatus.value = 'Save failed';
      Get.snackbar('Error', 'Failed to update draft: $error');
    } finally {
      isSaving.value = false;
    }
  }

  // Delete draft
  Future<void> deleteDraft(String draftId) async {
    try {
      final result = await _draftRepository.deleteDraft(draftId);
      
      if (result['success']) {
        drafts.removeWhere((d) => d.id == draftId);
        await _localStorage.deleteDraft(draftId);
        Get.snackbar('Success', 'Draft deleted');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to delete draft: $error');
    }
  }

  // Restore project from draft
  Future<VideoProjectModel?> restoreFromDraft(DraftModel draft) async {
    try {
      final result = await _draftRepository.restoreFromDraft(draft.id);
      
      if (result['success']) {
        final project = VideoProjectModel.fromJson(result['data']);
        Get.snackbar('Success', 'Project restored from draft');
        return project;
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to restore draft: $error');
    }
    return null;
  }

  // Auto-save functionality
  void _startAutoSave() {
    if (!autoSaveEnabled.value) return;
    
    _autoSaveTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      _performAutoSave();
    });
  }

  void _stopAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
  }

  Future<void> _performAutoSave() async {
    // This would be called by the video editor controller
    // when the project changes and auto-save is enabled
    if (isSaving.value) return;
    
    // Get current project from video editor controller
    // final videoController = Get.find<VideoEditorController>();
    // final currentProject = videoController.currentProject.value;
    // 
    // if (currentProject != null) {
    //   await createDraft(
    //     project: currentProject,
    //     type: DraftType.auto,
    //     name: 'Auto-save ${DateTime.now().toIso8601String()}',
    //   );
    // }
  }

  void toggleAutoSave(bool enabled) {
    autoSaveEnabled.value = enabled;
    if (enabled) {
      _startAutoSave();
    } else {
      _stopAutoSave();
    }
  }

  // Clean up old drafts
  Future<void> cleanupOldDrafts() async {
    final now = DateTime.now();
    final expiredDrafts = drafts.where((draft) => 
      draft.expiresAt.isBefore(now) || 
      (draft.type == DraftType.auto && 
       now.difference(draft.createdAt).inDays > 7)
    ).toList();

    for (final draft in expiredDrafts) {
      await deleteDraft(draft.id);
    }
  }

  // Helper methods
  void _mergeDrafts(List<DraftModel> serverDrafts) {
    final Map<String, DraftModel> mergedDrafts = {};
    
    // Add local drafts
    for (final draft in drafts) {
      mergedDrafts[draft.id] = draft;
    }
    
    // Merge server drafts (server wins for conflicts)
    for (final serverDraft in serverDrafts) {
      final localDraft = mergedDrafts[serverDraft.id];
      if (localDraft == null || serverDraft.updatedAt.isAfter(localDraft.updatedAt)) {
        mergedDrafts[serverDraft.id] = serverDraft;
      }
    }
    
    drafts.assignAll(mergedDrafts.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));
  }

  int _calculateProjectSize(VideoProjectModel project) {
    // Rough estimation of project size based on layers and settings
    int size = project.toJson().toString().length;
    size += project.layers.length * 1000; // Estimate per layer
    return size;
  }

  // Getters
  List<DraftModel> get userDrafts => drafts.where((d) => d.type == DraftType.manual).toList();
  List<DraftModel> get autoSaves => drafts.where((d) => d.type == DraftType.auto).toList();
  List<DraftModel> get recentDrafts => drafts.take(5).toList();
}
