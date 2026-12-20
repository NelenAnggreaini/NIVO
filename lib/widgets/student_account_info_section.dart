import 'package:flutter/material.dart';

const _monthsInIndonesian = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

class StudentAccountInfoSection extends StatelessWidget {
  const StudentAccountInfoSection({
    super.key,
    required this.email,
    required this.creationTime,
  });

  final String email;
  final DateTime? creationTime;

  String _formattedCreationDate() {
    final date = creationTime?.toLocal();
    if (date == null) return 'Tidak diketahui';
    return '${date.day} ${_monthsInIndonesian[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFE5ECFF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            'Informasi Akun',
            style: TextStyle(
              color: Color(0xFF182B49),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8E9FA)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7774B5).withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _AccountInfoRow(
                icon: Icons.email_outlined,
                label: 'Email',
                value: email,
                iconBackgroundColor: const Color(0xFFE8EEFF),
              ),
              const Divider(height: 25, indent: 60, color: Color(0xFFE6E8F5)),
              _AccountInfoRow(
                icon: Icons.calendar_month_outlined,
                label: 'Tanggal Bergabung',
                value: _formattedCreationDate(),
                iconBackgroundColor: const Color(0xFFF0ECFF),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconBackgroundColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconBackgroundColor,
            borderRadius: BorderRadius.circular(15),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 23, color: const Color(0xFF6D82E7)),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF64738B),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                key: Key('account-info-$label'),
                style: const TextStyle(
                  color: Color(0xFF182B49),
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
