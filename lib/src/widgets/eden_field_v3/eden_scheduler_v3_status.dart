import '../../theme/brand/eden_field_tokens.dart';

/// The v3 tone of a free-form status string, for the scheduler parts that
/// carry one (eden-ui-flutter#80).
///
/// `EdenSchedulerEvent.status` is each vertical's own taxonomy (trades
/// `in_progress`, `completed`, `pending_review`; salon `booked`), so this maps
/// the vocabulary `EdenStatusBadge` already knows, plus the field boards'
/// own, onto the five tones the v3 boards use. A word it does not know is
/// [EdenFieldStatus.waiting], the stone tone: it keeps its own words and asks
/// for no attention. Case-insensitive.
EdenFieldStatus edenSchedulerV3StatusTone(String status) {
  switch (status.toLowerCase()) {
    case 'scheduled':
    case 'booked':
    case 'confirmed':
    case 'assigned':
      return EdenFieldStatus.scheduled;
    case 'in_progress':
    case 'inprogress':
    case 'active':
    case 'processing':
    case 'started':
    case 'on_site':
      return EdenFieldStatus.inProgress;
    case 'completed':
    case 'complete':
    case 'done':
    case 'finished':
    case 'resolved':
    case 'delivered':
    case 'passed':
    case 'success':
      return EdenFieldStatus.done;
    case 'cancelled':
    case 'canceled':
    case 'blocked':
    case 'failed':
    case 'error':
    case 'rejected':
    case 'late':
    case 'overdue':
    case 'urgent':
      return EdenFieldStatus.urgent;
    default:
      return EdenFieldStatus.waiting;
  }
}

/// The words of a status string, as `EdenStatusBadge` renders them: lower
/// cased, `_` read as a space, each word capitalised (`in_progress` becomes
/// `In Progress`). No word is added: the status is the caller's, and so are
/// its words.
String edenSchedulerV3StatusWords(String status) {
  if (status.isEmpty) return status;
  return status
      .toLowerCase()
      .replaceAll('_', ' ')
      .split(' ')
      .map(
        (String w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}',
      )
      .join(' ');
}
