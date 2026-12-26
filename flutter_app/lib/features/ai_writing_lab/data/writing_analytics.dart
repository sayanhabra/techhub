import 'package:shared_preferences/shared_preferences.dart';

enum WritingEvent {toolOpened,generationStarted,generationSucceeded,generationFailed,creditsUsed,upgradeClicked,draftSaved,contentCopied}

// Aggregate device counters only. No string payload, identity or document ID.
Future<void> trackWriting(WritingEvent event,[int amount=1]) async {
  try {
    final prefs=await SharedPreferences.getInstance();
    final key='writing.metrics.${event.name}';
    await prefs.setInt(key,(prefs.getInt(key)??0)+amount);
  } catch (_) {
    // Telemetry must never interrupt a billed operation.
  }
}
