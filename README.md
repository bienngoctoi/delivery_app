## Getting Started

flutter clean && flutter pub get

flutter run 

## code generate retrofit
flutter pub run build_runner build --delete-conflicting-outputs

## build apk dev
flutter build apk --flavor development -t lib/main_development.dart

 ## build apk qc
flutter build apk --flavor qc -t lib/main_qc.dart

 ## build apk staging
flutter build apk --flavor staging -t lib/main_staging.dart

 ## build apk Production
flutter build apk --flavor production -t lib/main_production.dart

 ## build appbundle Production
flutter build appbundle --flavor production -t lib/main_production.dart