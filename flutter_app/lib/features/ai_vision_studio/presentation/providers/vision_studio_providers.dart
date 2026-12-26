import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_remote_datasource.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_catalog_state.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/services/vision_studio_service.dart';

final visionStudioServiceProvider = Provider<VisionStudioService>((ref) {
  return const VisionStudioService();
});

final visionRemoteDatasourceProvider = Provider<VisionRemoteDatasource>((ref) {
  return VisionRemoteDatasource(ref.watch(dioProvider));
});

final visionRemoteCatalogProvider =
    FutureProvider.autoDispose<VisionRemoteCatalog>((ref) async {
      final cancelToken = CancelToken();
      ref.onDispose(cancelToken.cancel);
      return ref
          .watch(visionRemoteDatasourceProvider)
          .fetchFeatures(cancelToken: cancelToken);
    });
