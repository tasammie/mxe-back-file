

class InflowAndOutflowModel {
  double? inflow;
  double? outtflow;

  InflowAndOutflowModel({this.inflow, this.outtflow});

  factory InflowAndOutflowModel.fromJson(Map<String, dynamic> json) {
    return InflowAndOutflowModel(
      inflow: (json['inflow'] as num?)?.toDouble(),
      outtflow: (json['outtflow'] as num?)?.toDouble(),
      // inflow: json['inflow'],
      // outtflow: (json['outtflow'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inflow': inflow,
      'outtflow': outtflow,
    };
  }
}
