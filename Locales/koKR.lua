-- Machine translated (2026-12-11); corrections welcome: https://github.com/cjber/hud-forever/issues/new?template=translation.yml
---@type string, RFNamespace
local _, ns = ...
if GetLocale() ~= "koKR" then
	return
end
local L = ns.L

L["%s already does this, so it is off here."] = "%s에서 이미 이 기능을 하므로 여기서는 꺼져 있습니다." -- mt
L["%s could not start. Reinstall %s to fix this."] = "%s을(를) 시작할 수 없습니다. 문제를 해결하려면 %s을(를) 다시 설치하세요." -- mt
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] = "%s에는 ForeverCore가 필요합니다. CurseForge에서 설치하거나 CurseForge 앱에서 ForeverCore의 재설치를 선택하세요." -- mt
L["%s: %s are out of date. Update them to fix this."] = "%s: %s 버전이 오래되었습니다. 문제를 해결하려면 모두 업데이트하세요." -- mt
L["%s: %s is out of date. Update it to fix this."] = "%s: %s 버전이 오래되었습니다. 문제를 해결하려면 업데이트하세요." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] = "%s: ForeverCore가 비활성화되어 있습니다. 애드온 목록에서 활성화하여 해결하세요." -- mt
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] = "%s: 설치된 ForeverCore는 다른 애드온(%s)입니다. 삭제한 뒤 CurseForge에서 ForeverCore를 설치하세요." -- mt
L["/hud issue - report a bug or request a feature with a ready-made GitHub issue link"] = "/hud issue - 미리 채워진 GitHub 이슈 링크로 버그를 신고하거나 기능을 요청합니다"
L["/hud report - show a report to copy into a bug report"] = "/hud report - 버그 신고에 붙여 넣을 보고서를 표시합니다"
L["Dead zone"] = "사각지대" -- mt
L["Each segment names its attack. Off, with icons and the band label off too, the strip is bars only."] = "각 구간에 공격 이름을 표시합니다. 아이콘과 구간 이름도 끄면 막대만 표시됩니다." -- mt
L["Each segment starts with its attack's icon: your weapon for Melee, the spell for the rest."] = "각 구간은 해당 공격의 아이콘으로 시작합니다. 근접은 무기, 나머지는 주문입니다."
L["HUD Forever"] = "HUD Forever"
L["HUD Forever report"] = "HUD Forever 보고서" -- mt
L["In a group, a warning at the top of the screen when your threat on your target passes the tank's, just before it turns on you. Once each time, until you drop back below the tank or change target. To colour nameplates by threat, use the game's own Nameplates options."] = "파티 중일 때 대상에 대한 내 위협 수준이 탱커를 넘어서면, 대상이 나에게 돌아서기 직전에 화면 위쪽에 경고합니다. 탱커 아래로 다시 내려가거나 대상을 바꿀 때까지 한 번만 알립니다. 위협 수준에 따라 이름표 색을 바꾸려면 게임의 이름표 설정을 사용하세요." -- mt
L["Melee"] = "근접" -- mt
L["Pull warning"] = "어그로 경고" -- mt
L["Range strip"] = "사거리 표시줄"
L["Show band label"] = "구간 이름 표시"
L["Show icons"] = "아이콘 표시"
L["Show segment names"] = "구간 공격 이름 표시" -- mt
L["Shows which of your attacks reach your target, from melee out to your longest reach, with a dead zone where a minimum range leaves a gap. It shows with any attackable target, below the swing timers when visible or near the lower center of the screen. When the game cannot tell bands apart, the strip lights each one faintly and names none."] = "근접 공격부터 가장 긴 사거리까지 어떤 공격이 대상을 사거리 안에 두는지 알려 주며, 최소 사거리 때문에 생기는 빈 구간은 사각지대로 표시합니다. 공격할 수 있는 대상이 있으면 전투 중이든 아니든, 표시 중인 공격 타이머 아래나 화면 중앙 하단에 나타납니다. 게임이 사거리 구간을 구분할 수 없으면 가능한 구간이 모두 희미하게 빛나고 이름은 표시되지 않습니다."
L["Shows your threat on your target as a percentage of what it takes to pull it, on a bar under the range strip. It shows with an attackable target you are on the threat list of, and hides when the client keeps the value secret."] = "대상에 대한 내 위협 수준을 끌어오는 데 필요한 양의 백분율로 표시하며, 사거리 표시줄 아래 막대로 보여줍니다. 공격 가능한 대상의 위협 목록에 있을 때 표시되고, 클라이언트가 값을 비밀로 유지하면 숨깁니다." -- mt
L["The band's name in its colour under the strip."] = "구간의 이름을 해당 색으로 표시줄 아래에 표시합니다."
L["Threat %d%%"] = "위협 %d%%" -- mt
L["Threat bar"] = "위협 막대" -- mt
L["Too far"] = "사거리 밖" -- mt
L["You are about to pull %s off the tank."] = "곧 탱커에게서 %s의 위협을 가져옵니다." -- mt
L["You are about to pull your target off the tank."] = "곧 탱커에게서 대상의 위협을 가져옵니다." -- mt
