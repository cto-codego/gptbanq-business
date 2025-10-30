class FaceBioModel {
  int? status;
  String? message;
  String? page = '';

  FaceBioModel({this.status, this.message, this.page});

  factory FaceBioModel.fromJson(Map<String, dynamic> json) {
    return FaceBioModel(
      status: json['status'] ?? 222,
      message: json['message'] ?? '',
      page: json['page'] ?? '',
    );
  }
}
