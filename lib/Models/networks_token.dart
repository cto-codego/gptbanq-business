class Tokennetworks {
  int? status;
  String? message;
  List<UserAddresses>? userAddresses;

  Tokennetworks({this.status, this.message, this.userAddresses});

  Tokennetworks.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['user_addresses'] != null) {
      userAddresses = <UserAddresses>[];
      json['user_addresses'].forEach((v) {
        userAddresses!.add(UserAddresses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (userAddresses != null) {
      data['user_addresses'] = userAddresses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserAddresses {
  String? address;
  String? currencyName;
  String? network;
  String? qrcode;

  UserAddresses({this.address, this.currencyName, this.network, this.qrcode});

  UserAddresses.fromJson(Map<String, dynamic> json) {
    address = json['address'];
    currencyName = json['currency_name'];
    network = json['network'];
    qrcode = json['qrcode'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['address'] = address;
    data['currency_name'] = currencyName;
    data['network'] = network;
    data['qrcode'] = qrcode;
    return data;
  }
}
