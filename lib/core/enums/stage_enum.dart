enum StageEnum {
  preSowing(1),
  sowing(2),
  initial(3),
  development(4),
  harvest(5),
  postHarvest(6);

  final int value;

  const StageEnum(this.value);
}
