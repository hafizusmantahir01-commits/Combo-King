// Rewarded ads. The real AdMob code is only compiled for Android / iOS;
// on the web build every ad call simply reports "no ad".
export 'ads_stub.dart' if (dart.library.io) 'ads_mobile.dart';
