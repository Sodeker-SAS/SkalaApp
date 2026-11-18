class OutgoingPush {
  const OutgoingPush({
    required this.title,
    required this.message,
    this.data = const {},
  });

  final String title;
  final String message;

  final Map<String, String> data;
}
