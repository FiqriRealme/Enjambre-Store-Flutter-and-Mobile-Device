import 'dart:html' as html;

void redirectTo(String url) {
  html.window.location.assign(url);
}

void clearAuthParamsFromUrl() {
  final current = Uri.base;
  final cleaned = Uri(
    scheme: current.scheme,
    host: current.host,
    port: current.hasPort ? current.port : null,
    path: current.path,
  ).toString();

  html.window.history.replaceState(null, html.document.title, cleaned);
}
