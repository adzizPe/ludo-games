import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BreakPolicy {
  int actions = 0;
  Duration? last;
  bool eligible(Duration now) =>
      actions >= 2 &&
      (last == null || now - last! >= const Duration(seconds: 15));
  void dismissed(Duration now) {
    last = now;
    actions = 0;
  }
}

class MenuAds {
  static const bannerId = 'ca-app-pub-8957974802215246/4080509796';
  static const fullId = 'ca-app-pub-8957974802215246/7856103273';
  final bool Function() inMenu;
  final VoidCallback changed;
  MenuAds(this.inMenu, this.changed);
  final policy = BreakPolicy();
  final clock = Stopwatch()..start();
  bool disposed = false,
      ready = false,
      privacy = false,
      loading = false,
      showing = false;
  bool _requested = false, _formPending = false;
  InterstitialAd? _ad;
  Duration? _loaded;
  Timer? _retry;

  void menu() {
    if (disposed || !inMenu()) return;
    if (ready) {
      _load();
      return;
    }
    if (_formPending) {
      _formPending = false;
      ConsentForm.loadAndShowConsentFormIfRequired((_) => _authorize());
    } else if (!_requested) {
      _requested = true;
      ConsentInformation.instance
          .requestConsentInfoUpdate(ConsentRequestParameters(), () {
        _formPending = true;
        menu();
      }, (_) => _authorize());
    }
  }

  Future<void> _authorize() async {
    if (disposed) return;
    try {
      privacy = await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      final allowed = await ConsentInformation.instance.canRequestAds();
      if (allowed) await MobileAds.instance.initialize();
      if (disposed) return;
      ready = allowed;
      changed();
      if (ready) _load();
    } on Exception {
      if (!disposed) {
        ready = false;
        changed();
      }
    }
  }

  void options() {
    ready = false;
    _ad?.dispose();
    _ad = null;
    changed();
    ConsentForm.showPrivacyOptionsForm((_) => _authorize());
  }

  void _load() {
    if (!ready ||
        disposed ||
        loading ||
        _ad != null ||
        showing ||
        _retry != null) return;
    loading = true;
    InterstitialAd.load(
        adUnitId: fullId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: (ad) {
          loading = false;
          if (disposed || !ready) {
            ad.dispose();
            return;
          }
          _ad = ad;
          _loaded = clock.elapsed;
        }, onAdFailedToLoad: (_) {
          loading = false;
          if (!disposed)
            _retry = Timer(const Duration(minutes: 1), () {
              _retry = null;
              menu();
            });
        }));
  }

  Future<bool> reward(bool Function() allowed, VoidCallback grant) async {
    if (disposed || showing || !ready) return false;
    final result = Completer<bool>();
    bool earned = false;
    showing = true;
    Timer? timer;
    void finish(RewardedAd? ad) {
      if (result.isCompleted) return;
      timer?.cancel();
      ad?.dispose();
      showing = false;
      result.complete(earned);
    }

    timer = Timer(const Duration(seconds: 18), () => finish(null));
    try {
      await RewardedAd.load(
          adUnitId: 'ca-app-pub-8957974802215246/2867386504',
          request: const AdRequest(nonPersonalizedAds: true),
          rewardedAdLoadCallback: RewardedAdLoadCallback(
              onAdFailedToLoad: (_) => finish(null),
              onAdLoaded: (ad) {
                if (result.isCompleted) {
                  ad.dispose();
                  return;
                }
                timer?.cancel();
                if (disposed || !ready || !allowed()) {
                  finish(ad);
                  return;
                }
                ad.fullScreenContentCallback = FullScreenContentCallback(
                    onAdDismissedFullScreenContent: (_) => finish(ad),
                    onAdFailedToShowFullScreenContent: (_, __) => finish(ad));
                ad.show(onUserEarnedReward: (_, __) {
                  if (!earned) grant();
                  earned = true;
                }).catchError((Object _) => finish(ad));
              }));
    } on Exception {
      finish(null);
    }
    return result.future;
  }

  void transition(VoidCallback next) {
    if (showing || disposed) return;
    final ad = _ad;
    if (ad == null || !ready || !policy.eligible(clock.elapsed)) {
      next();
      return;
    }
    _ad = null;
    if (clock.elapsed - _loaded! >= const Duration(minutes: 55)) {
      ad.dispose();
      _load();
      next();
      return;
    }
    showing = true;
    void finish() {
      if (!showing) return;
      showing = false;
      ad.dispose();
      if (disposed) return;
      policy.dismissed(clock.elapsed);
      next();
      _load();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) => finish(),
        onAdFailedToShowFullScreenContent: (_, __) => finish());
    ad.show().catchError((Object _) => finish());
  }

  void dispose() {
    disposed = true;
    _retry?.cancel();
    _ad?.dispose();
  }
}

class MenuBanner extends StatefulWidget {
  const MenuBanner({super.key});
  @override
  State<MenuBanner> createState() => _MenuBannerState();
}

class _MenuBannerState extends State<MenuBanner> {
  BannerAd? _banner;
  bool _loaded = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final width = context.size!.width.floor();
      final size =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
      if (!mounted || size == null) return;
      final ad = BannerAd(
          size: size,
          adUnitId: MenuAds.bannerId,
          request: const AdRequest(),
          listener: BannerAdListener(onAdLoaded: (_) {
            if (mounted && _banner != null) setState(() => _loaded = true);
          }, onAdFailedToLoad: (ad, error) {
            if (!mounted) return;
            ad.dispose();
            setState(() {
              _banner = null;
              _loaded = false;
            });
          }));
      _banner = ad;
      try {
        await ad.load();
      } on Exception {
        if (mounted && _banner == ad) {
          _banner = null;
          ad.dispose();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      child: !_loaded
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                  child: SizedBox(
                      width: _banner!.size.width.toDouble(),
                      height: _banner!.size.height.toDouble(),
                      child: AdWidget(ad: _banner!)))));
  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }
}
