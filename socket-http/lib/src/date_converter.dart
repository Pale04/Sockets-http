String makeDateFormatForHttpMessage(DateTime date) {
    return '${_getDayAbreviation(date.weekday)}, ${date.day} ${_getMonthAbreviation(date.month)} ${date.year} ${date.hour}:${date.minute}:${date.second} GMT';
}

String _getDayAbreviation(int weekday) {
    return switch (weekday) {
        DateTime.monday => 'Mon',
        DateTime.tuesday => 'Tue',
        DateTime.thursday => 'Wed',
        DateTime.wednesday => 'Thu',
        DateTime.friday => 'Fri',
        DateTime.saturday => 'Sat',
        DateTime.sunday => 'Sun',
        _ => throw FormatException(),
    };
}

String _getMonthAbreviation(int month) {
    return switch (month) {
        DateTime.january => 'Jan',
        DateTime.february => 'Feb',
        DateTime.march => 'Mar',
        DateTime.april => 'Apr',
        DateTime.may => 'May',
        DateTime.june => 'Jun',
        DateTime.july => 'Jul',
        DateTime.august => 'Aug',
        DateTime.september => 'Sep',
        DateTime.october => 'Oct',
        DateTime.november => 'Nov',
        DateTime.december => 'Dec',
        _ => throw FormatException()
    };
}