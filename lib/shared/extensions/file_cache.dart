import 'dart:io';

extension FileCache on File {
  bool isYoungerThan(Duration age) =>
      existsSync() && DateTime.now().isBefore(lastModifiedSync().add(age));

  /// Renamed once complete, so an interrupted write cannot corrupt the file.
  Future<void> replaceWith(List<int> bytes) async {
    final download = File('$path.download');
    await download.writeAsBytes(bytes, flush: true);
    await download.rename(path);
  }
}
