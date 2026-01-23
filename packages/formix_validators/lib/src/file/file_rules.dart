import 'package:formix_core/formix_core.dart';

/// Represents a file for validation purposes.
///
/// This is a platform-agnostic representation that works with
/// File, XFile, bytes, or any file source.
class FileInfo {
  /// The file name including extension.
  final String name;

  /// The file size in bytes.
  final int size;

  /// The MIME type of the file (optional).
  final String? mimeType;

  /// The file extension (derived from name if not provided).
  final String extension;

  /// Creates a [FileInfo] instance.
  FileInfo({
    required this.name,
    required this.size,
    this.mimeType,
    String? extension,
  }) : extension = extension ?? _extractExtension(name);

  static String _extractExtension(String name) {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == name.length - 1) return '';
    return name.substring(dotIndex + 1).toLowerCase();
  }
}

/// Factory class for creating file validation rules.
///
/// Works with [FileInfo] objects for platform-agnostic validation.
///
/// ## Example
///
/// ```dart
/// final avatarValidator = Validate.all<FileInfo, String>([
///   FileRules.maxSize(5 * 1024 * 1024, error: 'Max 5MB'),
///   FileRules.imageOnly(error: 'Only images allowed'),
/// ]);
/// ```
abstract final class FileRules {
  /// Validates that the file size is at most [maxBytes].
  ///
  /// ```dart
  /// FileRules.maxSize(5 * 1024 * 1024, error: 'Max 5MB')
  /// ```
  static Rule<FileInfo, E> maxSize<E>(int maxBytes, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.size <= maxBytes,
        error: error,
      );

  /// Validates that the file size is at least [minBytes].
  ///
  /// ```dart
  /// FileRules.minSize(1024, error: 'Min 1KB')
  /// ```
  static Rule<FileInfo, E> minSize<E>(int minBytes, {required E error}) =>
      PredicateRule(
        predicate: (value) => value.size >= minBytes,
        error: error,
      );

  /// Validates that the file has one of the allowed [extensions].
  ///
  /// Extensions should be lowercase without the dot.
  ///
  /// ```dart
  /// FileRules.extension(['jpg', 'png', 'gif'], error: 'Invalid format')
  /// ```
  static Rule<FileInfo, E> extension<E>(
    List<String> extensions, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) =>
            extensions.map((e) => e.toLowerCase()).contains(value.extension),
        error: error,
      );

  /// Validates that the file has one of the allowed MIME [types].
  ///
  /// ```dart
  /// FileRules.mimeType(['image/jpeg', 'image/png'], error: 'Invalid type')
  /// ```
  static Rule<FileInfo, E> mimeType<E>(
    List<String> types, {
    required E error,
  }) =>
      PredicateRule(
        predicate: (value) =>
            value.mimeType != null && types.contains(value.mimeType),
        error: error,
      );

  /// Validates that the file is an image.
  ///
  /// Checks for common image extensions and MIME types.
  ///
  /// ```dart
  /// FileRules.imageOnly(error: 'Only images allowed')
  /// ```
  static Rule<FileInfo, E> imageOnly<E>({required E error}) {
    const imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'svg'];
    return PredicateRule(
      predicate: (value) {
        if (value.mimeType != null) {
          return value.mimeType!.startsWith('image/');
        }
        return imageExtensions.contains(value.extension);
      },
      error: error,
    );
  }

  /// Validates that the file is a video.
  ///
  /// Checks for common video extensions and MIME types.
  ///
  /// ```dart
  /// FileRules.videoOnly(error: 'Only videos allowed')
  /// ```
  static Rule<FileInfo, E> videoOnly<E>({required E error}) {
    const videoExtensions = ['mp4', 'mov', 'avi', 'mkv', 'webm', 'flv', 'wmv'];
    return PredicateRule(
      predicate: (value) {
        if (value.mimeType != null) {
          return value.mimeType!.startsWith('video/');
        }
        return videoExtensions.contains(value.extension);
      },
      error: error,
    );
  }

  /// Validates that the file is a document.
  ///
  /// Checks for common document extensions.
  ///
  /// ```dart
  /// FileRules.documentOnly(error: 'Only documents allowed')
  /// ```
  static Rule<FileInfo, E> documentOnly<E>({required E error}) {
    const docExtensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'rtf'];
    return PredicateRule(
      predicate: (value) {
        if (value.mimeType != null) {
          return value.mimeType!.startsWith('application/') ||
              value.mimeType == 'text/plain';
        }
        return docExtensions.contains(value.extension);
      },
      error: error,
    );
  }
}
