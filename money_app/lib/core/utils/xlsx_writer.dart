import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Ghi một bảng thành file .xlsx một trang tính, dòng đầu là tiêu đề. Ô là `String`, `num`,
/// `DateTime` (chỉ lấy ngày) hoặc null.
class XlsxWriter {
  const XlsxWriter._();

  static const _header = 1;
  static const _date = 2;
  static const _whole = 3;
  static const _fraction = 4;

  static Uint8List write(List<List<Object?>> rows, {required String sheetName}) {
    final archive = Archive();
    void add(String path, String xml) => archive.addFile(ArchiveFile.bytes(
        path, utf8.encode('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>$xml')));

    const types = 'http://schemas.openxmlformats.org/package/2006/content-types';
    const relations = 'http://schemas.openxmlformats.org/package/2006/relationships';
    const office = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
    const main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
    const app = 'application/vnd.openxmlformats-officedocument.spreadsheetml';

    add('[Content_Types].xml',
        '<Types xmlns="$types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$app.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="$app.worksheet+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$app.styles+xml"/>'
        '</Types>');
    add('_rels/.rels',
        '<Relationships xmlns="$relations">'
        '<Relationship Id="rId1" Type="$office/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>');
    add('xl/workbook.xml',
        '<workbook xmlns="$main" xmlns:r="$office"><sheets>'
        '<sheet name="${_escape(sheetName)}" sheetId="1" r:id="rId1"/></sheets></workbook>');
    add('xl/_rels/workbook.xml.rels',
        '<Relationships xmlns="$relations">'
        '<Relationship Id="rId1" Type="$office/worksheet" Target="worksheets/sheet1.xml"/>'
        '<Relationship Id="rId2" Type="$office/styles" Target="styles.xml"/>'
        '</Relationships>');
    add('xl/styles.xml',
        '<styleSheet xmlns="$main">'
        '<numFmts count="1"><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/></numFmts>'
        '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
        '<fills count="2"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill></fills>'
        '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="5">'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        // 3 và 4 là "#,##0" và "#,##0.00" có sẵn của Excel.
        '<xf numFmtId="3" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '</cellXfs></styleSheet>');
    add('xl/worksheets/sheet1.xml', '<worksheet xmlns="$main">${_sheet(rows)}</worksheet>');

    return ZipEncoder().encodeBytes(archive);
  }

  static String _sheet(List<List<Object?>> rows) {
    final buffer = StringBuffer(
        '<sheetViews><sheetView workbookViewId="0">'
        '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
        '</sheetView></sheetViews><cols>');
    for (var c = 0; c < rows.first.length; c++) {
      final longest = rows
          .take(200)
          .map((r) => c < r.length && r[c] != null ? (r[c] is DateTime ? 10 : '${r[c]}'.length) : 0)
          .reduce((a, b) => a > b ? a : b);
      buffer.write('<col min="${c + 1}" max="${c + 1}" width="${longest.clamp(8, 48) + 2}" '
          'customWidth="1"/>');
    }
    buffer.write('</cols><sheetData>');
    for (final (r, row) in rows.indexed) {
      buffer.write('<row r="${r + 1}">');
      for (final (c, value) in row.indexed) {
        buffer.write(_cell('${String.fromCharCode(65 + c)}${r + 1}', value, isHeader: r == 0));
      }
      buffer.write('</row>');
    }
    buffer.write('</sheetData>');
    return buffer.toString();
  }

  static String _cell(String reference, Object? value, {required bool isHeader}) => switch (value) {
        null || '' => '',
        final num n =>
          '<c r="$reference" s="${n == n.roundToDouble() ? _whole : _fraction}"><v>$n</v></c>',
        final DateTime d => '<c r="$reference" s="$_date"><v>${_serial(d)}</v></c>',
        _ => '<c r="$reference" t="inlineStr"${isHeader ? ' s="$_header"' : ''}>'
            '<is><t xml:space="preserve">${_escape('$value')}</t></is></c>',
      };

  static int _serial(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(1899, 12, 30)).inDays;

  static String _escape(String text) => text
      // Ký tự điều khiển lọt vào từ chỗ dán chữ làm Excel báo file hỏng.
      .replaceAll(RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
