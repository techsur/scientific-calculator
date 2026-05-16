enum UnitCategory {
  length('Length'),
  area('Area'),
  volume('Volume'),
  mass('Mass'),
  temperature('Temperature'),
  time('Time'),
  speed('Speed'),
  energy('Energy'),
  pressure('Pressure'),
  data('Data'),
  angle('Angle');

  const UnitCategory(this.label);

  final String label;
}
