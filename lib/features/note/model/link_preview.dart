import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_preview.freezed.dart';

part 'link_preview.g.dart';

@Freezed(fromJson: true, toJson: true)
abstract class LinkPreview with _$LinkPreview {
  const factory LinkPreview({
    required String title,
    required String host,
    String? description,
  }) = _LinkPreview;

  factory LinkPreview.fromJson(Map<String, dynamic> json) =>
      _$LinkPreviewFromJson(json);
}
