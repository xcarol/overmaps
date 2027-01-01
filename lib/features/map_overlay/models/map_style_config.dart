enum MapStyleOption {
  dark('dark', 'https://tiles.openfreemap.org/styles/dark', isDark: true),
  fiord('fiord', 'https://tiles.openfreemap.org/styles/fiord', isDark: true),
  positron(
    'positron',
    'https://tiles.openfreemap.org/styles/positron',
    isDark: false,
  ),
  bright('bright', 'https://tiles.openfreemap.org/styles/bright',
      isDark: false),
  liberty(
    'liberty',
    'https://tiles.openfreemap.org/styles/liberty',
    isDark: false,
  );

  final String id;
  final String styleUrl;
  final bool isDark;

  const MapStyleOption(this.id, this.styleUrl, {required this.isDark});

  static MapStyleOption fromId(String? id) {
    if (id == null) return MapStyleOption.dark;
    for (final option in MapStyleOption.values) {
      if (option.id == id) return option;
    }
    return MapStyleOption.dark;
  }
}

enum MapLayerOption {
  streetNames('transportation_name', {'transportation_name'}),
  placeNames('place', {'place'}),
  waterNames('water_name', {'water_name'}),
  pois('poi', {'poi'}),
  buildings('building', {'building'}),
  boundaries('boundary', {'boundary'}),
  landcover('landcover', {'landcover'}),
  landuse('landuse', {'landuse'}),
  parks('park', {'park'}),
  water('water', {'water'});

  final String id;
  final Set<String> sourceLayers;

  const MapLayerOption(this.id, this.sourceLayers);

  static const Set<MapLayerOption> defaultHiddenLayers = {
    MapLayerOption.streetNames,
    MapLayerOption.pois,
    MapLayerOption.landuse,
  };

  static Set<MapLayerOption> fromHiddenIds(Iterable<String>? hiddenIds) {
    if (hiddenIds == null) return Set.of(defaultHiddenLayers);
    final lookup = {for (final layer in MapLayerOption.values) layer.id: layer};
    return {
      for (final id in hiddenIds)
        if (lookup[id] != null) lookup[id]!,
    };
  }
}
