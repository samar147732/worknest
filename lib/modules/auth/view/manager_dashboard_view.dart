import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'powerbi_webview_page.dart';

class ManagerDashboardView extends StatelessWidget {
  final String uid;
  const ManagerDashboardView({super.key, required this.uid});

  // URLs directes depuis Power BI Service — une URL par page
  static const Map<String, String> _pageUrls = {
    'kpi':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/f370de399503907b4aa0?experience=power-bi',
    'tasks':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/032a2b8502d90217295e?experience=power-bi',
    'rh':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/7724f50b690a4c0b56f6?experience=power-bi',
    'conges':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/995bee1887b93a99ab11?experience=power-bi',
    'ideas':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/16c82970e7e3c639353f?experience=power-bi',
    'workmode':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/4b4ebb81f3392daa3876?experience=power-bi',
    'rapport':
        'https://app.powerbi.com/groups/me/reports/e237f044-acf8-4620-af4a-b77d6ebd37a8/ba3afecff63b56f1501c?experience=power-bi',
  };

  static const Map<String, String> _pageTitles = {
    'kpi':      'Vue générale — KPIs',
    'tasks':    'Tâches & Productivité',
    'rh':       'RH & Effectifs',
    'conges':   'Congés',
    'ideas':    'Idées & Innovation',
    'workmode': 'Mode de travail',
    'rapport':  'Profil Employé',
  };

  void _openPage(BuildContext context, String pageKey) {
    final url = _pageUrls[pageKey]!;
    final title = _pageTitles[pageKey]!;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PowerBiWebViewPage(url: url, pageTitle: title),
      ),
    );
  }

  String _todayDate() =>
      DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .snapshots(),
            builder: (context, snap) {
              final name = (snap.hasData && snap.data!.exists)
                  ? (snap.data!.data() as Map)['name'] ?? 'Manager'
                  : 'Manager';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bonjour, $name',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0C447C),
                      )),
                  const SizedBox(height: 4),
                  Text(_todayDate(),
                      style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 24),

                  // ── BANNIÈRE ──────────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C447C),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF185FA5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.dashboard_rounded,
                              color: Color(0xFFB5D4F4), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dashboards Power BI',
                                style: TextStyle(
                                  color: Color(0xFFE6F1FB),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                )),
                            Text('WorkNest Analytics',
                                style: TextStyle(
                                    color: Color(0xFFB5D4F4), fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text('PAGES DISPONIBLES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                        letterSpacing: 0.8,
                      )),
                  const SizedBox(height: 10),

                  _DashboardCard(
                    title: 'Vue générale — KPIs',
                    subtitle: 'Headcount · Completion · Overdue · Ideas',
                    icon: Icons.grid_view_rounded,
                    iconBg: const Color(0xFFE6F1FB),
                    iconColor: const Color(0xFF185FA5),
                    badge: null,
                    onTap: () => _openPage(context, 'kpi'),
                  ),
                  const SizedBox(height: 8),
                  _DashboardCard(
                    title: 'Tâches & Productivité',
                    subtitle: 'Statuts · Priorités · Retards',
                    icon: Icons.assignment_rounded,
                    iconBg: const Color(0xFFFCEBEB),
                    iconColor: const Color(0xFFA32D2D),
                    badge: _DashboardBadge(
                      label: 'CRITIQUE',
                      bg: const Color(0xFFFCEBEB),
                      textColor: const Color(0xFFA32D2D),
                    ),
                    onTap: () => _openPage(context, 'tasks'),
                  ),
                  const SizedBox(height: 8),
                  _DashboardCard(
                    title: 'RH & Effectifs',
                    subtitle: 'Headcount · Points · Congés',
                    icon: Icons.people_rounded,
                    iconBg: const Color(0xFFEAF3DE),
                    iconColor: const Color(0xFF3B6D11),
                    badge: null,
                    onTap: () => _openPage(context, 'rh'),
                  ),
                  const SizedBox(height: 8),
                  _DashboardCard(
                    title: 'Congés',
                    subtitle: 'Approbation · Raisons · Tendance',
                    icon: Icons.calendar_month_rounded,
                    iconBg: const Color(0xFFFAEEDA),
                    iconColor: const Color(0xFF854F0B),
                    badge: _DashboardBadge(
                      label: '54%',
                      bg: const Color(0xFFFAEEDA),
                      textColor: const Color(0xFF854F0B),
                    ),
                    onTap: () => _openPage(context, 'conges'),
                  ),
                  const SizedBox(height: 8),
                  _DashboardCard(
                    title: 'Idées & Innovation',
                    subtitle: 'Catégories · Top idées · Tendance',
                    icon: Icons.lightbulb_rounded,
                    iconBg: const Color(0xFFEEEDFE),
                    iconColor: const Color(0xFF534AB7),
                    badge: null,
                    onTap: () => _openPage(context, 'ideas'),
                  ),
                  const SizedBox(height: 8),
                  _DashboardCard(
                    title: 'Mode de travail',
                    subtitle: 'WFO · WFH · Hybride',
                    icon: Icons.home_work_rounded,
                    iconBg: const Color(0xFFE1F5EE),
                    iconColor: const Color(0xFF0F6E56),
                    badge: null,
                    onTap: () => _openPage(context, 'workmode'),
                  ),
                  const SizedBox(height: 8),
                  _DashboardCard(
                    title: 'Profil Employé',
                    subtitle: 'Synthèse M vs M-1 · Tous les KPIs',
                    icon: Icons.bar_chart_rounded,
                    iconBg: const Color(0xFFF1EFE8),
                    iconColor: const Color(0xFF5F5E5A),
                    badge: null,
                    onTap: () => _openPage(context, 'rapport'),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Les dashboards s\'ouvrent dans l\'application. '
                            'Utilisez la flèche ← en haut pour revenir.',
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Widget? badge;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200, width: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                          color: Color(0xFF1A1A18),
                        )),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500)),
                  ],
                ),
              ),
              if (badge != null) ...[badge!, const SizedBox(width: 6)],
              Icon(Icons.chevron_right_rounded,
                  color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color textColor;

  const _DashboardBadge(
      {required this.label, required this.bg, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: textColor)),
    );
  }
}