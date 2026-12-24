import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:techhub_app/features/image_tools/background_remover/data/services/background_remover_executor.dart';
import 'package:techhub_app/features/image_tools/editor/data/services/image_editor_executor.dart';
import 'package:techhub_app/features/image_tools/passport_photo/data/services/passport_photo_executor.dart';
import 'package:techhub_app/features/image_tools/converter/data/services/image_converter_executor.dart';
import 'package:techhub_app/features/image_tools/crop/data/services/image_crop_executor.dart';
import 'package:techhub_app/features/image_tools/resizer/data/services/image_resizer_executor.dart';
import 'package:techhub_app/features/notes/presentation/controllers/notes_providers.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/data/compress_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/data/images_to_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_executor.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/data/split_pdf_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_scanner_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_history_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_scanner_executor.dart';
import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/gst_calculator_executor.dart';
import 'package:techhub_app/features/tools/data/executors/image_compress_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/data/local_notes_store.dart';
import 'package:techhub_app/features/tools/data/tool_registry.dart';

part 'tools_providers.g.dart';

@Riverpod(keepAlive: true)
LocalNotesStore localNotesStore(Ref ref) {
  return DriftLocalNotesStore(ref.watch(notesRepositoryProvider));
}

@Riverpod(keepAlive: true)
GstCalculatorExecutor gstCalculatorExecutor(Ref ref) {
  return const GstCalculatorExecutor();
}

@Riverpod(keepAlive: true)
UpiQrExecutor upiQrExecutor(Ref ref) {
  return const UpiQrExecutor();
}

@Riverpod(keepAlive: true)
WifiQrExecutor wifiQrExecutor(Ref ref) {
  return const WifiQrExecutor();
}

@Riverpod(keepAlive: true)
DigitalNotesExecutor digitalNotesExecutor(Ref ref) {
  return DigitalNotesExecutor(
    ref.watch(localNotesStoreProvider),
    notesRepository: ref.watch(notesRepositoryProvider),
    metadataStore: ref.watch(noteMetadataStoreProvider),
  );
}

@Riverpod(keepAlive: true)
ImageCompressExecutor imageCompressExecutor(Ref ref) {
  return ImageCompressExecutor();
}

@Riverpod(keepAlive: true)
ImageExportService imageExportService(Ref ref) {
  return DefaultImageExportService();
}

@Riverpod(keepAlive: true)
ToolRegistry toolRegistry(Ref ref) {
  return ToolRegistry([
    ref.watch(gstCalculatorExecutorProvider),
    ref.watch(upiQrExecutorProvider),
    ref.watch(wifiQrExecutorProvider),
    ref.watch(digitalNotesExecutorProvider),
    ref.watch(imageCompressExecutorProvider),
    const ImagesToPdfExecutor(),
    const PdfToImagesExecutor(),
    const MergePdfExecutor(),
    const SplitPdfExecutor(),
    const CompressPdfExecutor(),
    const ImageResizerExecutor(),
    const ImageConverterExecutor(),
    const ImageCropExecutor(),
    const BackgroundRemoverExecutor(),
    const ImageEditorExecutor(),
    const PassportPhotoExecutor(),
    const QrGeneratorExecutor(),
    const QrScannerExecutor(),
    const BarcodeGeneratorExecutor(),
    const BarcodeScannerExecutor(),
    const QrHistoryExecutor(),
  ]);
}
