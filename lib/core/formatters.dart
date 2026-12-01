/// 把发布时间转成列表里好读的相对时间
String formatRelativeTime(DateTime time) {
  final now = DateTime.now();
  final diff = now.difference(time);

  if (diff.inMinutes < 1) {
    return '刚刚';
  }
  if (diff.inMinutes < 60) {
    return '${diff.inMinutes} 分钟前';
  }
  if (diff.inHours < 24) {
    return '${diff.inHours} 小时前';
  }
  if (diff.inDays == 1) {
    return '昨天';
  }
  if (diff.inDays < 7) {
    return '${diff.inDays} 天前';
  }
  return '${time.year}-${_pad(time.month)}-${_pad(time.day)}';
}

String _pad(int value) => value.toString().padLeft(2, '0');
