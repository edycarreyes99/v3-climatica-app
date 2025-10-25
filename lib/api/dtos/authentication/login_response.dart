class LoginResponse {
  final bool success;
  final LoginDataResponse? data;
  final int? errorCode;

  LoginResponse({required this.success, this.errorCode, required this.data});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      errorCode: json['errorCode'],
      data: json['data'] != null
          ? LoginDataResponse.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'errorCode': errorCode,
      if (data != null) 'data': data!.toJson(),
    };
  }
}

class LoginDataResponse {
  final int userId;
  final int countryId;
  final int companyId;
  final int organizationId;
  final int currencyId;
  final String companyName;
  final String companyAddress;
  final String companyIdentification;
  final String companyPhoneNumber;
  final bool restaurant;
  final bool accounting;
  final int expireIn;
  final int roleId;
  final int status;
  final String photo;
  final String userName;
  final String personalName;
  final String email;
  final String phoneNumber;
  final String lang;
  final String currencySymbol;
  final String formatDate;
  final String formatDatetime;
  final String thousandCharacter;
  final String decimalCharacter;
  final int decimalPrecision;
  final List<String> permissions;
  final List<Dashboard> dashboards;
  final List<Company> companies;
  final String suscriptionExpire;
  final int suscriptionPlanId;
  final String? suscriptionCustomerId;
  final String token;

  LoginDataResponse({
    this.userId = 0,
    this.countryId = 0,
    this.companyId = 0,
    this.organizationId = 0,
    this.currencyId = 0,
    this.companyName = "",
    this.companyAddress = "",
    this.companyIdentification = "",
    this.companyPhoneNumber = "",
    this.restaurant = false,
    this.accounting = false,
    this.expireIn = 0,
    this.roleId = 0,
    this.status = 0,
    this.photo = "",
    this.userName = "",
    this.personalName = "",
    this.email = "",
    this.phoneNumber = "",
    this.lang = "",
    this.currencySymbol = "",
    this.formatDate = "",
    this.formatDatetime = "",
    this.thousandCharacter = "",
    this.decimalCharacter = "",
    this.decimalPrecision = 2,
    List<String>? permissions,
    List<Dashboard>? dashboards,
    List<Company>? companies,
    this.suscriptionExpire = "",
    this.suscriptionPlanId = 0,
    this.suscriptionCustomerId,
    this.token = "",
  }) : permissions = permissions ?? [],
       dashboards = dashboards ?? [],
       companies = companies ?? [];

  factory LoginDataResponse.fromJson(Map<String, dynamic> json) {
    return LoginDataResponse(
      userId: json['userId'] ?? 0,
      countryId: json['countryId'] ?? 0,
      companyId: json['companyId'] ?? 0,
      organizationId: json['organizationId'] ?? 0,
      currencyId: json['currencyId'] ?? 0,
      companyName: json['companyName'] ?? "",
      companyAddress: json['companyAddress'] ?? "",
      companyIdentification: json['companyIdentification'] ?? "",
      companyPhoneNumber: json['companyPhoneNumber'] ?? "",
      restaurant: json['restaurant'] ?? false,
      accounting: json['accounting'] ?? false,
      expireIn: json['expireIn'] ?? 0,
      roleId: json['roleId'] ?? 0,
      status: json['status'] ?? 0,
      photo: json['photo'] ?? "",
      userName: json['userName'] ?? "",
      personalName: json['personalName'] ?? "",
      email: json['email'] ?? "",
      phoneNumber: json['phoneNumber'] ?? "",
      lang: json['lang'] ?? "",
      currencySymbol: json['currencySymbol'] ?? "",
      formatDate: json['formatDate'] ?? "",
      formatDatetime: json['formatDatetime'] ?? "",
      thousandCharacter: json['thousandCharacter'] ?? "",
      decimalCharacter: json['decimalCharacter'] ?? "",
      decimalPrecision: json['decimalPrecision'] ?? 2,
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      dashboards:
          (json['dashboards'] as List<dynamic>?)
              ?.map((e) => Dashboard.fromJson(e))
              .toList() ??
          [],
      companies:
          (json['companies'] as List<dynamic>?)
              ?.map((e) => Company.fromJson(e))
              .toList() ??
          [],
      suscriptionExpire: json['suscriptionExpire'] ?? "",
      suscriptionPlanId: json['suscriptionPlanId'] ?? 0,
      suscriptionCustomerId: json['suscriptionCustomerId'],
      token: json['token'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'countryId': countryId,
      'companyId': companyId,
      'organizationId': organizationId,
      'currencyId': currencyId,
      'companyName': companyName,
      'companyAddress': companyAddress,
      'companyIdentification': companyIdentification,
      'companyPhoneNumber': companyPhoneNumber,
      'restaurant': restaurant,
      'accounting': accounting,
      'expireIn': expireIn,
      'roleId': roleId,
      'status': status,
      'photo': photo,
      'userName': userName,
      'personalName': personalName,
      'email': email,
      'phoneNumber': phoneNumber,
      'lang': lang,
      'currencySymbol': currencySymbol,
      'formatDate': formatDate,
      'formatDatetime': formatDatetime,
      'thousandCharacter': thousandCharacter,
      'decimalCharacter': decimalCharacter,
      'decimalPrecision': decimalPrecision,
      'permissions': permissions,
      'dashboards': dashboards.map((d) => d.toJson()).toList(),
      'companies': companies.map((c) => c.toJson()).toList(),
      'suscriptionExpire': suscriptionExpire,
      'suscriptionPlanId': suscriptionPlanId,
      'suscriptionCustomerId': suscriptionCustomerId,
      'token': token,
    };
  }
}

class Dashboard {
  final int dashboard;
  final int position;
  final int groupBy;

  Dashboard({this.dashboard = 0, this.position = 0, this.groupBy = 0});

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    return Dashboard(
      dashboard: json['dashboard'] ?? 0,
      position: json['position'] ?? 0,
      groupBy: json['groupBy'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'dashboard': dashboard, 'position': position, 'groupBy': groupBy};
  }
}

class Company {
  final int companyId;
  final int organizationId;
  final String companyName;
  final String organizationName;

  Company({
    this.companyId = 0,
    this.organizationId = 0,
    this.companyName = "",
    this.organizationName = "",
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      companyId: json['companyId'] ?? 0,
      organizationId: json['organizationId'] ?? 0,
      companyName: json['companyName'] ?? "",
      organizationName: json['organizationName'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyId': companyId,
      'organizationId': organizationId,
      'companyName': companyName,
      'organizationName': organizationName,
    };
  }
}
