part of 'widgets.dart';

class TopLayout extends StatelessWidget {
  const TopLayout({super.key, required this.child, this.toplayout});

  final Widget? toplayout;
  final Widget child;

  factory TopLayout.loading({required Widget child, bool showLoading = false}) {
    return TopLayout(
      toplayout: showLoading ? const AppLoadingImage() : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: child),
        if (toplayout != null)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(color: Colors.black26),
              child: toplayout!,
            ),
          ),
      ],
    );
  }
}

class AppLoadingImage extends StatelessWidget {
  const AppLoadingImage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          margin: EdgeInsets.all(40.sp),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black87,
          ),
          alignment: Alignment.center,
          padding: EdgeInsets.all(10.sp),
          child: SpinKitFadingCircle(
            color: Colors.white,
            size: 30.sp,
          ),
        ),
      ],
    );
  }
}
