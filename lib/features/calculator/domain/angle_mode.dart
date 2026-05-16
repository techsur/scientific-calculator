enum AngleMode {
  degrees,
  radians;

  AngleMode get toggled {
    return switch (this) {
      AngleMode.degrees => AngleMode.radians,
      AngleMode.radians => AngleMode.degrees,
    };
  }
}
