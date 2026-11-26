class AnalysisRecord {
  const AnalysisRecord({
    required this.date,
    required this.finding,
    required this.confidence,
    required this.clarityDb,
    required this.detailPct,
    required this.asset,
    this.originalAsset,
    this.saved = true,
  });

  final DateTime date;
  final String finding;
  final int confidence;
  final double clarityDb;
  final int detailPct;
  final String asset;
  final String? originalAsset;
  final bool saved;
}

const _enMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _idMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String formatRecordDate(DateTime d, bool indonesian) {
  String two(int v) => v.toString().padLeft(2, '0');
  final m = (indonesian ? _idMonths : _enMonths)[d.month - 1];
  return '${two(d.day)} $m ${d.year} · ${two(d.hour)}:${two(d.minute)}';
}

/// Demo records shown in the design (replace with your SQLite data).
List<AnalysisRecord> demoRecords() => [
      AnalysisRecord(
        date: DateTime(2026, 10, 20, 9, 32),
        finding: 'Melanoma',
        confidence: 94,
        clarityDb: 32.8,
        detailPct: 94,
        asset: 'assets/images/lesion_a.png',
        originalAsset: 'assets/images/lesion_original.png',
      ),
      AnalysisRecord(
        date: DateTime(2026, 10, 19, 16, 45),
        finding: 'Nevus',
        confidence: 98,
        clarityDb: 34.2,
        detailPct: 96,
        asset: 'assets/images/lesion_b.png',
      ),
      AnalysisRecord(
        date: DateTime(2026, 10, 18, 11, 8),
        finding: 'Keratosis',
        confidence: 91,
        clarityDb: 31.6,
        detailPct: 92,
        asset: 'assets/images/lesion_c.png',
      ),
      AnalysisRecord(
        date: DateTime(2026, 10, 16, 14, 20),
        finding: 'Dermatofibroma',
        confidence: 89,
        clarityDb: 33.1,
        detailPct: 95,
        asset: 'assets/images/lesion_d.png',
      ),
    ];
