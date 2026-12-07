// Helpers for grocy-reader.yaml: pure functions, no ESPHome dependencies,
// so they can be unit-tested on a PC (the RTC buffer and the flash copy at the end are ESP only).
#pragma once
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <map>
#include <string>
#include <vector>
#ifdef ESP_PLATFORM
#include "esp_attr.h"
#include "esp_heap_caps.h"
#include "nvs.h"
#endif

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
  char b[40];   // room for any int, so the compiler doesn't warn about truncation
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

// A time as Grocy writes it, "2026-12-07 20:14:42", in seconds on an even scale; -1 if it isn't
// one. No time zones: only good for comparing two times from the same Grocy (its clock now,
// from /api/system/time, and the time on a row of its stock journal).
inline long long stamp_secs(const std::string &s) {
  int y, mo, d, h, mi, se;
  if (sscanf(s.c_str(), "%d-%d-%d %d:%d:%d", &y, &mo, &d, &h, &mi, &se) != 6) return -1;
  if (!valid_date(y, mo, d) || h < 0 || h > 23 || mi < 0 || mi > 59 || se < 0 || se > 60) return -1;
  y -= mo <= 2;                                    // days since 1970-01-01, leap years and all
  const long long era = y / 400;
  const long long yoe = y - era * 400;
  const long long doy = (153 * (mo + (mo > 2 ? -3 : 9)) + 2) / 5 + d - 1;
  const long long days = era * 146097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719468;
  return days * 86400 + h * 3600 + mi * 60 + se;
}

// Trim a UTF-8 string by one code point from the end.
inline void pop_utf8(std::string &s) {
  while (!s.empty() && (static_cast<unsigned char>(s.back()) & 0xC0) == 0x80) s.pop_back();
  if (!s.empty()) s.pop_back();
}

// Whole days from today (ty-tm-td) to an ISO date: 0 = today, 1 = tomorrow, -2 = two days ago.
// 99999 for "never" (2999-12-31) or anything unreadable.
inline int days_until(const std::string &iso, int ty, int tm, int td) {
  int y, m, d;
  if (!parse_iso(iso, y, m, d)) return 99999;
  struct tm a = {}, b = {};
  a.tm_year = y - 1900;  a.tm_mon = m - 1;  a.tm_mday = d;  a.tm_hour = 12;
  b.tm_year = ty - 1900; b.tm_mon = tm - 1; b.tm_mday = td; b.tm_hour = 12;
  const double s = difftime(mktime(&a), mktime(&b));
  return (int) (s >= 0 ? (s + 43200) / 86400 : (s - 43200) / 86400);
}

// Default best-before days for a purchase going to a place, as Grocy does it: a product that
// normally lives outside the freezer gets its "after freezing" days when it goes into one, and
// one that normally lives in a freezer gets its "after thawing" days when it goes anywhere else
// (each only if the product has them). -1 = never.
inline int eff_bb_days(int def_days, int freeze_days, int thaw_days, bool default_is_freezer, bool to_freezer) {
  if (to_freezer && !default_is_freezer && freeze_days != 0) return freeze_days;
  if (!to_freezer && default_is_freezer && thaw_days > 0) return thaw_days;
  return def_days;
}
inline int eff_bb_days(int def_days, int freeze_days, bool default_is_freezer, bool to_freezer) {
  return eff_bb_days(def_days, freeze_days, 0, default_is_freezer, to_freezer);
}

// The most a consume or spoiled save can take, or (open) a "mark opened": what's in stock, or
// what's still unopened. Grocy refuses more than that.
inline float takeable(float stock, float opened, bool open) {
  const float a = open ? stock - opened : stock;
  return a < 0 ? 0 : a;
}

// A consume, a spoiled or an "opened" save for more than there is: Grocy would refuse it. Not
// known while Grocy can't be reached, and not worked out for products weighed with their
// container (tare weight), where the amount means something else. mode: 0 consume, 1 spoiled.
inline bool lacking(bool known, bool tare, int mode, bool open, float qty, float stock, float opened) {
  return known && !tare && (mode == 0 || mode == 1) && qty > takeable(stock, opened, open && mode == 0) + 0.0001f;
}

// Seconds an item waits on screen before it saves by itself: the auto-save delay, and longer
// (twice that, at least 8 s) once a key has been pressed for it, as someone may still be typing.
inline int save_delay_s(int auto_save_s, bool touched) {
  if (!touched) return auto_save_s;
  return auto_save_s * 2 > 8 ? auto_save_s * 2 : 8;
}

// ── Accent-free matching ─────────────────────────────────────
// Lower case, with accents taken off: "Żółty Ser" -> "zolty ser". Covers Latin-1 and
// Latin Extended-A (Polish, German, French, Czech ...); anything else is kept as it is.
inline std::string fold(const std::string &s) {
  // base letter for U+00C0..U+00FF, then U+0100..U+017F
  static const char L1[] = "aaaaaaaceeeeiiiidnooooo ouuuuytsaaaaaaaceeeeiiiidnooooo ouuuuyty";
  static const char LA[] =
      "aaaaaa" "cccccccc" "dddd" "eeeeeeeeee" "gggggggg" "hhhh" "iiiiiiiiii" "ii" "jj" "kkk"
      "llllllllll" "nnnnnnnnn" "oooooo" "oo" "rrrrrr" "ssssssss" "tttttt" "uuuuuuuuuuuu" "ww"
      "yyy" "zzzzzz" "s";
  std::string out;
  out.reserve(s.size());
  for (size_t i = 0; i < s.size();) {
    const unsigned char c = s[i];
    if (c < 0x80) {
      out += (char) ((c >= 'A' && c <= 'Z') ? c + 32 : c);
      i++;
      continue;
    }
    size_t n = (c & 0xE0) == 0xC0 ? 2 : (c & 0xF0) == 0xE0 ? 3 : (c & 0xF8) == 0xF0 ? 4 : 1;
    if (i + n > s.size()) n = s.size() - i;
    if (n == 2) {
      const unsigned cp = ((c & 0x1F) << 6) | (static_cast<unsigned char>(s[i + 1]) & 0x3F);
      if (cp >= 0xC0 && cp <= 0xFF) { out += L1[cp - 0xC0]; i += 2; continue; }
      if (cp >= 0x100 && cp <= 0x17F) { out += LA[cp - 0x100]; i += 2; continue; }
    }
    out.append(s, i, n);
    i += n;
  }
  return out;
}

// Allocator for the big lists (products, barcodes): puts them in PSRAM. Plain new/malloc only
// uses the ESP32's internal RAM, which a few thousand names fill up (and then the unit resets).
template <class T> struct PsramAlloc {
  using value_type = T;
  PsramAlloc() = default;
  template <class U> PsramAlloc(const PsramAlloc<U> &) {}
  T *allocate(size_t n) {
#ifdef ESP_PLATFORM
    void *p = heap_caps_malloc(n * sizeof(T), MALLOC_CAP_SPIRAM | MALLOC_CAP_8BIT);
    if (p == nullptr) p = malloc(n * sizeof(T));
#else
    void *p = malloc(n * sizeof(T));
#endif
    if (p == nullptr) abort();
    return static_cast<T *>(p);
  }
  void deallocate(T *p, size_t) { free(p); }
  template <class U> bool operator==(const PsramAlloc<U> &) const { return true; }
  template <class U> bool operator!=(const PsramAlloc<U> &) const { return false; }
};
using PString = std::basic_string<char, std::char_traits<char>, PsramAlloc<char>>;
template <class T> using PVec = std::vector<T, PsramAlloc<T>>;

struct Product {
  int id;
  PString name;
  PString key;   // fold(name), worked out once: sorting and searching use it
  // The only way to make one, so the key can't be left out (a firmware file older than this
  // header fails to build rather than leaving search without keys).
  Product(int id_, const char *name_) : id(id_), name(name_) {
    const std::string k = fold(name_);
    key.assign(k.data(), k.size());
  }
  std::string str() const { return std::string(name.data(), name.size()); }
};

inline Product make_product(int id, const char *name) { return Product(id, name); }

struct Barcode {
  PString code;
  int pid;
};

// Upper limits for the copies, far above any household's lists; they only stop a Grocy that
// misbehaves from filling the memory.
constexpr size_t MAX_PRODUCTS = 10000;
constexpr size_t MAX_BARCODES = 20000;

// How well a product name matches what was typed: -1 no match, 0 the name starts with it,
// 1 a word in the name starts with it, 2 it's somewhere in the middle. Every word typed has
// to be in the name, in any order. Both arguments already folded.
template <class S> inline int match_rank(const S &name, const std::string &query) {
  int rank = -1;
  size_t i = 0;
  bool first = true;
  while (i < query.size()) {
    while (i < query.size() && query[i] == ' ') i++;
    size_t j = query.find(' ', i);
    if (j == std::string::npos) j = query.size();
    if (j > i) {
      const std::string w = query.substr(i, j - i);
      size_t p = name.find(w.data(), 0, w.size());
      if (p == S::npos) return -1;
      if (first) {
        rank = 2;
        for (; p != S::npos; p = name.find(w.data(), p + 1, w.size())) {
          if (p == 0) { rank = 0; break; }
          if (name[p - 1] == ' ' || name[p - 1] == '-' || name[p - 1] == '(') rank = 1;
        }
        first = false;
      }
    }
    i = j;
  }
  return rank;
}

// Up to max products matching the query, best first, A-Z within each rank (the list is kept
// sorted A-Z). Returns positions in the list.
inline std::vector<size_t> find_products(const PVec<Product> &list, const std::string &query,
                                         size_t max) {
  const std::string q = fold(query);
  std::vector<size_t> best[3];
  for (size_t n = 0; n < list.size(); n++) {
    const int r = match_rank(list[n].key, q);
    if (r >= 0 && best[r].size() < max) best[r].push_back(n);
  }
  std::vector<size_t> out;
  for (auto &b : best)
    for (size_t n : b)
      if (out.size() < max) out.push_back(n);
  return out;
}

// A-Z, ignoring case and accents
inline void sort_products(PVec<Product> &list) {
  std::sort(list.begin(), list.end(),
            [](const Product &a, const Product &b) { return a.key < b.key; });
}

// ── Finding a product with the keypad: one press per letter ──
// The keys carry letters as on a phone (2 abc, 3 def ... 9 wxyz). What's typed is a row of keys,
// "6455", and a name matches when one of its words starts with letters from those keys ("Milk").
// 0 separates words, which can come in any order; a digit in a name is typed with its own key.

// The key that types this character of a folded name; '0' for anything that separates words
// (the digit 0 too), '?' for a letter fold() doesn't know, which no key types.
inline char t9_key(unsigned char c) {
  static const char L[] = "22233344455566677778889999";
  if (c >= 'a' && c <= 'z') return L[c - 'a'];
  if (c >= '1' && c <= '9') return (char) c;
  return c >= 0x80 ? '?' : '0';
}

constexpr size_t T9_NONE = (size_t) -1;

// Where a word that starts with these n keys begins in the (folded) name; T9_NONE if nowhere
template <class S> inline size_t t9_find(const S &name, const char *keys, size_t n) {
  for (size_t p = 0; p + n <= name.size(); p++) {
    if (p > 0 && t9_key(name[p - 1]) != '0') continue;      // not the start of a word
    size_t i = 0;
    while (i < n && t9_key(name[p + i]) == keys[i]) i++;
    if (i == n) return p;
  }
  return T9_NONE;
}

// How well a (folded) name matches the keys typed: -1 not at all, 0 the name starts with the
// first word typed, 1 a later word of the name does. Every word typed has to match.
template <class S> inline int t9_rank(const S &name, const std::string &keys) {
  int rank = -1;
  size_t i = 0;
  while (i < keys.size()) {
    if (keys[i] == '0') { i++; continue; }
    size_t j = keys.find('0', i);
    if (j == std::string::npos) j = keys.size();
    const size_t p = t9_find(name, keys.data() + i, j - i);
    if (p == T9_NONE) return -1;
    if (rank < 0) rank = p == 0 ? 0 : 1;
    i = j;
  }
  return rank;
}

// Up to max products matching the keys, best first, A-Z within each rank. Positions in the list.
inline std::vector<size_t> find_products_t9(const PVec<Product> &list, const std::string &keys,
                                            size_t max) {
  std::vector<size_t> best[2];
  for (size_t n = 0; n < list.size(); n++) {
    const int r = t9_rank(list[n].key, keys);
    if (r >= 0 && best[r].size() < max) best[r].push_back(n);
  }
  std::vector<size_t> out;
  for (auto &b : best)
    for (size_t n : b)
      if (out.size() < max) out.push_back(n);
  return out;
}

// What the keys typed so far spell in this (folded) name: "6455" in "milk" is "milk". A word
// that isn't in the name stays as the keys that were pressed; 0 shows as a space.
template <class S> inline std::string t9_echo(const S &name, const std::string &keys) {
  std::string out;
  size_t i = 0;
  while (i < keys.size()) {
    if (keys[i] == '0') { out += ' '; i++; continue; }
    size_t j = keys.find('0', i);
    if (j == std::string::npos) j = keys.size();
    const size_t p = t9_find(name, keys.data() + i, j - i);
    if (p == T9_NONE) out.append(keys, i, j - i);
    else out.append(name.data() + p, j - i);
    i = j;
  }
  return out;
}

// The same search as a regular expression for Grocy's API (query[]=name§...), for when the unit
// has no copy of the product list yet or the product is newer than the copy. Grocy's matching
// knows nothing of accents or capitals, so each key lists every letter it can stand for. Only
// the first keys of the first word are used, as many as keep the encoded text within max_encoded
// (the request's first line has to fit the HTTP client's send buffer); what Grocy finds is then
// checked against all the keys with t9_rank. Grocy's filter takes no [ ], hence ( | ).
inline std::string t9_regex(const std::string &keys, size_t max_encoded) {
  static const char *const L[10] = {"", "", "abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"};
  size_t i = 0;
  while (i < keys.size() && keys[i] == '0') i++;
  std::string out = "(^| |-)";
  for (; i < keys.size() && keys[i] >= '1' && keys[i] <= '9'; i++) {
    std::string part = "(";
    part += keys[i];
    for (const char *l = L[keys[i] - '0']; *l; l++) {
      part += '|'; part += *l;
      part += '|'; part += (char) (*l - 32);
      for (unsigned cp = 0xC0; cp <= 0x17F; cp++) {         // the accented letters fold() knows
        const char u[3] = {(char) (0xC0 | (cp >> 6)), (char) (0x80 | (cp & 0x3F)), 0};
        const std::string f = fold(u);
        if (f.size() == 1 && f[0] == *l) { part += '|'; part += u; }
      }
    }
    part += ')';
    if (url_encode(out + part).size() > max_encoded) break;
    out += part;
  }
  return out;
}

// ── A save on its way to Grocy (kept in a queue while Grocy can't be reached) ──
enum Action { CONSUME = 0, SPOILED = 1, PURCHASE = 2, OPEN = 3, INVENTORY = 4 };

struct Save {
  int action = CONSUME;
  int pid = 0;            // Grocy product id, 0 = go by barcode
  std::string code;       // barcode, when pid is 0
  std::string name;       // for the screen
  float qty = 1;          // amount; for INVENTORY the new total
  float price = -1;       // < 0 = not set
  std::string bbd;        // best before, "" = product default
  int loc = 0;            // location id, 0 = product default
  uint32_t seq = 0;       // number given when it was queued, to find it again
};

// Grocy's answer to a save that isn't 2xx: true if sending it again can't help (Grocy turned
// the save itself down, e.g. "not enough in stock"), false if it may work later (server or
// proxy fault, timeout, rate limit, API key refused).
inline bool refused_for_good(int status) {
  return status >= 400 && status < 500 && status != 401 && status != 403 && status != 408 && status != 429;
}

// No answer at all: the request went out and nothing came back in time (ESPHome hands that to
// on_response as status -1). Grocy may still have carried it out.
inline bool no_answer(int status) { return status <= 0; }

// Grocy, or a proxy in front of it, can't answer right now, but asking again may work: no
// answer, a server fault, a timeout or a rate limit.
inline bool try_later(int status) { return status <= 0 || status >= 500 || status == 408 || status == 429; }

// "+2 Milk", "-1 Milk", "spoiled 1 Milk", "opened 1 Milk", "Milk: count 5"
inline std::string describe(const Save &s) {
  switch (s.action) {
    case PURCHASE: return "+" + num(s.qty) + " " + s.name;
    case SPOILED: return "spoiled " + num(s.qty) + " " + s.name;
    case OPEN: return "opened " + num(s.qty) + " " + s.name;
    case INVENTORY: return s.name + ": count " + num(s.qty);
    default: return "-" + num(s.qty) + " " + s.name;
  }
}

// The queue as text, so it can be kept in RTC memory: fields split by 0x1F, saves by 0x1E.
// Names are cut to 40 bytes; the barcode is only kept when there's no product id to go by.
inline std::string pack_save(const Save &s) {
  std::string name = s.name;
  while (name.size() > 40) pop_utf8(name);
  char b[96];   // room for the longest numbers
  // %.9g: enough digits to get the same float back (%g keeps only 6: 12345.67 -> 12345.7)
  snprintf(b, sizeof b, "%d\x1F%d\x1F%.9g\x1F%.9g\x1F%d\x1F", s.action, s.pid, s.qty, s.price, s.loc);
  return std::string(b) + (s.pid > 0 ? std::string() : s.code) + "\x1F" + s.bbd + "\x1F" + name + "\x1E";
}

// Saves that don't fit in max bytes are left out (the newest ones).
inline std::string pack_saves(const std::vector<Save> &q, size_t max) {
  std::string out;
  for (const Save &s : q) {
    const std::string rec = pack_save(s);
    if (out.size() + rec.size() > max) break;
    out += rec;
  }
  return out;
}

inline std::vector<Save> unpack_saves(const std::string &txt) {
  std::vector<Save> q;
  size_t i = 0;
  while (i < txt.size()) {
    size_t e = txt.find('\x1E', i);
    if (e == std::string::npos) break;
    std::vector<std::string> f;
    size_t a = i;
    while (a <= e) {
      size_t b = txt.find('\x1F', a);
      if (b == std::string::npos || b > e) b = e;
      f.push_back(txt.substr(a, b - a));
      a = b + 1;
    }
    if (f.size() == 8) {
      Save s;
      s.action = atoi(f[0].c_str());
      s.pid = atoi(f[1].c_str());
      s.qty = (float) atof(f[2].c_str());
      s.price = (float) atof(f[3].c_str());
      s.loc = atoi(f[4].c_str());
      s.code = f[5];
      s.bbd = f[6];
      s.name = f[7];
      if (s.action >= CONSUME && s.action <= INVENTORY && (s.pid > 0 || !s.code.empty())) {
        s.seq = static_cast<uint32_t>(q.size() + 1);
        q.push_back(s);
      }
    }
    i = e + 1;
  }
  return q;
}

// Saves waiting for Grocy are copied to RTC memory each time the list changes. That memory
// survives deep sleep (the rocker), a restart and a crash, but not a power cut: for that there
// is a second copy in flash (further down).
constexpr size_t MAX_QUEUE = 30;           // most saves that can wait
constexpr size_t RTC_QUEUE_BYTES = 3060;   // room for 30 saves with 40-byte names
constexpr uint32_t RTC_QUEUE_MAGIC = 0x47525132;   // "GRQ2"
struct RtcQueue {
  uint32_t magic;                          // RTC_QUEUE_MAGIC when data holds saves
  uint32_t len;
  uint32_t sum;                            // checksum of data, to spot a stale or garbled copy
  char data[RTC_QUEUE_BYTES];
};
#ifdef ESP_PLATFORM
static RTC_NOINIT_ATTR RtcQueue rtc_queue;  // not cleared at start-up
#else
static RtcQueue rtc_queue;                  // (tests on a PC)
#endif

inline uint32_t checksum(const char *p, size_t n) {   // FNV-1a
  uint32_t h = 2166136261u;
  for (size_t i = 0; i < n; i++) { h ^= (uint8_t) p[i]; h *= 16777619u; }
  return h;
}

// Runtime state used by grocy-reader.yaml. Kept here rather than as ESPHome globals, which are
// declared before this header is included and so can't use its types.
inline Save save_now;                      // the save just made (what enqueue keeps)
inline std::vector<Save> queue;            // saves waiting for Grocy, oldest first
inline uint32_t next_seq = 1000;           // for Save::seq (the ones restored at start-up are 1, 2, ...)
inline Save sending;                       // the save on its way to Grocy (one at a time)
inline bool sending_from_queue = false;    // ... and whether it came from the queue

// The same text in flash (NVS), for a power cut. Written when the list changes, which only
// happens while Grocy can't be reached, so the flash sees few writes. Each write takes a few
// milliseconds. On a PC (tests) the "flash" is a string.
#ifndef ESP_PLATFORM
inline std::string fake_flash;
#endif
inline std::string flash_copy;             // what the flash holds, as far as known
inline bool flash_known = false;           //   (not known until the first write or read)

inline void flash_store(const std::string &t) {
  if (flash_known && t == flash_copy) return;
#ifdef ESP_PLATFORM
  nvs_handle_t h;
  if (nvs_open("grocy_reader", NVS_READWRITE, &h) != ESP_OK) return;
  esp_err_t e = t.empty() ? nvs_erase_key(h, "queue") : nvs_set_blob(h, "queue", t.data(), t.size());
  if (e == ESP_ERR_NVS_NOT_FOUND) e = ESP_OK;        // nothing there to erase
  if (e == ESP_OK) e = nvs_commit(h);
  nvs_close(h);
  if (e != ESP_OK) { flash_known = false; return; }  // try again at the next change
#else
  fake_flash = t;
#endif
  flash_copy = t;
  flash_known = true;
}

inline std::string flash_load() {
  std::string t;
#ifdef ESP_PLATFORM
  nvs_handle_t h;
  if (nvs_open("grocy_reader", NVS_READONLY, &h) != ESP_OK) return t;   // never written
  size_t len = 0;
  if (nvs_get_blob(h, "queue", nullptr, &len) == ESP_OK && len > 0 && len <= RTC_QUEUE_BYTES) {
    t.resize(len);
    if (nvs_get_blob(h, "queue", &t[0], &len) != ESP_OK) t.clear();
  }
  nvs_close(h);
#else
  t = fake_flash;
#endif
  return t;
}

// Copy the queue to RTC memory and to flash.
inline void store_queue() {
  RtcQueue &r = rtc_queue;
  const std::string t = pack_saves(queue, sizeof(r.data));
  r.magic = 0;                             // not valid while it's being written
  memcpy(r.data, t.data(), t.size());
  r.len = (uint32_t) t.size();
  r.sum = checksum(r.data, r.len);
  r.magic = RTC_QUEUE_MAGIC;               // valid, also when it's empty: then the flash copy isn't asked
  flash_store(t);
}

// At start-up: take back the saves that were waiting. Returns how many.
// The RTC copy is the one to go by when it's intact (after the rocker, a restart or a crash).
// After a power cut it's gone, and the flash copy is used.
inline size_t restore_queue() {
  RtcQueue &r = rtc_queue;
  flash_copy = flash_load();               // read once, so that flash is only written when it differs
  flash_known = true;
  if (r.magic == RTC_QUEUE_MAGIC && r.len <= sizeof(r.data) && r.sum == checksum(r.data, r.len))
    queue = unpack_saves(std::string(r.data, r.len));
  else
    queue = unpack_saves(flash_copy);
  store_queue();                           // both copies now say the same (clears a garbled one)
  return queue.size();
}

// Whether one more save can wait: at most MAX_QUEUE, and all of them must fit in RTC memory.
inline bool queue_has_room(const Save &s) {
  if (queue.size() >= MAX_QUEUE) return false;
  size_t n = pack_save(s).size();
  for (const Save &q : queue) n += pack_save(q).size();
  return n <= RTC_QUEUE_BYTES;
}

// Add a save to the end of the queue, numbered.
inline void queue_save(Save s) {
  s.seq = ++next_seq;
  queue.push_back(s);
  store_queue();
}

// Take the save with this number out of the queue; false if it isn't there any more.
inline bool unqueue(uint32_t seq) {
  for (auto it = queue.begin(); it != queue.end(); ++it)
    if (it->seq == seq) { queue.erase(it); store_queue(); return true; }
  return false;
}
inline PVec<Product> products;             // copy of Grocy's active products, A-Z
inline PVec<Product> new_products;         // the next copy, while it loads
inline PVec<Barcode> barcodes;             // copy of Grocy's barcodes
inline PVec<Barcode> new_barcodes;         // the next copy, while it loads
inline int cache_last_id = 0;              // highest id in the copy so far (pages come in id order)

// Hands an HTTP reply to ArduinoJson a piece at a time (ArduinoJson calls read() and readBytes()),
// so a reply of any length is parsed through a 512-byte buffer instead of being kept whole.
// C is ESPHome's HttpContainer: its read() gives > 0 bytes, 0 for "nothing yet" or "all read"
// (is_read_complete() tells them apart), < 0 for an error. tick(waiting) runs after every read
// (feed the watchdog there, and pause when waiting) and returns the milliseconds since the start;
// past limit_ms the reply counts as ended. A reply that ends early leaves ArduinoJson with
// IncompleteInput, and cut_short() says it didn't finish.
template<typename C, typename Tick> class BodyReader {
 public:
  BodyReader(C *c, Tick tick, uint32_t limit_ms) : c_(c), tick_(tick), limit_(limit_ms) {}
  int read() { return (pos_ < len_ || fill_()) ? buf_[pos_++] : -1; }
  size_t readBytes(char *out, size_t n) {
    size_t k = 0;
    while (k < n && (pos_ < len_ || fill_())) {
      const size_t m = std::min(n - k, len_ - pos_);
      memcpy(out + k, buf_ + pos_, m);
      pos_ += m;
      k += m;
    }
    return k;
  }
  size_t total() const { return total_; }      // bytes received so far
  bool cut_short() const { return cut_; }      // a read error or the time limit, not the end of the reply

 private:
  bool fill_() {
    while (!end_) {
      const int r = c_->read(buf_, sizeof(buf_));
      const uint32_t t = tick_(r == 0);
      if (r > 0) {
        len_ = (size_t) r;
        pos_ = 0;
        total_ += len_;
        if (t >= limit_) cut_ = end_ = true;   // this piece still counts
        return true;
      }
      if (r < 0) cut_ = end_ = true;
      else if (c_->is_read_complete()) end_ = true;
      else if (t >= limit_) cut_ = end_ = true;
    }
    return false;
  }
  C *c_;
  Tick tick_;
  uint32_t limit_;
  uint8_t buf_[512];
  size_t len_ = 0, pos_ = 0, total_ = 0;
  bool end_ = false, cut_ = false;
};

}  // namespace grocy

