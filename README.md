# hermanos-loader

GUI loader cho Hermanos Hub / BlockSpin (PVP & FARM) + dumper Luarmor.

## Load trong executor

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Donan123ooo/hermanos-loader/main/loader.lua"))()
```

Không cần chạy script nào khác trước.

## Tính năng

- **SCRIPT KEY** — dán `script_key` (Luarmor key system) vào, tự set `getgenv().script_key`.
- **LOADER URL** — mặc định là loader Luarmor PVP; nút `PVP` / `FARM` đổi URL + `script_mode` tương ứng, hoặc dán link `Loader.lua` GitHub của hub vào.
- **DUMP: ON/OFF** — hook `loadstring` / `load` / `HttpGet` / `request` / `http_request` / `syn.request`; mọi chunk giải mã > 2000 ký tự và mọi HTTP response của Luarmor được ghi ra workspace executor tại `lrm_dump/`:
  - `chunk_XXX_loadstring.lua` — script đã giải mã mà Luarmor đẩy vào `loadstring`
  - `http_XXX_body.txt` — body các response (auth, stage kế tiếp...)
  - `http_trace.log` — trace URL/method
- **LOAD** — fetch URL, `loadstring`, chạy trong `pcall`, lỗi hiện ngay trên thanh status + log.
- Kéo cửa sổ bằng thanh tiêu đề, nút `-` thu gọn, `x` đóng. Mở lại bằng cách chạy lại dòng loadstring ở trên (GUI cũ tự bị hủy).

## Yêu cầu executor

- `Instance.new` / `CoreGui` hoặc `gethui()` (chuẩn).
- Khuyến nghị: `hookfunction`, `writefile`, `readfile`, `isfolder`, `makefolder`, `getgenv` — Xeno, Wave, Delta, Solara bản mới.
- Thiếu `hookfunction` thì loader tự fallback sang gán trực tiếp vào env; với `game.HttpGet` có thể không hook được → log `FAIL_HOOK`.

## Lưu ý

- Luarmor chỉ trả init (`cdn.luarmor.net/v4_init_novendgood.lua`) cho executor có UA trong whitelist (Xeno / `Roblox/WinInet`); executor khác nhận stub kick `"executor is not supported"`.
- GUI key Luarmor của init là cửa sổ riêng của init (không phải ScreenGui) — nếu bấm LOAD mà không thấy gì, xem log trên thanh status.
- Dùng acc phụ / key rẻ khi test: mọi request auth bất thường đều bị Luarmor log theo HWID.
