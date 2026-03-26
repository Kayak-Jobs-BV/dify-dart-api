/// A citation / attribution entry returned in message metadata.
class RetrieverResource {
  const RetrieverResource({
    required this.position,
    required this.datasetId,
    required this.datasetName,
    required this.documentId,
    required this.documentName,
    required this.segmentId,
    required this.score,
    required this.content,
  });

  final int position;
  final String datasetId;
  final String datasetName;
  final String documentId;
  final String documentName;
  final String segmentId;
  final double score;
  final String content;

  factory RetrieverResource.fromJson(Map<String, dynamic> json) =>
      RetrieverResource(
        position: (json['position'] as num).toInt(),
        datasetId: json['dataset_id'] as String,
        datasetName: json['dataset_name'] as String,
        documentId: json['document_id'] as String,
        documentName: json['document_name'] as String,
        segmentId: json['segment_id'] as String,
        score: (json['score'] as num).toDouble(),
        content: json['content'] as String,
      );

  Map<String, dynamic> toJson() => {
        'position': position,
        'dataset_id': datasetId,
        'dataset_name': datasetName,
        'document_id': documentId,
        'document_name': documentName,
        'segment_id': segmentId,
        'score': score,
        'content': content,
      };

  @override
  String toString() =>
      'RetrieverResource(datasetName: $datasetName, documentName: $documentName, score: $score)';
}
