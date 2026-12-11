-- Machine translated (2026-12-11); corrections welcome: https://github.com/cjber/hud-forever/issues/new?template=translation.yml
---@type string, RFNamespace
local _, ns = ...
if GetLocale() ~= "zhCN" then
	return
end
local L = ns.L

L["%s already does this, so it is off here."] = "%s 已经这样做了，所以此处关闭。" -- mt
L["%s could not start. Reinstall %s to fix this."] = "%s 无法启动。请重新安装 %s 以解决此问题。" -- mt
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] = "%s需要 ForeverCore。请从 CurseForge 安装，或在 CurseForge 应用中为 ForeverCore 选择重新安装。" -- mt
L["%s: %s are out of date. Update them to fix this."] = "%s：%s 已过时。请更新它们以解决此问题。" -- mt
L["%s: %s is out of date. Update it to fix this."] = "%s：%s 已过时。请更新它以解决此问题。" -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] = "%s：ForeverCore 已禁用。请在插件列表中启用它以解决此问题。" -- mt
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] = "%s：已安装的 ForeverCore 是另一个插件（%s）。请将其删除，并从 CurseForge 安装 ForeverCore。" -- mt
L["/hud issue - report a bug or request a feature with a ready-made GitHub issue link"] = "/hud issue - 报告错误或请求功能，并附上已填好的 GitHub issue 链接"
L["/hud report - show a report to copy into a bug report"] = "/hud report - 显示可复制到错误报告中的报告"
L["Dead zone"] = "死区" -- mt
L["Each segment names its attack. Off, with icons and the band label off too, the strip is bars only."] = "每个分段显示其攻击名称。与图标和区段名称一同关闭时，只显示色条。" -- mt
L["Each segment starts with its attack's icon: your weapon for Melee, the spell for the rest."] = "每一段都以该攻击的图标开头：近战显示你的武器，其余显示法术。"
L["HUD Forever"] = "HUD Forever"
L["HUD Forever report"] = "HUD Forever 报告" -- mt
L["In a group, a warning at the top of the screen when your threat on your target passes the tank's, just before it turns on you. Once each time, until you drop back below the tank or change target. To colour nameplates by threat, use the game's own Nameplates options."] = "在队伍中，当你对目标的仇恨超过坦克、目标即将转向你时，在屏幕上方显示警告。每次只提示一次，直到你的仇恨回落到坦克之下或更换目标。要按仇恨为姓名板着色，请使用游戏自带的姓名板选项。" -- mt
L["Melee"] = "近战" -- mt
L["Pull warning"] = "仇恨警告" -- mt
L["Range strip"] = "距离条"
L["Show band label"] = "显示区段名称"
L["Show icons"] = "显示图标"
L["Show segment names"] = "显示分段名称" -- mt
L["Shows which of your attacks reach your target, from melee out to your longest reach, with a dead zone where a minimum range leaves a gap. It shows with any attackable target, below the swing timers when visible or near the lower center of the screen. When the game cannot tell bands apart, the strip lights each one faintly and names none."] = "标明你的哪些攻击能够够到目标，从近战一直到你最远的射程；最小射程留下的空档会显示为死区。只要有可攻击的目标就会显示，无论是否在战斗中，位置在可见的挥击计时器下方，或在屏幕中间偏下的位置。游戏无法区分多个距离区间时，所有可能的区间都会微亮，且不显示区间名称。"
L["Shows your threat on your target as a percentage of what it takes to pull it, on a bar under the range strip. It shows with an attackable target you are on the threat list of, and hides when the client keeps the value secret."] = "以拉走目标所需仇恨的百分比显示你对目标的仇恨，显示在距离条下方的条上。只有在你位于可攻击目标的仇恨列表中时才会显示，客户端保密该数值时会隐藏。" -- mt
L["The band's name in its colour under the strip."] = "区段名称以其颜色显示在距离条下方。"
L["Threat %d%%"] = "仇恨 %d%%" -- mt
L["Threat bar"] = "仇恨条" -- mt
L["Too far"] = "过远" -- mt
L["You are about to pull %s off the tank."] = "你即将从坦克那里拉走%s。" -- mt
L["You are about to pull your target off the tank."] = "你即将从坦克那里拉走你的目标。" -- mt
