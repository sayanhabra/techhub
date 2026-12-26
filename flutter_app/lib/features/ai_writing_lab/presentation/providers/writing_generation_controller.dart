import '../../data/writing_analytics.dart';
import 'writing_dashboard_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart'
    show documentLabCreditBalanceProvider;
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import '../../data/writing_repository.dart';
import '../../data/writing_library.dart';
import '../../domain/entities/writing_generation.dart';

final writingRepositoryProvider = Provider<WritingRepository>(
  (ref) =>
      WritingRepositoryImpl(WritingRemoteDatasource(ref.watch(dioProvider))),
);
final writingGenerationProvider =
    NotifierProvider.autoDispose<
      WritingGenerationController,
      AsyncValue<WritingResult?>
    >(WritingGenerationController.new);

class WritingGenerationController extends Notifier<AsyncValue<WritingResult?>> {
  bool historyFailed = false;
  @override
  AsyncValue<WritingResult?> build() {
    ref.watch(authControllerProvider.select((s) => s.user?.id));
    return const AsyncData(null);
  }

  Future<void> generate(WritingRequest request,int expected) async {
    if (state.isLoading) return;
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      state = AsyncError(WritingFailure.unauthorized, StackTrace.current);
      return;
    }
    request.expectedCredits=expected;
    trackWriting(WritingEvent.generationStarted);
    historyFailed = false;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(writingRepositoryProvider).generate(request),
    );
    if(result.hasError){
      trackWriting(WritingEvent.generationFailed);
    } else if(result.value case final WritingResult receipt){
      if(!receipt.replayed){
        trackWriting(WritingEvent.generationSucceeded);
        if(receipt.creditsUsed>0) trackWriting(WritingEvent.creditsUsed,receipt.creditsUsed);
      }
    }
    if (!ref.mounted || ref.read(authControllerProvider).user?.id != user.id) {
      return;
    }
    if (result.value case final WritingResult output) {
      try {
        await ref.read(writingLibraryProvider)!.save(request, result: output);
      } catch (_) {
        historyFailed = true;
      }
      if (!ref.mounted || ref.read(writingOwnerProvider) != user.id) return;
    }
    if(result.error==WritingFailure.priceChanged || result.error==WritingFailure.premium){
      ref.invalidate(writingDashboardProvider);
    }
    ref.invalidate(documentLabCreditBalanceProvider);
    state = result;
  }
}
