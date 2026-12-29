// test/widgets/eden_data_grid_resize_test.dart
//
// EdenDataGrid column drag-resize (eden-biz Subscriptions table, 2026-12-21).
//
// The fixture mirrors the Biz table that surfaced the bugs: two flex columns
// (Customer 2, Manage 3, each with its own minimum) around fixed-width
// columns, with the row's action buttons in the right-most flex column.
//
// Test list:
//   [x] dragging a flex column keeps its new width, across the grid's own
//       rebuild and a parent setState
//   [x] user widths survive a column being added (keyed by column id)
//   [x] widening a fixed column takes the room from the flex columns, so the
//       table still fits and the right-most buttons stay visible and hittable
//   [x] a flex column clamped to its minimum takes that room from the other
//       flex columns instead of overflowing
//   [x] a drag never shrinks a column below its minWidth
//   [x] when even the minimums cannot fit, the grid scrolls horizontally
//   [x] a viewport resize keeps user widths and re-shares the flex columns
//   [x] the resize cursor is on resizable header edges only
//   [x] a resize drag triggers neither a sort nor a row tap; a header tap
//       still sorts

import 'package:eden_ui_flutter/eden_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// One subscription row of the hand-built fixture.
class _Sub {
  const _Sub(this.customer, this.plan, this.started);
  final String customer;
  final String plan;
  final String started;
}

const List<_Sub> _kSubs = <_Sub>[
  _Sub('Acme Plumbing', 'Pro', '2026-11-02'),
  _Sub('Birch & Sons', 'Solo', '2026-10-14'),
  _Sub('Cobalt HVAC', 'Pro', '2026-09-30'),
];

const double _kPlanWidth = 120;
const double _kStartedWidth = 140;
const double _kCustomerMin = 150;
const double _kActionsMin = 196;

List<EdenGridColumn<_Sub>> _columns({
  required VoidCallback onCancel,
  bool actionsResizable = true,
  bool withNotes = false,
}) {
  return <EdenGridColumn<_Sub>>[
    EdenGridColumn<_Sub>(
      id: 'customer',
      label: 'Customer',
      flex: 2,
      minWidth: _kCustomerMin,
      cellBuilder: (_Sub row, int index) => Text(row.customer),
    ),
    EdenGridColumn<_Sub>(
      id: 'plan',
      label: 'Plan',
      width: _kPlanWidth,
      cellBuilder: (_Sub row, int index) => Text(row.plan),
    ),
    EdenGridColumn<_Sub>(
      id: 'started',
      label: 'Started',
      width: _kStartedWidth,
      cellBuilder: (_Sub row, int index) => Text(row.started),
    ),
    if (withNotes)
      EdenGridColumn<_Sub>(
        id: 'notes',
        label: 'Notes',
        width: 100,
        cellBuilder: (_Sub row, int index) => const Text('-'),
      ),
    EdenGridColumn<_Sub>(
      id: 'actions',
      label: 'Manage',
      flex: 3,
      minWidth: _kActionsMin,
      sortable: false,
      resizable: actionsResizable,
      cellBuilder: (_Sub row, int index) => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextButton(onPressed: onCancel, child: Text('Cancel ${index + 1}')),
        ],
      ),
    ),
  ];
}

/// Mutable knobs a test flips between pumps, standing in for a parent screen.
class _HostState {
  double width = 900;
  int rebuilds = 0;
  bool withNotes = false;
  int cancels = 0;
  int rowTaps = 0;
  final List<EdenGridSort> sorts = <EdenGridSort>[];
}

late _HostState _host;
late StateSetter _setHost;

Widget _app({bool actionsResizable = true}) {
  return MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            _setHost = setState;
            return SizedBox(
              key: const ValueKey<String>('host'),
              width: _host.width,
              height: 400,
              child: EdenDataGrid<_Sub>(
                // A fresh column list and a fresh rows list on every parent
                // build, exactly as a screen's build method produces them.
                columns: _columns(
                  onCancel: () => _host.cancels++,
                  actionsResizable: actionsResizable,
                  withNotes: _host.withNotes,
                ),
                rows: List<_Sub>.of(_kSubs),
                sort: _host.sorts.isEmpty ? null : _host.sorts.last,
                onSort: _host.sorts.add,
                onRowTap: (_) => _host.rowTaps++,
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// The header cell of the column labelled [label].
Finder _headerCell(String label) => find
    .ancestor(of: find.text(label), matching: find.byType(SizedBox))
    .first;

double _width(WidgetTester tester, String label) =>
    tester.getSize(_headerCell(label)).width;

/// Inner width of the grid: the host minus the grid's 1 px border each side.
double _inner() => _host.width - 2;

double _columnsTotal(WidgetTester tester, {bool withNotes = false}) =>
    _width(tester, 'Customer') +
    _width(tester, 'Plan') +
    _width(tester, 'Started') +
    (withNotes ? _width(tester, 'Notes') : 0) +
    _width(tester, 'Manage');

/// Drags the resize handle on the right edge of [label]'s header by [dx].
Future<void> _resize(WidgetTester tester, String label, double dx) async {
  final Rect cell = tester.getRect(_headerCell(label));
  await tester.dragFrom(cell.centerRight - const Offset(3, 0), Offset(dx, 0));
  await tester.pumpAndSettle();
}

Future<void> _pumpGrid(WidgetTester tester,
    {bool actionsResizable = true}) async {
  tester.view.physicalSize = const Size(1600, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(actionsResizable: actionsResizable));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _host = _HostState());

  testWidgets('a dragged flex column keeps its width across rebuilds',
      (WidgetTester tester) async {
    await _pumpGrid(tester);
    final double before = _width(tester, 'Customer');

    await _resize(tester, 'Customer', 80);
    expect(_width(tester, 'Customer'), closeTo(before + 80, 0.5));

    // The parent rebuilds with fresh column and row lists.
    _setHost(() => _host.rebuilds++);
    await tester.pumpAndSettle();
    expect(_width(tester, 'Customer'), closeTo(before + 80, 0.5));

    // The remaining flex column gives up the room, so the table still fits.
    expect(_columnsTotal(tester), closeTo(_inner(), 0.5));
  });

  testWidgets('user widths survive a column being added',
      (WidgetTester tester) async {
    await _pumpGrid(tester);
    await _resize(tester, 'Plan', 40);
    expect(_width(tester, 'Plan'), closeTo(_kPlanWidth + 40, 0.5));

    _setHost(() => _host.withNotes = true);
    await tester.pumpAndSettle();
    expect(_width(tester, 'Plan'), closeTo(_kPlanWidth + 40, 0.5));
    expect(_columnsTotal(tester, withNotes: true), closeTo(_inner(), 0.5));
  });

  testWidgets(
      'widening a fixed column shrinks the flex columns and keeps the '
      'right-most buttons on screen', (WidgetTester tester) async {
    await _pumpGrid(tester);
    await _resize(tester, 'Plan', 100);
    expect(_width(tester, 'Plan'), closeTo(_kPlanWidth + 100, 0.5));

    expect(_columnsTotal(tester), closeTo(_inner(), 0.5));
    final Rect grid =
        tester.getRect(find.byKey(const ValueKey<String>('host')));
    final Finder button = find.widgetWithText(TextButton, 'Cancel 1');
    expect(tester.getRect(button).right, lessThanOrEqualTo(grid.right));

    await tester.tap(button);
    expect(_host.cancels, 1);
  });

  testWidgets(
      'a flex column clamped to its minimum takes the room from the other '
      'flex column', (WidgetTester tester) async {
    // Leftover after the fixed columns is 360: a 2:3 share would give
    // Customer 144 (< 150), so Customer takes 150 and Manage the other 210.
    _host.width = _kPlanWidth + _kStartedWidth + 360 + 2;
    await _pumpGrid(tester);

    expect(_width(tester, 'Customer'), closeTo(_kCustomerMin, 0.5));
    expect(_width(tester, 'Manage'), closeTo(210, 0.5));
    expect(_columnsTotal(tester), closeTo(_inner(), 0.5));
  });

  testWidgets('a drag never shrinks a column below its minWidth',
      (WidgetTester tester) async {
    await _pumpGrid(tester);
    await _resize(tester, 'Plan', -500);
    expect(_width(tester, 'Plan'), closeTo(80, 0.5));

    await _resize(tester, 'Customer', -500);
    expect(_width(tester, 'Customer'), closeTo(_kCustomerMin, 0.5));
  });

  testWidgets('when the minimums cannot fit, the grid scrolls horizontally',
      (WidgetTester tester) async {
    _host.width = 500;
    await _pumpGrid(tester);

    expect(_width(tester, 'Customer'), closeTo(_kCustomerMin, 0.5));
    expect(_width(tester, 'Manage'), closeTo(_kActionsMin, 0.5));
    final ScrollableState scrollable = tester.state<ScrollableState>(
      find
          .byWidgetPredicate((Widget w) =>
              w is Scrollable && w.axisDirection == AxisDirection.right)
          .first,
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets(
      'a viewport resize keeps user widths and re-shares the flex columns',
      (WidgetTester tester) async {
    await _pumpGrid(tester);
    await _resize(tester, 'Plan', 40);

    _setHost(() => _host.width = 1100);
    await tester.pumpAndSettle();

    expect(_width(tester, 'Plan'), closeTo(_kPlanWidth + 40, 0.5));
    expect(_width(tester, 'Started'), closeTo(_kStartedWidth, 0.5));
    final double customer = _width(tester, 'Customer');
    final double manage = _width(tester, 'Manage');
    expect(customer / manage, closeTo(2 / 3, 0.01));
    expect(_columnsTotal(tester), closeTo(_inner(), 0.5));
  });

  testWidgets('the resize cursor is on resizable header edges only',
      (WidgetTester tester) async {
    await _pumpGrid(tester, actionsResizable: false);
    final Finder handles = find.byWidgetPredicate((Widget w) =>
        w is MouseRegion && w.cursor == SystemMouseCursors.resizeColumn);
    expect(handles, findsNWidgets(3));
    for (final String label in <String>['Customer', 'Plan', 'Started']) {
      expect(
        find.descendant(of: _headerCell(label), matching: handles),
        findsOneWidget,
        reason: '$label is resizable',
      );
    }
    expect(find.descendant(of: _headerCell('Manage'), matching: handles),
        findsNothing);
  });

  testWidgets('a resize drag triggers neither a sort nor a row tap',
      (WidgetTester tester) async {
    await _pumpGrid(tester);
    await _resize(tester, 'Customer', 60);
    await _resize(tester, 'Plan', -20);
    expect(_host.sorts, isEmpty);
    expect(_host.rowTaps, 0);

    // A tap on the header label itself still sorts.
    await tester.tap(find.text('Customer'));
    await tester.pumpAndSettle();
    expect(_host.sorts.single.columnId, 'customer');
    expect(_host.rowTaps, 0);
  });
}
