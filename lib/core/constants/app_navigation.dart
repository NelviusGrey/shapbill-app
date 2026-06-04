import 'package:flutter/material.dart';

import 'app_enums.dart';

class ShellNavigationItem {
  const ShellNavigationItem({
    required this.destination,
    required this.label,
    required this.icon,
  });

  final ShellDestination destination;
  final String label;
  final IconData icon;
}

const shellNavigationItems = <ShellNavigationItem>[
  ShellNavigationItem(
      destination: ShellDestination.home,
      label: 'Dashboard',
      icon: Icons.home_rounded),
  ShellNavigationItem(
      destination: ShellDestination.createInvoice,
      label: 'Create Invoice',
      icon: Icons.description_rounded),
  ShellNavigationItem(
      destination: ShellDestination.createReceipt,
      label: 'Create Receipt',
      icon: Icons.receipt_long_rounded),
  ShellNavigationItem(
      destination: ShellDestination.templates,
      label: 'Templates',
      icon: Icons.dashboard_customize_rounded),
  ShellNavigationItem(
      destination: ShellDestination.customization,
      label: 'Customization',
      icon: Icons.tune_rounded),
  ShellNavigationItem(
      destination: ShellDestination.elements,
      label: 'Elements',
      icon: Icons.auto_awesome_mosaic_rounded),
  ShellNavigationItem(
      destination: ShellDestination.aiAssistant,
      label: 'AI Assistant',
      icon: Icons.auto_awesome_rounded),
  ShellNavigationItem(
      destination: ShellDestination.analytics,
      label: 'Analytics',
      icon: Icons.query_stats_rounded),
  ShellNavigationItem(
      destination: ShellDestination.history,
      label: 'History',
      icon: Icons.history_rounded),
  ShellNavigationItem(
      destination: ShellDestination.profile,
      label: 'Profile',
      icon: Icons.person_rounded),
  ShellNavigationItem(
      destination: ShellDestination.settings,
      label: 'Settings',
      icon: Icons.settings_rounded),
  ShellNavigationItem(
      destination: ShellDestination.support,
      label: 'Support',
      icon: Icons.support_agent_rounded),
];
