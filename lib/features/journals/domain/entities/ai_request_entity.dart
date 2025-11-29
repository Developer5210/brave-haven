class MyAiMsgRequestEntity {
  final String? text, voiceUrl, voicePath;
  final List<String> customRedFlags, customGreenFlags;

  const MyAiMsgRequestEntity({
    this.text,
    this.voiceUrl,
    this.voicePath,
    this.customRedFlags = const [],
    this.customGreenFlags = const [],
  });
}
