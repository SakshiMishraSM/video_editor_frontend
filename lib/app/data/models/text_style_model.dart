class TextStyleModel {
  String fontFamily;
  double fontSize;
  String fontWeight;
  String fontStyle;
  String color;
  String? backgroundColor;
  double lineHeight;
  double letterSpacing;
  double wordSpacing;
  TextAlign textAlign;
  TextDecorationStyle decoration;
  TextShadowModel? shadow;
  TextStrokeModel? stroke;
  List<TextAnimationModel> animations;

  TextStyleModel({
    this.fontFamily = 'Roboto',
    this.fontSize = 16.0,
    this.fontWeight = 'normal',
    this.fontStyle = 'normal',
    this.color = '#000000',
    this.backgroundColor,
    this.lineHeight = 1.2,
    this.letterSpacing = 0.0,
    this.wordSpacing = 0.0,
    this.textAlign = TextAlign.center,
    this.decoration = TextDecorationStyle.none,
    this.shadow,
    this.stroke,
    this.animations = const [],
  });

  factory TextStyleModel.fromJson(Map<String, dynamic> json) {
    return TextStyleModel(
      fontFamily: json['fontFamily'] ?? 'Roboto',
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16.0,
      fontWeight: json['fontWeight'] ?? 'normal',
      fontStyle: json['fontStyle'] ?? 'normal',
      color: json['color'] ?? '#000000',
      backgroundColor: json['backgroundColor'],
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.2,
      letterSpacing: (json['letterSpacing'] as num?)?.toDouble() ?? 0.0,
      wordSpacing: (json['wordSpacing'] as num?)?.toDouble() ?? 0.0,
      textAlign: TextAlign.values.firstWhere(
        (e) => e.name == json['textAlign'],
        orElse: () => TextAlign.center,
      ),
      decoration: TextDecorationStyle.values.firstWhere(
        (e) => e.name == json['decoration'],
        orElse: () => TextDecorationStyle.none,
      ),
      shadow: json['shadow'] != null 
        ? TextShadowModel.fromJson(json['shadow']) 
        : null,
      stroke: json['stroke'] != null 
        ? TextStrokeModel.fromJson(json['stroke']) 
        : null,
      animations: json['animations'] != null
        ? (json['animations'] as List).map((a) => TextAnimationModel.fromJson(a)).toList()
        : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fontFamily': fontFamily,
      'fontSize': fontSize,
      'fontWeight': fontWeight,
      'fontStyle': fontStyle,
      'color': color,
      'backgroundColor': backgroundColor,
      'lineHeight': lineHeight,
      'letterSpacing': letterSpacing,
      'wordSpacing': wordSpacing,
      'textAlign': textAlign.name,
      'decoration': decoration.name,
      'shadow': shadow?.toJson(),
      'stroke': stroke?.toJson(),
      'animations': animations.map((a) => a.toJson()).toList(),
    };
  }

  TextStyleModel copyWith({
    String? fontFamily,
    double? fontSize,
    String? fontWeight,
    String? fontStyle,
    String? color,
    String? backgroundColor,
    double? lineHeight,
    double? letterSpacing,
    double? wordSpacing,
    TextAlign? textAlign,
    TextDecorationStyle? decoration,
    TextShadowModel? shadow,
    TextStrokeModel? stroke,
    List<TextAnimationModel>? animations,
  }) {
    return TextStyleModel(
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      color: color ?? this.color,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      lineHeight: lineHeight ?? this.lineHeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      wordSpacing: wordSpacing ?? this.wordSpacing,
      textAlign: textAlign ?? this.textAlign,
      decoration: decoration ?? this.decoration,
      shadow: shadow ?? this.shadow,
      stroke: stroke ?? this.stroke,
      animations: animations ?? this.animations,
    );
  }
}

enum TextAlign { left, center, right, justify }
enum TextDecorationStyle { none, underline, overline, lineThrough }

class TextShadowModel {
  String color;
  double offsetX;
  double offsetY;
  double blurRadius;

  TextShadowModel({
    this.color = '#000000',
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.blurRadius = 0.0,
  });

  factory TextShadowModel.fromJson(Map<String, dynamic> json) {
    return TextShadowModel(
      color: json['color'] ?? '#000000',
      offsetX: (json['offsetX'] as num?)?.toDouble() ?? 0.0,
      offsetY: (json['offsetY'] as num?)?.toDouble() ?? 0.0,
      blurRadius: (json['blurRadius'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'color': color,
      'offsetX': offsetX,
      'offsetY': offsetY,
      'blurRadius': blurRadius,
    };
  }
}

class TextStrokeModel {
  String color;
  double width;

  TextStrokeModel({
    this.color = '#000000',
    this.width = 1.0,
  });

  factory TextStrokeModel.fromJson(Map<String, dynamic> json) {
    return TextStrokeModel(
      color: json['color'] ?? '#000000',
      width: (json['width'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'color': color,
      'width': width,
    };
  }
}

class TextAnimationModel {
  String type;
  double duration;
  double delay;
  String easing;
  bool repeat;
  Map<String, dynamic> properties;

  TextAnimationModel({
    required this.type,
    this.duration = 1.0,
    this.delay = 0.0,
    this.easing = 'ease-in-out',
    this.repeat = false,
    this.properties = const {},
  });

  factory TextAnimationModel.fromJson(Map<String, dynamic> json) {
    return TextAnimationModel(
      type: json['type'],
      duration: (json['duration'] as num?)?.toDouble() ?? 1.0,
      delay: (json['delay'] as num?)?.toDouble() ?? 0.0,
      easing: json['easing'] ?? 'ease-in-out',
      repeat: json['repeat'] ?? false,
      properties: Map<String, dynamic>.from(json['properties'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'duration': duration,
      'delay': delay,
      'easing': easing,
      'repeat': repeat,
      'properties': properties,
    };
  }
}
