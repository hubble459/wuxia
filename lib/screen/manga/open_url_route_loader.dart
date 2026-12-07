import 'package:flutter/material.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:wuxia/api.dart';
import 'package:wuxia/gen/rumgap/v1/manga.pb.dart';
import 'package:wuxia/partial/offline_notice.dart';
import 'package:wuxia/util/app_routes.dart';
import 'package:wuxia/util/session.dart';
import 'package:wuxia/util/tools.dart';

/// Resolves the `open/<base64url>` route: once the user confirms, asks rumgap
/// for the manga behind a source page URL (creating it if this is the first
/// time it's seen), then replaces itself with `manga/<id>` so a refresh lands
/// on the manga itself instead of scraping the URL again.
///
/// Asks first because any website can link here: without it, a click on a
/// stranger's link would make the server fetch whatever URL they chose.
class OpenUrlRouteLoader extends StatefulWidget {
  final String url;

  const OpenUrlRouteLoader({super.key, required this.url});

  @override
  State<OpenUrlRouteLoader> createState() => _OpenUrlRouteLoaderState();
}

class _OpenUrlRouteLoaderState extends State<OpenUrlRouteLoader> {
  /// Null until the user confirms.
  Future<MangaReply>? _future;

  Future<MangaReply> _load() async {
    final manga = await api.manga.findOrCreate(MangaRequest(url: widget.url), options: API.longRunningOptions);
    // Only replace this route while it's on top: after a back press it may
    // still be mounted (popping, or under another route).
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pushReplacementNamed(mangaRouteName(manga.id));
    }
    return manga;
  }

  void _open() => setState(() => _future = _load());

  void _cancel() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('root_nav');
    }
  }

  @override
  void initState() {
    super.initState();
    restoreSession().then((_) {
      if (!mounted) return;
      if (API.isLoggedIn) {
        setState(() {}); // Enables "Open".
        return;
      }
      // Log in first, then come back here (and ask again).
      final routeName = ModalRoute.of(context)?.settings.name;
      Navigator.of(context).pushNamedAndRemoveUntil('login', (_) => false, arguments: routeName);
    });
  }

  Widget _url() => Text(widget.url, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60));

  Widget _page(List<Widget> children) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) {
      return _page([
        Text('Open in wuxia?', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        _url(),
        const SizedBox(height: 24),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(onPressed: _cancel, child: const Text('Cancel')),
            const SizedBox(width: 12),
            ElevatedButton(onPressed: API.isLoggedIn ? _open : null, child: const Text('Open')),
          ],
        ),
      ]);
    }

    return FutureBuilder<MangaReply>(
      future: future,
      builder: (context, snapshot) {
        // A retry keeps the previous error in the snapshot while it runs.
        if (snapshot.connectionState != ConnectionState.done || !snapshot.hasError) {
          return _page([const CircularProgressIndicator(), const SizedBox(height: 16), _url()]);
        }
        final error = snapshot.error;
        if (isNetworkError(error)) return Scaffold(body: OfflineNotice(onRetry: _open));
        return _page([
          Text(error is GrpcError ? (error.message ?? error.codeName) : error.toString(), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          _url(),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _open, child: const Icon(Icons.refresh)),
        ]);
      },
    );
  }
}
