/// Full application parameter configuration from `GET /parameters`.
class AppParameters {
  const AppParameters({
    this.openingStatement,
    this.suggestedQuestions,
    this.suggestedQuestionsAfterAnswer,
    this.speechToText,
    this.textToSpeech,
    this.retrieverResource,
    this.annotationReply,
    this.userInputForm,
    this.fileUpload,
    this.systemParameters,
  });

  final String? openingStatement;
  final List<String>? suggestedQuestions;
  final FeatureFlag? suggestedQuestionsAfterAnswer;
  final FeatureFlag? speechToText;
  final TextToSpeechConfig? textToSpeech;
  final FeatureFlag? retrieverResource;
  final FeatureFlag? annotationReply;
  final List<Map<String, dynamic>>? userInputForm;
  final FileUploadConfig? fileUpload;
  final SystemParameters? systemParameters;

  factory AppParameters.fromJson(Map<String, dynamic> json) => AppParameters(
        openingStatement: json['opening_statement'] as String?,
        suggestedQuestions: (json['suggested_questions'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList(),
        suggestedQuestionsAfterAnswer:
            json['suggested_questions_after_answer'] != null
                ? FeatureFlag.fromJson(json['suggested_questions_after_answer']
                    as Map<String, dynamic>)
                : null,
        speechToText: json['speech_to_text'] != null
            ? FeatureFlag.fromJson(
                json['speech_to_text'] as Map<String, dynamic>)
            : null,
        textToSpeech: json['text_to_speech'] != null
            ? TextToSpeechConfig.fromJson(
                json['text_to_speech'] as Map<String, dynamic>)
            : null,
        retrieverResource: json['retriever_resource'] != null
            ? FeatureFlag.fromJson(
                json['retriever_resource'] as Map<String, dynamic>)
            : null,
        annotationReply: json['annotation_reply'] != null
            ? FeatureFlag.fromJson(
                json['annotation_reply'] as Map<String, dynamic>)
            : null,
        userInputForm: (json['user_input_form'] as List<dynamic>?)
            ?.map((e) => e as Map<String, dynamic>)
            .toList(),
        fileUpload: json['file_upload'] != null
            ? FileUploadConfig.fromJson(
                json['file_upload'] as Map<String, dynamic>)
            : null,
        systemParameters: json['system_parameters'] != null
            ? SystemParameters.fromJson(
                json['system_parameters'] as Map<String, dynamic>)
            : null,
      );
}

/// A simple `{ "enabled": bool }` feature flag.
class FeatureFlag {
  const FeatureFlag({required this.enabled});

  final bool enabled;

  factory FeatureFlag.fromJson(Map<String, dynamic> json) =>
      FeatureFlag(enabled: json['enabled'] as bool? ?? false);
}

/// TTS configuration block.
class TextToSpeechConfig {
  const TextToSpeechConfig({
    required this.enabled,
    this.voice,
    this.language,
    this.autoPlay,
  });

  final bool enabled;
  final String? voice;
  final String? language;
  final String? autoPlay;

  factory TextToSpeechConfig.fromJson(Map<String, dynamic> json) =>
      TextToSpeechConfig(
        enabled: json['enabled'] as bool? ?? false,
        voice: json['voice'] as String?,
        language: json['language'] as String?,
        autoPlay: json['autoPlay'] as String?,
      );
}

/// File upload limits per media type.
class FileUploadConfig {
  const FileUploadConfig({
    this.document,
    this.image,
    this.audio,
    this.video,
    this.custom,
  });

  final FileTypeConfig? document;
  final FileTypeConfig? image;
  final FileTypeConfig? audio;
  final FileTypeConfig? video;
  final FileTypeConfig? custom;

  factory FileUploadConfig.fromJson(Map<String, dynamic> json) =>
      FileUploadConfig(
        document: json['document'] != null
            ? FileTypeConfig.fromJson(
                json['document'] as Map<String, dynamic>)
            : null,
        image: json['image'] != null
            ? FileTypeConfig.fromJson(json['image'] as Map<String, dynamic>)
            : null,
        audio: json['audio'] != null
            ? FileTypeConfig.fromJson(json['audio'] as Map<String, dynamic>)
            : null,
        video: json['video'] != null
            ? FileTypeConfig.fromJson(json['video'] as Map<String, dynamic>)
            : null,
        custom: json['custom'] != null
            ? FileTypeConfig.fromJson(json['custom'] as Map<String, dynamic>)
            : null,
      );
}

/// Per-type file upload config.
class FileTypeConfig {
  const FileTypeConfig({
    required this.enabled,
    required this.numberLimits,
    required this.transferMethods,
  });

  final bool enabled;
  final int numberLimits;
  final List<String> transferMethods;

  factory FileTypeConfig.fromJson(Map<String, dynamic> json) =>
      FileTypeConfig(
        enabled: json['enabled'] as bool? ?? false,
        numberLimits: (json['number_limits'] as num?)?.toInt() ?? 3,
        transferMethods: (json['transfer_methods'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
}

/// System size limits for file uploads.
class SystemParameters {
  const SystemParameters({
    required this.fileSizeLimit,
    required this.imageFileSizeLimit,
    required this.audioFileSizeLimit,
    required this.videoFileSizeLimit,
  });

  final int fileSizeLimit;
  final int imageFileSizeLimit;
  final int audioFileSizeLimit;
  final int videoFileSizeLimit;

  factory SystemParameters.fromJson(Map<String, dynamic> json) =>
      SystemParameters(
        fileSizeLimit: (json['file_size_limit'] as num?)?.toInt() ?? 15,
        imageFileSizeLimit:
            (json['image_file_size_limit'] as num?)?.toInt() ?? 10,
        audioFileSizeLimit:
            (json['audio_file_size_limit'] as num?)?.toInt() ?? 50,
        videoFileSizeLimit:
            (json['video_file_size_limit'] as num?)?.toInt() ?? 100,
      );
}
