class PlansModel {
  bool? success;
  String? message;
  PlansData? data;

  PlansModel({this.success, this.message, this.data});

  factory PlansModel.fromJson(Map<String, dynamic> json) {
    return PlansModel(
      success: json['success'],
      message: json['message']?.toString(),
      data: json['data'] != null ? PlansData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> res = {};
    res['success'] = success;
    res['message'] = message;
    if (data != null) {
      res['data'] = data!.toJson();
    }
    return res;
  }
}

class PlansData {
  List<PlanItem>? plans;
  PlansMeta? meta;

  PlansData({this.plans, this.meta});

  factory PlansData.fromJson(dynamic json) {
    if (json is List) {
      return PlansData(
        plans: json.map((x) => PlanItem.fromJson(x)).toList(),
        meta: null,
      );
    } else if (json is Map<String, dynamic>) {
      List<PlanItem> items = [];
      final rawList = json['plans'] ?? json['data'] ?? json['items'];
      if (rawList is List) {
        items = rawList.map((x) => PlanItem.fromJson(x)).toList();
      }
      return PlansData(
        plans: items,
        meta: json['meta'] != null ? PlansMeta.fromJson(json['meta']) : null,
      );
    }
    return PlansData(plans: [], meta: null);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> res = {};
    if (plans != null) {
      res['plans'] = plans!.map((x) => x.toJson()).toList();
    }
    if (meta != null) {
      res['meta'] = meta!.toJson();
    }
    return res;
  }
}

class PlanItem {
  String? uuid;
  String? title;
  PlanPathwayItem? pathway;
  int? durationMonths;
  String? planType;
  String? startDate;
  String? endDate;
  String? endDateLabel;
  int? daysLeft;
  int? totalDays;
  num? progressPercent;
  String? status;
  bool? showRenewalCta;
  String? currency;
  String? currencySymbol;
  num? totalAmount;
  num? amountPaid;
  num? balanceDue;
  String? totalAmountLabel;
  String? amountPaidLabel;
  String? balanceDueLabel;
  String? paymentStatus;

  PlanItem({
    this.uuid,
    this.title,
    this.pathway,
    this.durationMonths,
    this.planType,
    this.startDate,
    this.endDate,
    this.endDateLabel,
    this.daysLeft,
    this.totalDays,
    this.progressPercent,
    this.status,
    this.showRenewalCta,
    this.currency,
    this.currencySymbol,
    this.totalAmount,
    this.amountPaid,
    this.balanceDue,
    this.totalAmountLabel,
    this.amountPaidLabel,
    this.balanceDueLabel,
    this.paymentStatus,
  });

  factory PlanItem.fromJson(Map<String, dynamic> json) {
    return PlanItem(
      uuid: json['uuid']?.toString(),
      title: json['title']?.toString(),
      pathway: json['pathway'] != null && json['pathway'] is Map<String, dynamic>
          ? PlanPathwayItem.fromJson(json['pathway'])
          : null,
      durationMonths: json['duration_months'] is int
          ? json['duration_months']
          : int.tryParse(json['duration_months']?.toString() ?? ''),
      planType: json['plan_type']?.toString(),
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      endDateLabel: json['end_date_label']?.toString(),
      daysLeft: json['days_left'] is int
          ? json['days_left']
          : int.tryParse(json['days_left']?.toString() ?? ''),
      totalDays: json['total_days'] is int
          ? json['total_days']
          : int.tryParse(json['total_days']?.toString() ?? ''),
      progressPercent: json['progress_percent'] is num
          ? json['progress_percent']
          : num.tryParse(json['progress_percent']?.toString() ?? ''),
      status: json['status']?.toString(),
      showRenewalCta: json['show_renewal_cta'] == true,
      currency: json['currency']?.toString(),
      currencySymbol: json['currency_symbol']?.toString(),
      totalAmount: json['total_amount'] is num
          ? json['total_amount']
          : num.tryParse(json['total_amount']?.toString() ?? ''),
      amountPaid: json['amount_paid'] is num
          ? json['amount_paid']
          : num.tryParse(json['amount_paid']?.toString() ?? ''),
      balanceDue: json['balance_due'] is num
          ? json['balance_due']
          : num.tryParse(json['balance_due']?.toString() ?? ''),
      totalAmountLabel: json['total_amount_label']?.toString(),
      amountPaidLabel: json['amount_paid_label']?.toString(),
      balanceDueLabel: json['balance_due_label']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
      'pathway': pathway?.toJson(),
      'duration_months': durationMonths,
      'plan_type': planType,
      'start_date': startDate,
      'end_date': endDate,
      'end_date_label': endDateLabel,
      'days_left': daysLeft,
      'total_days': totalDays,
      'progress_percent': progressPercent,
      'status': status,
      'show_renewal_cta': showRenewalCta,
      'currency': currency,
      'currency_symbol': currencySymbol,
      'total_amount': totalAmount,
      'amount_paid': amountPaid,
      'balance_due': balanceDue,
      'total_amount_label': totalAmountLabel,
      'amount_paid_label': amountPaidLabel,
      'balance_due_label': balanceDueLabel,
      'payment_status': paymentStatus,
    };
  }
}

class PlanPathwayItem {
  String? uuid;
  String? title;

  PlanPathwayItem({this.uuid, this.title});

  factory PlanPathwayItem.fromJson(Map<String, dynamic> json) {
    return PlanPathwayItem(
      uuid: json['uuid']?.toString(),
      title: (json['title'] ?? json['value'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'title': title,
    };
  }
}

class PlansMeta {
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;
  int? from;
  int? to;

  PlansMeta({
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.from,
    this.to,
  });

  factory PlansMeta.fromJson(Map<String, dynamic> json) {
    return PlansMeta(
      currentPage: json['current_page'] is int
          ? json['current_page']
          : int.tryParse(json['current_page']?.toString() ?? ''),
      lastPage: json['last_page'] is int
          ? json['last_page']
          : int.tryParse(json['last_page']?.toString() ?? ''),
      perPage: json['per_page'] is int
          ? json['per_page']
          : int.tryParse(json['per_page']?.toString() ?? ''),
      total: json['total'] is int
          ? json['total']
          : int.tryParse(json['total']?.toString() ?? ''),
      from: json['from'] is int
          ? json['from']
          : int.tryParse(json['from']?.toString() ?? ''),
      to: json['to'] is int
          ? json['to']
          : int.tryParse(json['to']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'from': from,
      'to': to,
    };
  }
}
