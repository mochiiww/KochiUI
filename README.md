# MochiUI

Library UI Roblox (Luau) bergaya dark sidebar hub: tab dengan icon, group collapsible,
toggle / slider / dropdown / input / button, notifikasi, HUD FPS saat di-minimize,
window bisa di-drag dan di-resize.

## Load

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/mochiiww/KochiUI/refs/heads/main/KochiUI.lua"))()
```

## Contoh cepat

```lua
local Window = Library:CreateWindow({
    Title = "Kochi",
    Subtitle = "Nama game",
    OverlayText = "discord.gg/kochihub", -- teks HUD saat minimize
})

local Main = Window:AddTab({ Name = "Home" })          -- icon otomatis dari nama tab
Main:AddSection("Info")
Main:AddLabel("Halo!")
Main:AddButton({ Name = "Tes", Description = "Klik aku", Callback = function()
    Library:Notify({ Title = "Kochi", Content = "Jalan!", Duration = 3 })
end })

local Steal = Window:AddTab({ Name = "Steal" })
local g = Steal:AddGroup({ Name = "Auto Steal", Open = false })
g:AddToggle({ Name = "Enable", Flag = "autosteal", Callback = function(v) print(v) end })
g:AddSlider({ Name = "Delay", Min = 0, Max = 10, Default = 2, Flag = "delay", Callback = function(v) end })

Steal:AddDropdown({ Name = "Mode", Options = { "Fast", "Safe" }, Default = "Fast", Callback = function(v) end })
Steal:AddInput({ Name = "Nama", Placeholder = "ketik...", Callback = function(t) end })
```

## API

**`Library:CreateWindow(opt)`** opsi:
`Title`, `Subtitle`, `Size` (UDim2), `MinSize`/`MaxSize` (Vector2), `Transparency`,
`Background` (image id), `Logo` (asset id, `false` = huruf; default gambar bawaan),
`OverlayText`, `Overlay` (false = matikan HUD), `StartMinimized` (default `true`),
`ToggleKey` (default `RightShift`), `ShowSections` (default `false`), `ShowBadges` (default `false`), `CollapsibleSections` (default `true`: `AddSection` jadi group yang ketutup di awal, isi `false` untuk label biasa),
`FooterName`, `Footer` (teks role), `RoleColor` (Color3), `Lang`, `SearchText`, `Status`.

**Window:** `AddTab`, `Toggle`, `Destroy`, `SetStatus(text)`, `SetOverlay(bool)`, `SetOverlayText(text)`.

**`Window:AddTab({ Name, Icon?, Section? })`**: icon bawaan digambar sendiri (tanpa internet, tanpa glyph font), ada 164 icon.
`Icon` boleh nama icon (`"hand"`), nama lucide (`"swords"`, `"hand-grab"`), asset id, atau dikosongin.
Kalau `Icon` kosong/gak dikenal, icon dipilih otomatis dari **nama tab** (`Steal` -> hand, `Drop & Friend` -> gift,
`Stats` -> chart, `Kaitun` -> bot, `Spider Arms` -> spider, dst). Nama yang bener-bener asing tetap dapat icon (fallback,
usaha gak kembar dalam satu window), jadi tab baru **selalu** punya icon.

Daftar icon: `alert, anchor, apple, arrowdown, arrowleft, arrowright, arrowup, atom, axe, bag, bank, battery, bell, bolt, bomb, book, bookmark, bot, box, brush, bug, bulb, cake, calculator, calendar, camera, car, cart, castle, chart, checkcircle, circle, clock, cloud, code, coffee, coins, compass, cpu, creditcard, crown, cursor, database, diamond, dice, dollar, download, drop, dumbbell, egg, eye, file, filter, fish, flag, flame, flask, flower, folder, gamepad, gauge, gear, ghost, gift, glasses, globe, grid, hammer, hand, hash, headphones, heart, hexagon, hourglass, house, image, inbox, info, key, keyboard, layers, leaf, link, list, lock, magnet, mail, map, maximize, medal, megaphone, message, mic, monitor, moon, mountain, mouse, move, music, navigation, palette, pause, paw, pencil, percent, phone, pickaxe, pin, pizza, plane, play, plus, power, pulse, radar, receipt, refresh, rocket, ruler, save, scissors, search, server, share, shield, ship, shirt, shuffle, signal, skull, sliders, smile, snowflake, sparkle, spider, square, star, sun, sword, tag, target, tent, terminal, thumbsup, ticket, timer, trash, tree, trend, triangle, trophy, umbrella, unlock, upload, user, users, video, volume, wallet, wand, wave, wifi, wrench, xcircle`

`Library:ListIcons()` ngembaliin semua nama icon. Mau nambah icon sendiri:
```lua
local K = Library.IconKit -- Line, Ring, Seg, Fill (grid 16x16)
Library:RegisterIcon("plusbox", function(p, c) K.Seg(p, 8, 3, 8, 13, c, 1.5); K.Seg(p, 3, 8, 13, 8, c, 1.5) end,
    { "kata", "kunci" }, { "alias" })
```

**Elemen (Tab dan Group):**
`AddSection(text)`, `AddLabel(text)`, `AddButton{Name, Description, Callback}`,
`AddToggle{Name, Description, Default, Style="Switch"|"Checkbox", Flag, Callback}`,
`AddSlider{Name, Min, Max, Step, Default, Flag, Callback}`,
`AddInput{Name, Placeholder, Default, Flag, Callback}`,
`AddDropdown{Name, Options, Default, Multi, Flag, Callback}`,
`AddGroup{Name, Icon, Open}` (group menampung elemen yang sama).

**Lainnya:** `Library:Notify({ Title, Content, Duration })`, nilai terakhir tiap elemen ada di
`Library.Flags[Flag]`, font bisa diganti lewat `Library.FontFamily` sebelum `CreateWindow`.

## Catatan
- Butuh executor dengan `loadstring` + `game:HttpGet`. Logo butuh `writefile` + `getcustomasset`
  (kalau tidak ada, otomatis pakai huruf).
- Klik tombol minimize atau tekan `RightShift` untuk menutup menu, klik HUD untuk membuka lagi.
