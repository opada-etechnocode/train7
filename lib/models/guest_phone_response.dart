class GuestPhoneResponse {
  bool? status;
  String? message;
  GuestPhoneData? data;

  GuestPhoneResponse({this.status, this.message, this.data});

  GuestPhoneResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'] == true || json['status'] == 1;
    message = json['message']?.toString();
    if (json['data'] is Map) {
      data = GuestPhoneData.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      );
    }
  }
}

class GuestPhoneData {
  int? id;
  String? userType; // guest | user
  bool? isGuest;
  bool? isRegisteredUser;
  String? phoneNumber;
  String? playerId;
  String? deviceId;
  String? displayName;

  GuestPhoneData({
    this.id,
    this.userType,
    this.isGuest,
    this.isRegisteredUser,
    this.phoneNumber,
    this.playerId,
    this.deviceId,
    this.displayName,
  });

  GuestPhoneData.fromJson(Map<String, dynamic> json) {
    id = json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}');
    userType = json['user_type']?.toString();
    isGuest = json['is_guest'] == true || json['is_guest'] == 1;
    isRegisteredUser =
        json['is_registered_user'] == true || json['is_registered_user'] == 1;
    phoneNumber = json['phone_number']?.toString();
    playerId = json['player_id']?.toString();
    deviceId = json['device_id']?.toString();
    displayName = json['display_name']?.toString();
  }
}
