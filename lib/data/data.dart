library data;

export 'repositories/repositories.dart';

class Pagination {
  Pagination._();

  static const defaultPageStart = 1;

  static const defaultPageSize = 10;
}

enum KycImageType {
  frontIdCard,
  backIdCard,
  frontDriverLicense,
  backDriverLicense,
  portrait,
}
