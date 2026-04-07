enum MapTypeEnum {
  livestockVocation(1),
  agriculturalVocation(2),
  soilTexture(3),
  drainage(4),
  erosion(5),
  fertility(6),
  depth(7),
  elevation(8),
  canicule(9),
  landslide(10),
  slope(11),
  volcanoes(12),
  floods(13),
  municipality(14),
  reserves(15),
  frost(16),
  community(17),
  waterBodies(18),
  islands(19),
  glaciers(20),
  desert(21),
  stoniness(22),
  hail(23),
  coldSnap(24),
  landslidesHuaicos(25),
  drought(26);

  final int value;
  const MapTypeEnum(this.value);

  static MapTypeEnum fromValue(int value) {
    return MapTypeEnum.values.firstWhere(
      (e) => e.value == value,
      orElse: () => MapTypeEnum.depth,
    );
  }
}
