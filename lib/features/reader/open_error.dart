// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import '../../data/read_limits.dart';
import '../../l10n/l10n.dart';

String describeOpenError(Object error, AppLocalizations l10n) =>
    switch (error) {
      InputLimitException() => l10n.bookOverLimits,
      FileSystemException() => l10n.bookFileUnreadable,
      FormatException() => l10n.bookDamaged,
      _ => l10n.bookOpenError,
    };
