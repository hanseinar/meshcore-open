#include "desktop_integration.h"

#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include "resource.h"

namespace {

constexpr wchar_t kRegistryKey[] = L"Software\\LA8DKA\\MeshCore Open LA8DKA";
constexpr wchar_t kCloseToTrayValue[] = L"CloseToTray";

constexpr UINT kTrayCallbackMessage = WM_APP + 1;
constexpr UINT kTrayIconId = 1;
constexpr UINT kMenuOpen = 1;
constexpr UINT kMenuQuit = 2;

DWORD ReadDword(const wchar_t* name, DWORD fallback) {
  DWORD value = 0;
  DWORD size = sizeof(value);
  if (::RegGetValueW(HKEY_CURRENT_USER, kRegistryKey, name, RRF_RT_REG_DWORD,
                     nullptr, &value, &size) != ERROR_SUCCESS) {
    return fallback;
  }
  return value;
}

void WriteDword(const wchar_t* name, DWORD value) {
  HKEY key = nullptr;
  if (::RegCreateKeyExW(HKEY_CURRENT_USER, kRegistryKey, 0, nullptr, 0,
                        KEY_SET_VALUE, nullptr, &key,
                        nullptr) != ERROR_SUCCESS) {
    return;
  }
  ::RegSetValueExW(key, name, 0, REG_DWORD,
                   reinterpret_cast<const BYTE*>(&value), sizeof(value));
  ::RegCloseKey(key);
}

std::wstring Utf16FromUtf8(const std::string& text) {
  if (text.empty()) {
    return std::wstring();
  }
  int length = ::MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS,
                                     text.data(),
                                     static_cast<int>(text.size()), nullptr, 0);
  if (length <= 0) {
    return std::wstring();
  }
  std::wstring result(length, L'\0');
  ::MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, text.data(),
                        static_cast<int>(text.size()), result.data(), length);
  return result;
}

// Reads a string entry of a channel argument map; keeps |target| otherwise.
void ReadText(const flutter::EncodableMap& map, const char* key,
              std::wstring* target) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it == map.end()) {
    return;
  }
  if (const auto* value = std::get_if<std::string>(&it->second)) {
    *target = Utf16FromUtf8(*value);
  }
}

UINT TaskbarCreatedMessage() {
  static UINT message = ::RegisterWindowMessageW(L"TaskbarCreated");
  return message;
}

}  // namespace

UINT DesktopIntegration::ActivateMessage() {
  static UINT message =
      ::RegisterWindowMessageW(L"LA8DKA.MeshCoreOpen.Activate");
  return message;
}

DesktopIntegration::DesktopIntegration(HWND window,
                                       flutter::BinaryMessenger* messenger)
    : window_(window) {
  icon_ = static_cast<HICON>(::LoadImageW(
      ::GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON), IMAGE_ICON,
      ::GetSystemMetrics(SM_CXSMICON), ::GetSystemMetrics(SM_CYSMICON), 0));
  AddTrayIcon();

  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "no.la8dka/desktop",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    HandleMethodCall(call, std::move(result));
  });
}

DesktopIntegration::~DesktopIntegration() {
  if (channel_) {
    channel_->SetMethodCallHandler(nullptr);
  }
  RemoveTrayIcon();
  if (icon_) {
    ::DestroyIcon(icon_);
  }
}

void DesktopIntegration::AddTrayIcon() {
  NOTIFYICONDATAW data = {};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  data.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  data.uCallbackMessage = kTrayCallbackMessage;
  data.hIcon = icon_;
  wcsncpy_s(data.szTip, text_tooltip_.c_str(), _TRUNCATE);
  tray_added_ = ::Shell_NotifyIconW(NIM_ADD, &data) != FALSE;
}

void DesktopIntegration::RemoveTrayIcon() {
  if (!tray_added_) {
    return;
  }
  NOTIFYICONDATAW data = {};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  ::Shell_NotifyIconW(NIM_DELETE, &data);
  tray_added_ = false;
}

void DesktopIntegration::ShowMainWindow() {
  ::ShowWindow(window_, SW_SHOW);
  if (::IsIconic(window_)) {
    ::ShowWindow(window_, SW_RESTORE);
  }
  ::SetForegroundWindow(window_);
}

void DesktopIntegration::ShowTrayMenu() {
  HMENU menu = ::CreatePopupMenu();
  if (!menu) {
    return;
  }
  ::AppendMenuW(menu, MF_STRING, kMenuOpen, text_open_.c_str());
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuQuit, text_quit_.c_str());
  ::SetMenuDefaultItem(menu, kMenuOpen, FALSE);

  POINT point;
  ::GetCursorPos(&point);
  // Without this the menu does not close when the user clicks elsewhere.
  ::SetForegroundWindow(window_);
  UINT command = static_cast<UINT>(
      ::TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON | TPM_NONOTIFY,
                       point.x, point.y, 0, window_, nullptr));
  ::PostMessageW(window_, WM_NULL, 0, 0);
  ::DestroyMenu(menu);

  if (command == kMenuOpen) {
    ShowMainWindow();
  } else if (command == kMenuQuit) {
    Quit();
  }
}

void DesktopIntegration::ShowStillRunningHint() {
  if (hint_shown_ || !tray_added_) {
    return;
  }
  hint_shown_ = true;
  NOTIFYICONDATAW data = {};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = kTrayIconId;
  data.uFlags = NIF_INFO;
  data.dwInfoFlags = NIIF_INFO;
  wcsncpy_s(data.szInfoTitle, text_hidden_title_.c_str(), _TRUNCATE);
  wcsncpy_s(data.szInfo, text_hidden_body_.c_str(), _TRUNCATE);
  ::Shell_NotifyIconW(NIM_MODIFY, &data);
}

void DesktopIntegration::Quit() {
  quitting_ = true;
  ::PostMessageW(window_, WM_CLOSE, 0, 0);
}

std::optional<LRESULT> DesktopIntegration::HandleMessage(HWND hwnd,
                                                         UINT message,
                                                         WPARAM wparam,
                                                         LPARAM lparam) {
  if (message == ActivateMessage()) {
    ShowMainWindow();
    return 0;
  }
  if (message == TaskbarCreatedMessage()) {
    // Explorer restarted: the tray icon is gone and must be added again.
    tray_added_ = false;
    AddTrayIcon();
    return 0;
  }
  switch (message) {
    case kTrayCallbackMessage:
      switch (LOWORD(lparam)) {
        case WM_LBUTTONUP:
        case WM_LBUTTONDBLCLK:
          ShowMainWindow();
          break;
        case WM_RBUTTONUP:
        case WM_CONTEXTMENU:
          ShowTrayMenu();
          break;
      }
      return 0;
    case WM_CLOSE:
      if (!quitting_ && tray_added_ && ReadDword(kCloseToTrayValue, 1) != 0) {
        ::ShowWindow(hwnd, SW_HIDE);
        ShowStillRunningHint();
        return 0;
      }
      return std::nullopt;
  }
  return std::nullopt;
}

void DesktopIntegration::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method = call.method_name();
  if (method == "getSettings") {
    flutter::EncodableMap map;
    map[flutter::EncodableValue("closeToTray")] =
        flutter::EncodableValue(ReadDword(kCloseToTrayValue, 1) != 0);
    result->Success(flutter::EncodableValue(map));
    return;
  }
  if (method == "setCloseToTray") {
    const auto* value = std::get_if<bool>(call.arguments());
    if (!value) {
      result->Error("bad_args", "setCloseToTray needs a bool");
      return;
    }
    WriteDword(kCloseToTrayValue, *value ? 1 : 0);
    result->Success();
    return;
  }
  if (method == "hideWindow") {
    // Without an icon to bring it back, only minimize.
    ::ShowWindow(window_, tray_added_ ? SW_HIDE : SW_MINIMIZE);
    result->Success();
    return;
  }
  if (method == "setTexts") {
    const auto* map = std::get_if<flutter::EncodableMap>(call.arguments());
    if (!map) {
      result->Error("bad_args", "setTexts needs a map");
      return;
    }
    ReadText(*map, "open", &text_open_);
    ReadText(*map, "quit", &text_quit_);
    ReadText(*map, "hiddenTitle", &text_hidden_title_);
    ReadText(*map, "hiddenBody", &text_hidden_body_);
    result->Success();
    return;
  }
  result->NotImplemented();
}
