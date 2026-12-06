// Helpers for grocy-reader.yaml — pure functions, no ESPHome dependencies,
// so they can be unit-tested on a PC.
#pragma once
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <string>

namespace grocy {

inline bool leap(int y) { return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0; }

inline int month_days(int y, int m) {
  static const int d[] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
  return (m == 2 && leap(y)) ? 29 : d[m - 1];
}

inline bool valid_date(int y, int m, int d) {
  return y >= 2000 && y <= 2999 && m >= 1 && m <= 12 && d >= 1 && d <= month_days(y, m);
}

inline std::string ymd(int y, int m, int d) {
  char b[16];
  snprintf(b, sizeof b, "%04d-%02d-%02d", y, m, d);
  return b;
}

// Today + n days, calendar-correct.
inline std::string add_days(int y, int m, int d, int n) {
  struct tm t = {};
  t.tm_year = y - 1900;
  t.tm_mon = m - 1;
  t.tm_mday = d + n;
  t.tm_hour = 12;   // midday, so DST changes can't push the date over
  mktime(&t);
  return ymd(t.tm_year + 1900, t.tm_mon + 1, t.tm_mday);
}

// Keypad digits -> Grocy date "YYYY-MM-DD". Returns "" when invalid.
//   1-3 digits : days from today            7       -> today + 7
//   4 digits   : DDMM (this year, or next   2510    -> 25 Oct
//                year if already past)
//   6 digits   : DDMMYY                     251026
//   8 digits   : DDMMYYYY                   25102026
inline std::string entry_to_date(const std::string &e, int ty, int tm, int td) {
  if (e.empty()) return "";
  for (char c : e)
    if (c < '0' || c > '9') return "";
  const size_t n = e.size();
  if (n <= 3) return add_days(ty, tm, td, atoi(e.c_str()));
  if (n != 4 && n != 6 && n != 8) return "";
  int d = atoi(e.substr(0, 2).c_str());
  int m = atoi(e.substr(2, 2).c_str());
  int y;
  if (n == 4) {
    y = ty;
    if (m < tm || (m == tm && d < td)) y++;
  } else if (n == 6) {
    y = 2000 + atoi(e.substr(4, 2).c_str());
  } else {
    y = atoi(e.substr(4, 4).c_str());
  }
  return valid_date(y, m, d) ? ymd(y, m, d) : "";
}

// "YYYY-MM-DD" -> y, m, d. False if malformed or the "never" date.
inline bool parse_iso(const std::string &s, int &y, int &m, int &d) {
  if (s.size() != 10 || s[4] != '-' || s[7] != '-') return false;
  y = atoi(s.substr(0, 4).c_str());
  m = atoi(s.substr(5, 2).c_str());
  d = atoi(s.substr(8, 2).c_str());
  return y < 2999 && valid_date(y, m, d);
}

// "DDMMYYYY" (exactly 8 digits) -> y, m, d
inline bool parse_ddmmyyyy(const std::string &e, int &y, int &m, int &d) {
  if (e.size() != 8) return false;
  for (char c : e)
    if (c < '0' || c > '9') return false;
  d = atoi(e.substr(0, 2).c_str());
  m = atoi(e.substr(2, 2).c_str());
  y = atoi(e.substr(4, 4).c_str());
  return valid_date(y, m, d);
}

// "2026-10-25" -> "25102026"
inline std::string iso_to_ddmmyyyy(const std::string &s) {
  if (s.size() != 10) return "";
  return s.substr(8, 2) + s.substr(5, 2) + s.substr(0, 4);
}

// "25102026" -> "25/10/2026" (anything else unchanged)
inline std::string pretty_entry_date(const std::string &e) {
  if (e.size() != 8) return e;
  return e.substr(0, 2) + "/" + e.substr(2, 2) + "/" + e.substr(4);
}

// "2026-10-25" -> "25/10/26";  "2999-12-31" -> "never"
inline std::string short_date(const std::string &s) {
  if (s.size() != 10) return s;
  if (s.compare(0, 4, "2999") == 0) return "never";
  return s.substr(8, 2) + "/" + s.substr(5, 2) + "/" + s.substr(2, 2);
}

// 1 -> "1", 0.5 -> "0.5", 1.25 -> "1.25"
inline std::string num(float v) {
  char b[24];
  snprintf(b, sizeof b, "%g", v);
  return b;
}

inline std::string money(float v) {
  char b[24];
  snprintf(b, sizeof b, "%.2f", v);
  return b;
}

// Make a barcode safe to put in a URL path (letters, digits, - _ . ~ stay as they are).
inline std::string url_encode(const std::string &s) {
  std::string out;
  char b[4];
  for (unsigned char c : s) {
    if ((c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') ||
        c == '-' || c == '_' || c == '.' || c == '~') out += (char) c;
    else { snprintf(b, sizeof b, "%%%02X", c); out += b; }
  }
  return out;
}

// Trim a UTF-8 string by one code point from the end.
inline void pop_utf8(std::string &s) {
  while (!s.empty() && (static_cast<unsigned char>(s.back()) & 0xC0) == 0x80) s.pop_back();
  if (!s.empty()) s.pop_back();
}

}  // namespace grocy
