// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailySales _$DailySalesFromJson(Map<String, dynamic> json) => _DailySales(
  day: DateTime.parse(json['day'] as String),
  total: const MoneyConverter().fromJson(json['total']),
);

Map<String, dynamic> _$DailySalesToJson(_DailySales instance) =>
    <String, dynamic>{
      'day': instance.day.toIso8601String(),
      'total': const MoneyConverter().toJson(instance.total),
    };

_DashboardSummary _$DashboardSummaryFromJson(Map<String, dynamic> json) =>
    _DashboardSummary(
      todaySalesTotal: const MoneyConverter().fromJson(
        json['today_sales_total'],
      ),
      todaySalesCount: (json['today_sales_count'] as num).toInt(),
      totalRevenue: const MoneyConverter().fromJson(json['total_revenue']),
      totalSalesCount: (json['total_sales_count'] as num).toInt(),
      totalProducts: (json['total_products'] as num).toInt(),
      inventoryValue: const MoneyConverter().fromJson(json['inventory_value']),
      lowStockCount: (json['low_stock_count'] as num).toInt(),
      outOfStockCount: (json['out_of_stock_count'] as num).toInt(),
      dailySales:
          (json['daily_sales'] as List<dynamic>?)
              ?.map((e) => DailySales.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DailySales>[],
    );

Map<String, dynamic> _$DashboardSummaryToJson(
  _DashboardSummary instance,
) => <String, dynamic>{
  'today_sales_total': const MoneyConverter().toJson(instance.todaySalesTotal),
  'today_sales_count': instance.todaySalesCount,
  'total_revenue': const MoneyConverter().toJson(instance.totalRevenue),
  'total_sales_count': instance.totalSalesCount,
  'total_products': instance.totalProducts,
  'inventory_value': const MoneyConverter().toJson(instance.inventoryValue),
  'low_stock_count': instance.lowStockCount,
  'out_of_stock_count': instance.outOfStockCount,
  'daily_sales': instance.dailySales.map((e) => e.toJson()).toList(),
};
