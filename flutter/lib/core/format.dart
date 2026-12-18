String fmtBytes(num b) {
  const u = ['bytes', 'KB', 'MB', 'GB', 'TB'];
  var i = 0;
  var v = b.toDouble();
  while (v >= 1000 && i < u.length - 1) {
    v /= 1000;
    i++;
  }
  if (i == 0) return '${v.toInt()} ${u[0]}';
  return '${v.toStringAsFixed(v >= 100 ? 0 : 1)} ${u[i]}';
}

DateTime fromSecs(int s) => DateTime.fromMillisecondsSinceEpoch(s * 1000);

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

String fmtDateTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '${fmtDate(d)} at $h:$m ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String fmtAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} hr ago';
  return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
}

String fmtDuration(int secs) {
  final d = secs ~/ 86400, h = (secs % 86400) ~/ 3600, m = (secs % 3600) ~/ 60;
  return [if (d > 0) '${d}d', if (h > 0 || d > 0) '${h}h', '${m}m'].join(' ');
}

String parentPath(String p) {
  final i = p.lastIndexOf('/');
  return i <= 0 ? '/' : p.substring(0, i);
}

String baseName(String p) => p.substring(p.lastIndexOf('/') + 1);
