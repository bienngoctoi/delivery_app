import 'package:equatable/equatable.dart';

class VehicleModel extends Equatable {
  final int? id;
  final String? name;
  final String? code;
  final String? description;
  final int? status;
  final String? createdAt;
  final String? updatedAt;

  const VehicleModel(
      {this.id,
      this.name,
      this.code,
      this.description,
      this.status,
      this.createdAt,
      this.updatedAt});

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  @override
  List<Object?> get props =>
      [id, name, code, description, status, createdAt, updatedAt];
}
