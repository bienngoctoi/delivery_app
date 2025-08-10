class REGEX {
  static final RegExp phoneNumber = RegExp(r'^(84|0084|0)[1235789][0-9]{8,9}$');
  static final RegExp key = RegExp(r'^[a-z]*$');
  static final RegExp code = RegExp(r'^[a-zA-Z0-9_]*$');
  static final RegExp email =
      RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)*(\.[a-zA-Z]{2,})$');
  static final RegExp identifyNumber = RegExp(r'^(?:[0-9]{9,12})?$');
  static final RegExp website =
      RegExp(r'^(https?|ftp):\/\/([^\s\/]+)(\/[^\s]*)*$');
  static final RegExp password = RegExp(r'^[a-zA-Z0-9!@#$%^&*()_+=-]+$');
  static final RegExp username = RegExp(r'^[a-zA-Z0-9!@#$%^&*()_+=\-.]+$');
  static final RegExp abbreviation = RegExp(r'^([a-zA-ZÀ-ỹ0-9]+\s?){1,2}$');
  static final RegExp cardNumber = RegExp(r'^[a-z0-9]+$', unicode: true);
  static final RegExp sku = RegExp(r'^[a-zA-Z0-9]+$');
}
