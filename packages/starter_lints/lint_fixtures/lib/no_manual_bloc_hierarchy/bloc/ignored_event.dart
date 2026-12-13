// ignore_for_file: no_manual_bloc_hierarchy — proves a reason after the rule name keeps the file-level ignore working

sealed class IgnoredEvent {}

class ClickedIgnoredEvent extends IgnoredEvent {}
