enum GoRouterPage {
  splash(name: 'splash', path: '/splash'),
  news(name: 'news', path: '/news'),
  setting(name: 'setting', path: '/setting');

  final String name;
  final String path;

  const GoRouterPage({required this.name, required this.path});
}
