import 'package:flutter/material.dart';

class DashboardMetric {
  const DashboardMetric(
    this.title,
    this.value,
    this.change,
    this.icon,
    this.color,
  );
  final String title;
  final String value;
  final String change;
  final IconData icon;
  final Color color;
}

class DashboardOrder {
  const DashboardOrder(
    this.id,
    this.customer,
    this.date,
    this.amount,
    this.status,
  );
  final String id;
  final String customer;
  final String date;
  final String amount;
  final String status;
}
