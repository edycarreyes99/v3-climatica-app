enum SoilDescriptorTabEnum {
  locations,
  plots;

  static SoilDescriptorTabEnum fromValue(int value) {
    return SoilDescriptorTabEnum.values[value];
  }
}
