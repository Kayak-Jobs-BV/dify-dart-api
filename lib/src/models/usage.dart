/// Token usage and cost information returned by the API.
class Usage {
  const Usage({
    required this.promptTokens,
    required this.completionTokens,
    required this.totalTokens,
    this.promptUnitPrice,
    this.promptPriceUnit,
    this.promptPrice,
    this.completionUnitPrice,
    this.completionPriceUnit,
    this.completionPrice,
    this.totalPrice,
    this.currency,
    this.latency,
  });

  final int promptTokens;
  final int completionTokens;
  final int totalTokens;
  final String? promptUnitPrice;
  final String? promptPriceUnit;
  final String? promptPrice;
  final String? completionUnitPrice;
  final String? completionPriceUnit;
  final String? completionPrice;
  final String? totalPrice;
  final String? currency;
  final double? latency;

  factory Usage.fromJson(Map<String, dynamic> json) => Usage(
        promptTokens: (json['prompt_tokens'] as num?)?.toInt() ?? 0,
        completionTokens: (json['completion_tokens'] as num?)?.toInt() ?? 0,
        totalTokens: (json['total_tokens'] as num?)?.toInt() ?? 0,
        promptUnitPrice: json['prompt_unit_price'] as String?,
        promptPriceUnit: json['prompt_price_unit'] as String?,
        promptPrice: json['prompt_price'] as String?,
        completionUnitPrice: json['completion_unit_price'] as String?,
        completionPriceUnit: json['completion_price_unit'] as String?,
        completionPrice: json['completion_price'] as String?,
        totalPrice: json['total_price'] as String?,
        currency: json['currency'] as String?,
        latency: (json['latency'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'prompt_tokens': promptTokens,
        'completion_tokens': completionTokens,
        'total_tokens': totalTokens,
        if (promptUnitPrice != null) 'prompt_unit_price': promptUnitPrice,
        if (promptPriceUnit != null) 'prompt_price_unit': promptPriceUnit,
        if (promptPrice != null) 'prompt_price': promptPrice,
        if (completionUnitPrice != null)
          'completion_unit_price': completionUnitPrice,
        if (completionPriceUnit != null)
          'completion_price_unit': completionPriceUnit,
        if (completionPrice != null) 'completion_price': completionPrice,
        if (totalPrice != null) 'total_price': totalPrice,
        if (currency != null) 'currency': currency,
        if (latency != null) 'latency': latency,
      };

  @override
  String toString() =>
      'Usage(promptTokens: $promptTokens, completionTokens: $completionTokens, '
      'totalTokens: $totalTokens, currency: $currency)';
}
