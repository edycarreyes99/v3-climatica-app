enum LivestockSectionEnum {
  breed('breeds'),
  pastures('pastures'),
  parasites('parasites'),
  diseases('diseases');

  final String value;

  const LivestockSectionEnum(this.value);
}
