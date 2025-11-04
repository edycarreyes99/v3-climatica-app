class CountrySyncResponse {
  final bool success;
  final List<CountrySyncDataResponse> data;

  CountrySyncResponse({
    required this.success,
    required this.data,
  });

  factory CountrySyncResponse.fromJson(Map<String, dynamic> json) =>
      CountrySyncResponse(
        success: json['success'],
        data: (json['data'] as List)
            .map((e) => CountrySyncDataResponse.fromJson(e))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'success': success,
        'data': data.map((e) => e.toJson()).toList(),
      };
}

class CountrySyncDataResponse {
  final int countryId;
  final String name;
  final int entryNumber;
  final String isoAlpha2Code;
  final int phoneDigits;
  final bool status;

  CountrySyncDataResponse({
    required this.countryId,
    required this.name,
    required this.entryNumber,
    required this.isoAlpha2Code,
    required this.phoneDigits,
    required this.status,
  });

  factory CountrySyncDataResponse.fromJson(Map<String, dynamic> json) =>
      CountrySyncDataResponse(
        countryId: json['countryId'],
        name: json['name'],
        entryNumber: json['entryNumber'],
        isoAlpha2Code: json['isoAlpha2Code'],
        phoneDigits: json['phoneDigits'],
        status: json['status'],
      );

  Map<String, dynamic> toJson() => {
        'countryId': countryId,
        'name': name,
        'entryNumber': entryNumber,
        'isoAlpha2Code': isoAlpha2Code,
        'phoneDigits': phoneDigits,
        'status': status,
      };
}
