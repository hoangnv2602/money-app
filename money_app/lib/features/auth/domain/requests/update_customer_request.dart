/// Trùng với `UpdateCustomerRequest` bên api/src/DDD.Application.Contracts/Customers/.
///
/// Trường nào null là "không đổi" — nên `toJson` bỏ hẳn khoá đó khỏi payload.
class UpdateCustomerRequest {
  final String? fullName;
  final String? phoneNumber;
  final String? avatarUrl;
  final String? address;
  final DateTime? dateOfBirth;

  const UpdateCustomerRequest({
    this.fullName,
    this.phoneNumber,
    this.avatarUrl,
    this.address,
    this.dateOfBirth,
  });

  Map<String, dynamic> toJson() => {
    if (fullName != null) 'fullName': fullName,
    if (phoneNumber != null) 'phoneNumber': phoneNumber,
    if (avatarUrl != null) 'avatarUrl': avatarUrl,
    if (address != null) 'address': address,
    if (dateOfBirth != null)
      'dateOfBirth': dateOfBirth!.toUtc().toIso8601String(),
  };
}
