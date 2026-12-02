/// One role target in multi-role mode (plain data; the text fields that
/// edit it own their controllers).
class TargetRow {
  final String id;
  final String url;
  final String role;

  const TargetRow({required this.id, this.url = '', this.role = ''});

  TargetRow copyWith({String? url, String? role}) =>
      TargetRow(id: id, url: url ?? this.url, role: role ?? this.role);
}
