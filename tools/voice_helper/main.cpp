// MAZINDI voice helper: speaks lines with the voices installed in Windows, in a program of its own, so that a fault in a voice never ends the game.
// It reads lines from the game: "S<tab>voice<tab>volume 0-100<tab>pitch 0.5-2<tab>pace 0.5-2<tab>text" speaks, "X" stops. First it lists the voices and says READY.
// It opens no window, no file and no connection, and ends when the game ends.
#define _WIN32_DCOM
#include <windows.h>
#include <initguid.h>
#include <sapi.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>
static HANDLE in, out;
static void say(const std::string &t) { DWORD n; std::string q = t + "\n"; WriteFile(out, q.data(), (DWORD)q.size(), &n, nullptr); }
static std::string utf8(const wchar_t *w) { if (!w) return ""; int n = WideCharToMultiByte(CP_UTF8, 0, w, -1, nullptr, 0, nullptr, nullptr); std::string s(n > 0 ? n - 1 : 0, 0); if (n > 1) WideCharToMultiByte(CP_UTF8, 0, w, -1, &s[0], n, nullptr, nullptr); return s; }
static std::wstring wide(const std::string &s) { int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), nullptr, 0); std::wstring w(n, 0); if (n) MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), &w[0], n); return w; }
static std::wstring safe(const std::wstring &t) { std::wstring o; for (wchar_t c : t) { if (c == L'<') o += L"&lt;"; else if (c == L'>') o += L"&gt;"; else if (c == L'&') o += L"&amp;"; else if (c >= 32) o += c; } return o; }
static int keep(double v) { return v < -10 ? -10 : v > 10 ? 10 : (int)std::lround(v); }
static std::vector<ISpObjectToken *> voices;
static void list(const wchar_t *where) {
	ISpObjectTokenCategory *c = nullptr; if (FAILED(CoCreateInstance(CLSID_SpObjectTokenCategory, nullptr, CLSCTX_ALL, IID_ISpObjectTokenCategory, (void **)&c)) || !c) return;
	IEnumSpObjectTokens *e = nullptr;
	if (SUCCEEDED(c->SetId(where, FALSE)) && SUCCEEDED(c->EnumTokens(nullptr, nullptr, &e)) && e) {
		ISpObjectToken *t = nullptr; while (e->Next(1, &t, nullptr) == S_OK && t) {
			LPWSTR n = nullptr, l = nullptr; ISpDataKey *a = nullptr; t->GetStringValue(nullptr, &n); if (SUCCEEDED(t->OpenKey(L"Attributes", &a)) && a) { a->GetStringValue(L"Language", &l); a->Release(); }
			wchar_t loc[LOCALE_NAME_MAX_LENGTH] = L""; if (l) LCIDToLocaleName(MAKELCID((LANGID)wcstol(l, nullptr, 16), SORT_DEFAULT), loc, LOCALE_NAME_MAX_LENGTH, 0);
			say("V\t" + std::to_string(voices.size()) + "\t" + utf8(n) + "\t" + utf8(loc)); voices.push_back(t); if (n) CoTaskMemFree(n); if (l) CoTaskMemFree(l); t = nullptr; }
		e->Release(); }
	c->Release(); }
int WINAPI WinMain(HINSTANCE, HINSTANCE, LPSTR, int) {
	in = GetStdHandle(STD_INPUT_HANDLE); out = GetStdHandle(STD_OUTPUT_HANDLE); SetErrorMode(SEM_FAILCRITICALERRORS | SEM_NOGPFAULTERRORBOX);
	if (FAILED(CoInitializeEx(nullptr, COINIT_MULTITHREADED))) { say("READY"); return 1; }
	ISpVoice *v = nullptr; if (FAILED(CoCreateInstance(CLSID_SpVoice, nullptr, CLSCTX_ALL, IID_ISpVoice, (void **)&v)) || !v) { say("READY"); return 1; }
	list(L"HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Speech_OneCore\\Voices"); list(SPCAT_VOICES); say("READY");
	std::string buf; char b[4096]; DWORD n = 0;
	while (ReadFile(in, b, sizeof b, &n, nullptr) && n > 0) {
		buf.append(b, n); if (buf.size() > 100000) buf.clear(); size_t p;
		while ((p = buf.find('\n')) != std::string::npos) {
			std::string l = buf.substr(0, p); buf.erase(0, p + 1); if (!l.empty() && l.back() == '\r') l.pop_back();
			if (l == "X") { v->Speak(nullptr, SPF_ASYNC | SPF_PURGEBEFORESPEAK, nullptr); continue; }
			if (l.compare(0, 2, "S\t")) continue;
			std::string f[5]; size_t at = 2; bool ok = true; for (int i = 0; i < 4; i++) { size_t q = l.find('\t', at); if (q == std::string::npos) { ok = false; break; } f[i] = l.substr(at, q - at); at = q + 1; } if (!ok) continue;
			f[4] = l.substr(at); size_t id = (size_t)atoi(f[0].c_str()); if (id >= voices.size() || f[4].empty()) continue;
			v->Speak(nullptr, SPF_ASYNC | SPF_PURGEBEFORESPEAK, nullptr); if (FAILED(v->SetVoice(voices[id]))) continue;
			double pitch = atof(f[2].c_str()), pace = atof(f[3].c_str()); v->SetVolume((USHORT)(atoi(f[1].c_str()) < 0 ? 0 : atoi(f[1].c_str()) > 100 ? 100 : atoi(f[1].c_str()))); v->SetRate(keep(pace > 0 ? 10.0 * std::log(pace) / std::log(3.0) : 0));
			std::wstring x = L"<pitch absmiddle=\"" + std::to_wstring(keep(pitch > 0 ? 24.0 * std::log2(pitch) : 0)) + L"\">" + safe(wide(f[4])) + L"</pitch>"; v->Speak(x.c_str(), SPF_ASYNC | SPF_IS_XML, nullptr);
		} }
	v->Speak(nullptr, SPF_ASYNC | SPF_PURGEBEFORESPEAK, nullptr); ExitProcess(0); }
