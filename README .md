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
`ToggleKey` (default `RightShift`), `ShowSections` (default `false`), `ShowBadges` (default `false`),
`FooterName`, `Footer` (teks role), `RoleColor` (Color3), `Lang`, `SearchText`, `Status`.

**Window:** `AddTab`, `Toggle`, `Destroy`, `SetStatus(text)`, `SetOverlay(bool)`, `SetOverlayText(text)`.

**`Window:AddTab({ Name, Icon?, Section? })`**: icon bawaan: `house`, `hand`, `coins`, `trend`,
`search`, `message`, `gear`, `crown`, `list`. Kalau `Icon` kosong, icon dipilih dari nama tab.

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
