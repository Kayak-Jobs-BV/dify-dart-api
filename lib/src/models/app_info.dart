/// Basic application information from `GET /info`.
class AppInfo {
  const AppInfo({
    required this.name,
    required this.description,
    required this.tags,
    required this.mode,
    required this.authorName,
  });

  final String name;
  final String description;
  final List<String> tags;
  final String mode;
  final String authorName;

  factory AppInfo.fromJson(Map<String, dynamic> json) => AppInfo(
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        mode: json['mode'] as String? ?? '',
        authorName: json['author_name'] as String? ?? '',
      );

  @override
  String toString() => 'AppInfo(name: $name, mode: $mode)';
}

/// Application meta information from `GET /meta`.
class AppMeta {
  const AppMeta({required this.toolIcons});

  /// Map of tool name → icon (either a URL string or a
  /// `{'background': '#hex', 'content': '😀'}` map).
  final Map<String, dynamic> toolIcons;

  factory AppMeta.fromJson(Map<String, dynamic> json) => AppMeta(
        toolIcons: json['tool_icons'] as Map<String, dynamic>? ?? {},
      );
}

/// WebApp settings from `GET /site`.
class AppSite {
  const AppSite({
    required this.title,
    this.chatColorTheme,
    this.chatColorThemeInverted,
    this.iconType,
    this.icon,
    this.iconBackground,
    this.iconUrl,
    this.description,
    this.copyright,
    this.privacyPolicy,
    this.customDisclaimer,
    this.defaultLanguage,
    this.showWorkflowSteps,
    this.useIconAsAnswerIcon,
  });

  final String title;
  final String? chatColorTheme;
  final bool? chatColorThemeInverted;
  final String? iconType;
  final String? icon;
  final String? iconBackground;
  final String? iconUrl;
  final String? description;
  final String? copyright;
  final String? privacyPolicy;
  final String? customDisclaimer;
  final String? defaultLanguage;
  final bool? showWorkflowSteps;
  final bool? useIconAsAnswerIcon;

  factory AppSite.fromJson(Map<String, dynamic> json) => AppSite(
        title: json['title'] as String? ?? '',
        chatColorTheme: json['chat_color_theme'] as String?,
        chatColorThemeInverted:
            json['chat_color_theme_inverted'] as bool?,
        iconType: json['icon_type'] as String?,
        icon: json['icon'] as String?,
        iconBackground: json['icon_background'] as String?,
        iconUrl: json['icon_url'] as String?,
        description: json['description'] as String?,
        copyright: json['copyright'] as String?,
        privacyPolicy: json['privacy_policy'] as String?,
        customDisclaimer: json['custom_disclaimer'] as String?,
        defaultLanguage: json['default_language'] as String?,
        showWorkflowSteps: json['show_workflow_steps'] as bool?,
        useIconAsAnswerIcon: json['use_icon_as_answer_icon'] as bool?,
      );

  @override
  String toString() => 'AppSite(title: $title)';
}
