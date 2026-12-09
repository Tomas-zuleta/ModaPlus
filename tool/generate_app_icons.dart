// Preparación determinista de tamaños nativos a partir del isotipo original.
// Ejecutar: flutter test tool/generate_app_icons.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

// iOS exige PNG RGB sin canal alfa. Los foregrounds de Android conservan alfa.
Uint8List rgbPng(ByteData rgba, int width, int height) {
  final pixels = Uint8List(height * (width * 3 + 1));
  var destination = 0;
  for (var y = 0; y < height; y++) {
    pixels[destination++] = 0;
    for (var x = 0; x < width; x++) {
      final offset = (y * width + x) * 4;
      for (var channel = 0; channel < 3; channel++) {
        pixels[destination++] = rgba.getUint8(offset + channel);
      }
    }
  }
  Uint8List chunk(String type, List<int> data) {
    final body = Uint8List.fromList([...ascii.encode(type), ...data]);
    var crc = 0xFFFFFFFF;
    for (final value in body) {
      crc ^= value;
      for (var bit = 0; bit < 8; bit++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
      }
    }
    final length = ByteData(4)..setUint32(0, data.length);
    final checksum = ByteData(4)..setUint32(0, (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF);
    return Uint8List.fromList([
      ...length.buffer.asUint8List(),
      ...body,
      ...checksum.buffer.asUint8List(),
    ]);
  }

  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 2);
  return Uint8List.fromList([
    137,
    80,
    78,
    71,
    13,
    10,
    26,
    10,
    ...chunk('IHDR', header.buffer.asUint8List()),
    ...chunk('IDAT', ZLibEncoder().convert(pixels)),
    ...chunk('IEND', []),
  ]);
}

void main() {
  test(
    'Genera iconos nativos de ModaPlus sin cambiar el logo original',
    () async {
      final bytes = File('assets/brand/isotipo.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final source = (await codec.getNextFrame()).image;
      Future<void> writeIcon(
        String path,
        int size, {
        bool foreground = false,
      }) async {
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        if (!foreground)
          canvas.drawColor(const ui.Color(0xFFF8FAFC), ui.BlendMode.src);
        final extent = size * (foreground ? .78 : .94);
        final offset = (size - extent) / 2;
        canvas.drawImageRect(
          source,
          ui.Rect.fromLTWH(
            0,
            0,
            source.width.toDouble(),
            source.height.toDouble(),
          ),
          ui.Rect.fromLTWH(offset, offset, extent, extent),
          ui.Paint()..filterQuality = ui.FilterQuality.high,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(size, size);
        final data = await image.toByteData(
          format: foreground
              ? ui.ImageByteFormat.png
              : ui.ImageByteFormat.rawRgba,
        );
        final file = File(path)..parent.createSync(recursive: true);
        file.writeAsBytesSync(
          foreground ? data!.buffer.asUint8List() : rgbPng(data!, size, size),
        );
        image.dispose();
        picture.dispose();
      }

      for (final density in {
        'mdpi': 1.0,
        'hdpi': 1.5,
        'xhdpi': 2.0,
        'xxhdpi': 3.0,
        'xxxhdpi': 4.0,
      }.entries) {
        final base = 'android/app/src/main/res/mipmap-${density.key}';
        await writeIcon('$base/ic_launcher.png', (48 * density.value).round());
        await writeIcon(
          '$base/ic_launcher_foreground.png',
          (108 * density.value).round(),
          foreground: true,
        );
      }
      final ios = jsonDecode(
        File('ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json')
            .readAsStringSync(),
      ) as Map;
      for (final entry in ios['images'] as List) {
        final size = double.parse((entry['size'] as String).split('x').first);
        final scale = double.parse(
          (entry['scale'] as String).replaceAll('x', ''),
        );
        await writeIcon(
          'ios/Runner/Assets.xcassets/AppIcon.appiconset/${entry['filename']}',
          (size * scale).round(),
        );
      }
      await writeIcon('output/ui/icono-app.png', 1024);
      source.dispose();
      codec.dispose();
    },
  );
}
