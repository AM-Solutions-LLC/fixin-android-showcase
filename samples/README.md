# Selected code

Short excerpts from fixin for Android's private source, chosen because they are self-contained and say something about how fixin is built. They are trimmed in places and won't build on their own. All rights reserved: see [LICENSE](../LICENSE).

| File | What it shows |
| --- | --- |
| [`fade_indexed_stack.dart`](fade_indexed_stack.dart) · [`fade_indexed_stack_test.dart`](fade_indexed_stack_test.dart) | Tabs that keep their state and cross-fade, with the widget test |
| [`emergency_number.dart`](emergency_number.dart) | The emergency number a safety warning gives, by the phone's region |
| [`measurement_units.dart`](measurement_units.dart) | Showing metric OBD-II readings in local units |
| [`obd_trouble_codes.dart`](obd_trouble_codes.dart) | Reading OBD-II trouble codes, letting the bus protocol decide the reply's layout |
