import 'dart:convert';
import 'dart:html' as html;

void downloadCsv(String filename, String csvContent) {
  final bytes = utf8.encode('﻿$csvContent'); // BOM for Excel UTF-8
  final blob = html.Blob([bytes], 'text/csv;charset=utf-8;');
  final url = html.Url.createObjectUrlFromBlob(blob);
  html.AnchorElement(href: url)
    ..setAttribute('download', filename)
    ..click();
  html.Url.revokeObjectUrl(url);
}
