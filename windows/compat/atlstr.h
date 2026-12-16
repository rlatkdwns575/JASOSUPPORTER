// Stand-in for the Visual C++ ATL header <atlstr.h>.
// flutter_secure_storage_windows only uses CA2W and CW2A. The Build Tools
// install on this machine does not include the ATL component, so the real
// header is absent. This file is placed ahead of the system include path
// for that plugin only.

#ifndef JASOSUPPORTER_COMPAT_ATLSTR_H_
#define JASOSUPPORTER_COMPAT_ATLSTR_H_

#include <windows.h>

#include <string>

class CA2W {
 public:
  explicit CA2W(const char* text) {
    const char* source = text == nullptr ? "" : text;
    const int needed = MultiByteToWideChar(CP_ACP, 0, source, -1, nullptr, 0);
    if (needed <= 0) {
      buffer_.assign(1, L'\0');
    } else {
      buffer_.resize(static_cast<size_t>(needed));
      MultiByteToWideChar(
          CP_ACP, 0, source, -1, buffer_.data(), needed);
    }
    m_psz = buffer_.data();
  }

  CA2W(const CA2W&) = delete;
  CA2W& operator=(const CA2W&) = delete;

  LPWSTR m_psz = nullptr;

 private:
  std::wstring buffer_;
};

class CW2A {
 public:
  explicit CW2A(const wchar_t* text) {
    const wchar_t* source = text == nullptr ? L"" : text;
    const int needed =
        WideCharToMultiByte(CP_ACP, 0, source, -1, nullptr, 0, nullptr, nullptr);
    if (needed <= 0) {
      buffer_.assign(1, '\0');
    } else {
      buffer_.resize(static_cast<size_t>(needed));
      WideCharToMultiByte(
          CP_ACP, 0, source, -1, buffer_.data(), needed, nullptr, nullptr);
    }
    m_psz = buffer_.data();
  }

  CW2A(const CW2A&) = delete;
  CW2A& operator=(const CW2A&) = delete;

  operator const char*() const { return m_psz; }

  LPSTR m_psz = nullptr;

 private:
  std::string buffer_;
};

#endif  // JASOSUPPORTER_COMPAT_ATLSTR_H_
