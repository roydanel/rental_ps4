import 'user_model.dart';
import 'playstation_model.dart';
import 'game_model.dart';

class ChartDataPoint {
  final String date;
  final String label;
  final int rentalsCount;
  final double earnings;

  ChartDataPoint({
    required this.date,
    required this.label,
    required this.rentalsCount,
    required this.earnings,
  });

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    return ChartDataPoint(
      date: json['date'] as String,
      label: json['label'] as String,
      rentalsCount: json['rentals_count'] as int,
      earnings: (json['earnings'] as num).toDouble(),
    );
  }
}

class DashboardReportModel {
  final int totalPlaystations;
  final int totalRentals;
  final double earningsToday;
  final double earningsMonthly;
  final double earningsYearly;
  final List<PlaystationModel> topPlaystations;
  final List<GameModel> topGames;
  final List<UserModel> topCustomers;
  final List<ChartDataPoint> chartData;

  DashboardReportModel({
    required this.totalPlaystations,
    required this.totalRentals,
    required this.earningsToday,
    required this.earningsMonthly,
    required this.earningsYearly,
    required this.topPlaystations,
    required this.topGames,
    required this.topCustomers,
    required this.chartData,
  });

  factory DashboardReportModel.fromJson(Map<String, dynamic> json) {
    return DashboardReportModel(
      totalPlaystations: json['total_playstations'] as int,
      totalRentals: json['total_rentals'] as int,
      earningsToday: (json['earnings_today'] as num).toDouble(),
      earningsMonthly: (json['earnings_monthly'] as num).toDouble(),
      earningsYearly: (json['earnings_yearly'] as num).toDouble(),
      topPlaystations: json['top_playstations'] != null
          ? (json['top_playstations'] as List)
              .map((i) => PlaystationModel.fromJson(i))
              .toList()
          : [],
      topGames: json['top_games'] != null
          ? (json['top_games'] as List)
              .map((i) => GameModel.fromJson(i))
              .toList()
          : [],
      topCustomers: json['top_customers'] != null
          ? (json['top_customers'] as List)
              .map((i) => UserModel.fromJson(i))
              .toList()
          : [],
      chartData: json['chart_data'] != null
          ? (json['chart_data'] as List)
              .map((i) => ChartDataPoint.fromJson(i))
              .toList()
          : [],
    );
  }
}
