import 'dart:convert';

import 'package:wuxia/gen/rumgap/v1/chapter.pb.dart';

/// Route names for the manga detail and chapter reader screens, shared
/// between the places that navigate to them and main.dart's onGenerateRoute,
/// which reconstructs either screen from just the URL -- needed because a
/// direct Navigator.push carries the already-loaded objects, but a page
/// refresh (or a deep link) only has whatever survived in the URL.
String mangaRouteName(int mangaId) => 'manga/$mangaId';

String chapterRouteName({required int mangaId, required int sourceId, required int chapterIndex}) =>
    'manga/$mangaId/source/$sourceId/chapter/$chapterIndex';

String chapterRouteNameFor({required int mangaId, required ChapterReply chapter}) =>
    chapterRouteName(mangaId: mangaId, sourceId: chapter.mangaSourceId, chapterIndex: chapter.index.toInt());

class MangaRouteMatch {
  final int mangaId;

  const MangaRouteMatch(this.mangaId);
}

class ChapterRouteMatch {
  final int mangaId;
  final int sourceId;
  final int chapterIndex;

  const ChapterRouteMatch({required this.mangaId, required this.sourceId, required this.chapterIndex});
}

final _mangaRoutePattern = RegExp(r'^manga/(\d+)$');
final _chapterRoutePattern = RegExp(r'^manga/(\d+)/source/(\d+)/chapter/(\d+)$');

MangaRouteMatch? matchMangaRoute(String routeName) {
  final match = _mangaRoutePattern.firstMatch(routeName);
  if (match == null) return null;
  return MangaRouteMatch(int.parse(match.group(1)!));
}

ChapterRouteMatch? matchChapterRoute(String routeName) {
  final match = _chapterRoutePattern.firstMatch(routeName);
  if (match == null) return null;
  return ChapterRouteMatch(
    mangaId: int.parse(match.group(1)!),
    sourceId: int.parse(match.group(2)!),
    chapterIndex: int.parse(match.group(3)!),
  );
}

String profileRouteName(String username) => 'user/${Uri.encodeComponent(username)}';

String commentsRouteName(int mangaId) => 'manga/$mangaId/comments';

String commentThreadRouteName(int commentId) => 'comment/$commentId';

final _profileRoutePattern = RegExp(r'^user/([^/]+)$');
final _commentsRoutePattern = RegExp(r'^manga/(\d+)/comments$');
final _commentThreadRoutePattern = RegExp(r'^comment/(\d+)$');

String? matchProfileRoute(String routeName) {
  final match = _profileRoutePattern.firstMatch(routeName);
  return match == null ? null : Uri.decodeComponent(match.group(1)!);
}

int? matchCommentsRoute(String routeName) {
  final match = _commentsRoutePattern.firstMatch(routeName);
  return match == null ? null : int.parse(match.group(1)!);
}

int? matchCommentThreadRoute(String routeName) {
  final match = _commentThreadRoutePattern.firstMatch(routeName);
  return match == null ? null : int.parse(match.group(1)!);
}

/// `open/<base64url of the url>`: asks to open the manga behind a source page
/// URL (e.g. from the browser extension) and replaces itself with
/// `manga/<id>`. Base64url instead of percent-encoding, because its characters
/// survive the browser and Flutter's URL handling unchanged, so the URL is
/// always decoded exactly once.
String openUrlRouteName(String url) => 'open/${base64Url.encode(utf8.encode(url)).replaceAll('=', '')}';

final _openUrlRoutePattern = RegExp(r'^/?open/([A-Za-z0-9_-]+)$');

String? matchOpenUrlRoute(String routeName) {
  final match = _openUrlRoutePattern.firstMatch(routeName);
  if (match == null) return null;
  final String url;
  try {
    url = utf8.decode(base64Url.decode(base64Url.normalize(match.group(1)!)));
  } on FormatException {
    return null;
  }
  final uri = Uri.tryParse(url);
  return uri != null && uri.hasAuthority && (uri.isScheme('http') || uri.isScheme('https')) ? url : null;
}
