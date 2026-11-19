/// فئات العرض (القسم 6). المصدر الوحيد لنقاط الانقسام في المشروع.
enum WindowClass { compact, medium, expanded, large }

WindowClass windowClassOf(double width) {
  if (width < 600) return WindowClass.compact;
  if (width < 840) return WindowClass.medium;
  if (width < 1200) return WindowClass.expanded;
  return WindowClass.large;
}

const double kLargeContentMaxWidth = 1440;
