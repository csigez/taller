import 'package:flutter_bloc/flutter_bloc.dart';

/// Processes bloc events strictly one at a time, in arrival order.
///
/// The default `flutter_bloc` transformer runs concurrently, which races
/// whenever a handler reads mutable bloc state (e.g. the currently selected
/// month or filter), mutates it, and only then awaits a repository call —
/// two events in flight at once can interleave and clobber that state.
EventTransformer<Event> sequential<Event>() =>
    (events, mapper) => events.asyncExpand(mapper);
