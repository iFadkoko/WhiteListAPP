import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/event_model.dart';
import '../../providers/event_provider.dart';
import '../../providers/focus_provider.dart';
import '../../screens/calendar/event_detail_screen.dart';
import 'companion_manager.dart';
import 'companion_overlay.dart';

class ScheduleCompanionCard extends StatelessWidget {
  final CompanionWrap wrap;
  final void Function(int tab) onOpenTab;
  const ScheduleCompanionCard(
      {super.key, required this.wrap, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    final ep = context.watch<EventProvider>();
    final events = ep.eventsForDay(DateTime.now());
    final now = events.isNotEmpty ? events.first : null;
    final upNext = events.skip(1).toList();

    return wrap(
      title: "Today's Schedule",
      icon: Icons.calendar_today_outlined,
      badge: DateFormat('EEE, MMM d').format(DateTime.now()),
      onExpand: () => onOpenTab(0),
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 380),
        child: SingleChildScrollView(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (now == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                        child: Text('No events today. Enjoy the open time.',
                            textAlign: TextAlign.center,
                            style: compBody(12,
                                color: CompColors.onSurfaceVariant))),
                  )
                else
                  _nowCard(context, now),
                if (upNext.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('UP NEXT',
                      style: compBody(10,
                          color: CompColors.onSurfaceVariant,
                          weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final e in upNext) _row(context, e),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: CompButton(
                      label: 'Full Calendar',
                      icon: Icons.arrow_forward,
                      color: CompColors.surfaceHigh,
                      textColor: CompColors.onSurface,
                      onTap: () => onOpenTab(0)),
                ),
              ]),
        ),
      ),
    );
  }

  Widget _nowCard(BuildContext context, EventModel e) {
    final c = CompColors.fromHex(e.color);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
          BoxDecoration(color: c, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, color: CompColors.black),
          const SizedBox(width: 8),
          Text('NOW',
              style: compBody(10,
                  color: CompColors.black, weight: FontWeight.w800)),
        ]),
        const SizedBox(height: 8),
        Text(e.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: compHeadline(18, color: CompColors.black)),
        if (e.description != null && e.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(e.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: compBody(12, color: CompColors.black)),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: CompButton(
              label: 'Start Focus',
              icon: Icons.play_arrow,
              color: CompColors.black,
              textColor: CompColors.onSurface,
              onTap: () {
                final f = context.read<FocusProvider>();
                if (f.state == FocusState.idle ||
                    f.state == FocusState.completed) {
                  if (f.state == FocusState.completed) f.reset();
                  f.start();
                }
                onOpenTab(2);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CompButton(
              label: 'Event Detail',
              color: CompColors.surfaceHigh,
              textColor: CompColors.onSurface,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => EventDetailScreen(event: e))),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _row(BuildContext context, EventModel e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => EventDetailScreen(event: e))),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: CompColors.surface,
              borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    color: CompColors.fromHex(e.color),
                    shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(
                child: Text(e.title,
                    overflow: TextOverflow.ellipsis,
                    style: compBody(13, weight: FontWeight.w600))),
            const Icon(Icons.chevron_right,
                size: 16, color: CompColors.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}
