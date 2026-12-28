final: prev: {
  # Pre-override fcitx5-rime with rime-ice (雾凇拼音).
  fcitx5-rime-ice = prev.fcitx5-rime.override {
    rimeDataPkgs = [
      final.rime-data
      final.rime-ice
    ];
  };
}
