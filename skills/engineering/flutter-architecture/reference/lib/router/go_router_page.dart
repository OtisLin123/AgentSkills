enum GoRouterPage {
  splash(name: 'splash', path: '/splash'),
  sample(name: 'sample', path: '/sample'),
  sampleDetail(name: 'sampleDetail', path: '/sample/:id'),
  sampleEdit(name: 'sampleEdit', path: '/sample-edit/:sampleId'),
  sampleCounter(name: 'sampleCounter', path: '/sample-counter'),
  sampleInvite(name: 'sampleInvite', path: '/sample-invite'),
  sampleInviteCode(name: 'sampleInviteCode', path: '/sample-invite-code'),
  setting(name: 'setting', path: '/setting');

  final String name;
  final String path;

  const GoRouterPage({required this.name, required this.path});
}
