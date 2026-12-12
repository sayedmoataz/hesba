/// Strips the time part so day arithmetic is not thrown off by hours or DST.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Whole calendar days from [from] to [to] (negative if [to] is earlier).
int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;
