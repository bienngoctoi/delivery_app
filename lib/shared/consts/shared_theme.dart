part of 'consts.dart';

class SharedTextTheme {
  SharedTextTheme._();

  static const utmBryant = TextStyle(fontFamily: 'inter');

  //regular fonts
  static final regular8 =
      utmBryant.copyWith(fontSize: 8.sp, fontWeight: FontWeight.w400);
  static final regular10 =
      utmBryant.copyWith(fontSize: 10.sp, fontWeight: FontWeight.w400);
  static final regular11 =
      utmBryant.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w400);
  static final regular12 = utmBryant.copyWith(
      fontSize: 12.sp,
      color: SharedColors.neutral2,
      fontWeight: FontWeight.w400);
  static final regular14 = utmBryant.copyWith(
      fontSize: 14.sp,
      color: SharedColors.neutral3,
      fontWeight: FontWeight.w400);
  static final regular16 = utmBryant.copyWith(
      fontSize: 16.sp,
      color: SharedColors.neutral2,
      fontWeight: FontWeight.w400);

  static final regular20 =
      utmBryant.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w400);

  static final regular22 =
      utmBryant.copyWith(fontSize: 22.sp, fontWeight: FontWeight.w400);

  //medium fonts
  static final medium16 = utmBryant.copyWith(
    fontSize: 16.0.sp,
    fontWeight: FontWeight.w500,
  );

  static final medium12 = utmBryant.copyWith(
    fontSize: 12.0.sp,
    fontWeight: FontWeight.w500,
  );

  static final medium14 = utmBryant.copyWith(
    fontSize: 14.0.sp,
    fontWeight: FontWeight.w500,
  );

  //semi bold fonts
  static final semibold10 = utmBryant.copyWith(
    fontSize: 10.sp,
    fontWeight: FontWeight.w600,
  );

  static final semibold11 = utmBryant.copyWith(
    fontSize: 11.sp,
    fontWeight: FontWeight.w600,
  );

  static final semibold12 = utmBryant.copyWith(
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
  );

  static final semibold14 = utmBryant.copyWith(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
  );
  static final semibold16 = utmBryant.copyWith(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
  );
  static final semibold18 = utmBryant.copyWith(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
  );

  static final semibold22 = utmBryant.copyWith(
    fontSize: 22.sp,
    fontWeight: FontWeight.w600,
  );

  static final semibold34 = utmBryant.copyWith(
    fontSize: 34.sp,
    fontWeight: FontWeight.w600,
  );
  static final semibold40 = utmBryant.copyWith(
    fontSize: 40.sp,
    fontWeight: FontWeight.w600,
  );

  // super bolds
  static final superBold16 = utmBryant.copyWith(
    fontSize: 16.0.sp,
    fontWeight: FontWeight.w800,
  );
  static final superBold18 = utmBryant.copyWith(
    fontSize: 18.0.sp,
    fontWeight: FontWeight.w800,
  );
  static final superBold20 = utmBryant.copyWith(
    fontSize: 20.0.sp,
    fontWeight: FontWeight.w800,
  );
  static final superBold22 = utmBryant.copyWith(
    fontSize: 222.0.sp,
    fontWeight: FontWeight.w800,
  );
  static final superBold24 = utmBryant.copyWith(
    fontSize: 24.0.sp,
    fontWeight: FontWeight.w800,
  );

  static final superBold32 = utmBryant.copyWith(
    fontSize: 32.0.sp,
    fontWeight: FontWeight.w800,
  );

  //bold fonts
  static final bold10 = utmBryant.copyWith(
      fontSize: 10.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold11 = utmBryant.copyWith(
      fontSize: 11.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold12 = utmBryant.copyWith(
      fontSize: 12.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold14 = utmBryant.copyWith(
      fontSize: 14.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold16 = utmBryant.copyWith(
      fontSize: 16.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold17 = utmBryant.copyWith(
      fontSize: 17.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold18 = utmBryant.copyWith(
      fontSize: 18.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold20 = utmBryant.copyWith(
      fontSize: 20.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold22 = utmBryant.copyWith(
      fontSize: 22.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
  static final bold24 = utmBryant.copyWith(
      fontSize: 24.sp,
      fontWeight: FontWeight.w700,
      color: SharedColors.neutral2);
}

extension TextStyleExt on TextStyle {
  TextStyle get white => copyWith(color: Colors.white);
  TextStyle get blue => copyWith(color: SharedColors.blue600);
  TextStyle get yellow => copyWith(color: SharedColors.darkYellow);
  TextStyle get black => copyWith(color: Colors.black);
  TextStyle get alertSuccess => copyWith(color: SharedColors.alertSuccess);
  TextStyle get silver => copyWith(color: SharedColors.silver);
  TextStyle get gold => copyWith(color: SharedColors.gold);
  TextStyle get platinum => copyWith(color: SharedColors.platinum);

  TextStyle get primaryRed => copyWith(color: SharedColors.primaryRed);
  TextStyle get neutralPure => copyWith(color: SharedColors.neuturalPure);
  TextStyle get neutral1 => copyWith(color: SharedColors.neutral1);
  TextStyle get neutral2 => copyWith(color: SharedColors.neutral2);
  TextStyle get neutral3 => copyWith(color: SharedColors.neutral3);
  TextStyle get neutral4 => copyWith(color: SharedColors.neutral4);
  TextStyle get neutral5 => copyWith(color: SharedColors.neutral5);
  TextStyle get neutral6 => copyWith(color: SharedColors.neutral6);
  TextStyle get neutral7 => copyWith(color: SharedColors.neutral7);

  TextStyle get warning600 => copyWith(color: SharedColors.warning600);
  TextStyle get warning500 => copyWith(color: SharedColors.warning500);

  TextStyle get grey => copyWith(color: SharedColors.grey);
  TextStyle get grey2 => copyWith(color: SharedColors.grey2);
  TextStyle get grey4 => copyWith(color: SharedColors.grey4);
  TextStyle get grey5 => copyWith(color: SharedColors.grey5);
  TextStyle get grey8 => copyWith(color: SharedColors.grey8);
  TextStyle get darkGrey => copyWith(color: SharedColors.darkGrey);
}
