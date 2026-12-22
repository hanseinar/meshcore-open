#ifndef RUNNER_DESKTOP_INTEGRATION_H_
#define RUNNER_DESKTOP_INTEGRATION_H_

// LA8DKA fork: Windows desktop integration for MeshCore Open LA8DKA.
//
// - an icon in the notification area (tray) with Open and Quit;
// - closing the window hides it to the tray when "Keep running in the
//   notification area" is on (the default), so the radio stays connected;
// - a second launch brings this window forward (see main.cpp).
//
// Settings that are needed before Dart starts live in the registry under
// HKCU\Software\LA8DKA\MeshCore Open LA8DKA. Dart talks to this class over
// the method channel "no.la8dka/desktop".

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>
#include <optional>
#include <string>

class DesktopIntegration {
 public:
  DesktopIntegration(HWND window, flutter::BinaryMessenger* messenger);
  ~DesktopIntegration();

  DesktopIntegration(const DesktopIntegration&) = delete;
  DesktopIntegration& operator=(const DesktopIntegration&) = delete;

  // Handles the messages this class owns. A value means: return it from the
  // window procedure without further processing.
  std::optional<LRESULT> HandleMessage(HWND hwnd, UINT message, WPARAM wparam,
                                       LPARAM lparam);

  // Broadcast by a second launch to bring the running instance forward.
  static UINT ActivateMessage();

  // Whether the tray icon is there to bring a hidden window back.
  bool has_tray_icon() const { return tray_added_; }

  // Shows, restores and focuses the window.
  void ShowMainWindow();

 private:
  void AddTrayIcon();
  void RemoveTrayIcon();
  void ShowTrayMenu();
  void ShowStillRunningHint();
  void Quit();
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  HWND window_;
  HICON icon_ = nullptr;
  bool tray_added_ = false;
  bool quitting_ = false;
  bool hint_shown_ = false;
  std::wstring text_open_ = L"Open";
  std::wstring text_quit_ = L"Quit";
  std::wstring text_tooltip_ = L"MeshCore Open LA8DKA";
  std::wstring text_hidden_title_ = L"MeshCore Open LA8DKA is still running";
  std::wstring text_hidden_body_ =
      L"It stays connected in the notification area. Right-click the icon "
      L"to quit.";
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
};

#endif  // RUNNER_DESKTOP_INTEGRATION_H_
