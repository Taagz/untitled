--[[
	Fonum Lib
	UI Library em um único arquivo. Retorna a tabela "Fonum".

	local Fonum = loadstring(game:HttpGet("SEU_LINK_RAW"))()
	local Window = Fonum:CreateWindow({ Title = "Fonum Lib" })
	local Tab = Window:CreateTab("Principal")
	Tab:CreateButton({ Name = "Oi", Callback = function() Window:Notify("Fonum", "Oi!") end })

	Atalho para esconder/mostrar: RightControl
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

local Fonum = {}
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab

local FOLDER = "FonumLib"
local META = FOLDER .. "/_meta.json"
local MAX_FONTS, MAX_LANGS = 17, 20

---------------------------------------------------------------- Fontes (17)
local FONTS = {
	"GothamMedium", "Gotham", "GothamBold", "Code", "RobotoMono", "Roboto", "Ubuntu",
	"SourceSans", "Nunito", "Oswald", "Michroma", "Arcade", "SciFi", "Fantasy",
	"Cartoon", "JosefinSans", "FredokaOne",
}
assert(#FONTS <= MAX_FONTS)

---------------------------------------------------------------- Cores
local BG_COLORS = {
	{ "Grafite", "3A3D46" }, { "Preto", "18181B" }, { "Laranja escuro", "3B2414" },
	{ "Azul noite", "1E2638" }, { "Vinho", "33181F" }, { "Verde escuro", "16291F" },
}
local TEXT_COLORS = {
	{ "Branco", "FFFFFF" }, { "Creme", "FFF1DC" }, { "Laranja claro", "FFC48A" },
	{ "Amarelo", "FFE66D" }, { "Ciano", "9BF6FF" }, { "Cinza", "C9CBD1" },
}
local ACCENTS = {
	{ "Laranja", "FF8A1F" }, { "Tangerina", "FF6B00" }, { "Ambar", "FFB000" },
	{ "Vermelho", "F0443E" }, { "Roxo", "9B5CFF" }, { "Azul", "2F8CFF" },
}

local function namesOf(list)
	local out = {}
	for _, item in ipairs(list) do table.insert(out, item[1]) end
	return out
end

local function hexOf(list, name)
	for _, item in ipairs(list) do
		if item[1] == name then return Color3.fromHex(item[2]) end
	end
	return Color3.fromHex(list[1][2])
end

---------------------------------------------------------------- Idiomas
-- A chave é o texto em português. Ordem das colunas igual a LANGS (sem o português).
local LANGS = { "Português", "English", "Español", "Français", "Deutsch", "Italiano", "Indonesia", "Türkçe" }
local ROWS = {
	["Cor de fundo"] = { "Background color", "Color de fondo", "Couleur de fond", "Hintergrundfarbe", "Colore di sfondo", "Warna latar", "Arka plan rengi" },
	["Cor das letras"] = { "Text color", "Color del texto", "Couleur du texte", "Textfarbe", "Colore del testo", "Warna teks", "Yazı rengi" },
	["Cor do tema"] = { "Theme color", "Color del tema", "Couleur du thème", "Themenfarbe", "Colore del tema", "Warna tema", "Tema rengi" },
	["Fonte"] = { "Font", "Fuente", "Police", "Schriftart", "Carattere", "Font", "Yazı tipi" },
	["Idioma"] = { "Language", "Idioma", "Langue", "Sprache", "Lingua", "Bahasa", "Dil" },
	["Notificação"] = { "Notifications", "Notificaciones", "Notifications", "Benachrichtigungen", "Notifiche", "Notifikasi", "Bildirimler" },
	["Tempo de notificação"] = { "Notification time", "Duración del aviso", "Durée de notification", "Anzeigedauer", "Durata notifica", "Durasi notifikasi", "Bildirim süresi" },
	["Animação da notificação"] = { "Notification animation", "Animación del aviso", "Animation de notification", "Benachrichtigungsanimation", "Animazione notifica", "Animasi notifikasi", "Bildirim animasyonu" },
	["Efeitos da UI"] = { "UI effects", "Efectos de UI", "Effets d'interface", "UI-Effekte", "Effetti UI", "Efek UI", "Arayüz efektleri" },
	["Animações da UI"] = { "UI animations", "Animaciones de UI", "Animations d'interface", "UI-Animationen", "Animazioni UI", "Animasi UI", "Arayüz animasyonları" },
	["Nome do config"] = { "Config name", "Nombre del config", "Nom de la config", "Konfigname", "Nome config", "Nama config", "Ayar adı" },
	["Formato"] = { "Format", "Formato", "Format", "Format", "Formato", "Format", "Biçim" },
	["Criar config"] = { "Create config", "Crear config", "Créer la config", "Konfig erstellen", "Crea config", "Buat config", "Ayar oluştur" },
	["Configs salvos"] = { "Saved configs", "Configs guardados", "Configs enregistrées", "Gespeicherte Konfigs", "Config salvate", "Config tersimpan", "Kayıtlı ayarlar" },
	["Deletar config"] = { "Delete config", "Borrar config", "Supprimer la config", "Konfig löschen", "Elimina config", "Hapus config", "Ayarı sil" },
	["Atualizar config"] = { "Reload config", "Recargar config", "Recharger la config", "Konfig neu laden", "Ricarica config", "Muat ulang config", "Ayarı yenile" },
	["Salvar automático"] = { "Auto save", "Guardado automático", "Sauvegarde auto", "Automatisch speichern", "Salvataggio automatico", "Simpan otomatis", "Otomatik kaydet" },
	["Jogadores no servidor"] = { "Players in server", "Jugadores en el servidor", "Joueurs sur le serveur", "Spieler auf dem Server", "Giocatori nel server", "Pemain di server", "Sunucudaki oyuncular" },
	["Entrar no JobID"] = { "Join JobID", "Entrar al JobID", "Rejoindre le JobID", "JobID beitreten", "Entra nel JobID", "Gabung JobID", "JobID'ye katıl" },
	["Entrar no ID do jogo"] = { "Join game ID", "Entrar al ID del juego", "Rejoindre l'ID du jeu", "Spiel-ID beitreten", "Entra nell'ID gioco", "Gabung ID game", "Oyun ID'sine katıl" },
	["Entrar"] = { "Join", "Entrar", "Rejoindre", "Beitreten", "Entra", "Gabung", "Katıl" },
	["Destruir UI"] = { "Unload UI", "Cerrar UI", "Fermer l'interface", "UI entfernen", "Chiudi UI", "Tutup UI", "Arayüzü kaldır" },
	["Copiar"] = { "Copy", "Copiar", "Copier", "Kopieren", "Copia", "Salin", "Kopyala" },
	["Copiado"] = { "Copied", "Copiado", "Copié", "Kopiert", "Copiato", "Disalin", "Kopyalandı" },
	["Pronto"] = { "Done", "Listo", "Terminé", "Fertig", "Fatto", "Selesai", "Tamam" },
	["Erro"] = { "Error", "Error", "Erreur", "Fehler", "Errore", "Galat", "Hata" },
	["Sem funções de arquivo"] = { "File functions unavailable", "Sin funciones de archivo", "Fonctions de fichier absentes", "Dateifunktionen fehlen", "Funzioni file assenti", "Fungsi file tidak ada", "Dosya işlevleri yok" },
	["Nome inválido"] = { "Invalid name", "Nombre no válido", "Nom invalide", "Ungültiger Name", "Nome non valido", "Nama tidak valid", "Geçersiz ad" },
	["Esse config já existe"] = { "Config already exists", "El config ya existe", "La config existe déjà", "Konfig existiert bereits", "La config esiste già", "Config sudah ada", "Ayar zaten var" },
	["Nenhum config selecionado"] = { "No config selected", "Ningún config elegido", "Aucune config choisie", "Keine Konfig gewählt", "Nessuna config scelta", "Belum pilih config", "Ayar seçilmedi" },
	["ID inválido"] = { "Invalid ID", "ID no válido", "ID invalide", "Ungültige ID", "ID non valido", "ID tidak valid", "Geçersiz ID" },
}

local TRANSLATIONS = {}
for i = 2, #LANGS do
	local dict = {}
	for key, row in pairs(ROWS) do dict[key] = row[i - 1] end
	TRANSLATIONS[LANGS[i]] = dict
end

-- Adiciona um idioma: Fonum:AddLanguage("Polski", { ["Fonte"] = "Czcionka" })
function Fonum:AddLanguage(name, dict)
	if not TRANSLATIONS[name] and name ~= LANGS[1] then
		if #LANGS >= MAX_LANGS then return false end
		table.insert(LANGS, name)
	end
	TRANSLATIONS[name] = dict
	return true
end

---------------------------------------------------------------- Utilidades
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

-- UIShadow pode não existir em clientes antigos, por isso o pcall
local function shadow(parent, blur, transparency)
	local ok, s = pcall(Instance.new, "UIShadow")
	if not ok then return nil end
	pcall(function() s.BlurRadius = UDim.new(0, blur) end)
	pcall(function() s.Transparency = transparency end)
	pcall(function() s.Offset = UDim2.fromOffset(0, 4) end)
	s.Parent = parent
	return s
end

local hasFiles = typeof(writefile) == "function" and typeof(readfile) == "function"
	and typeof(isfile) == "function"

local function ensureFolder()
	if typeof(makefolder) == "function" and typeof(isfolder) == "function" and not isfolder(FOLDER) then
		makefolder(FOLDER)
	end
end

local function guiParent()
	if typeof(gethui) == "function" then return gethui() end
	local ok, core = pcall(function()
		local c = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = c
		probe:Destroy()
		return c
	end)
	if ok then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

---------------------------------------------------------------- Base da janela
function Window:_connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(self.Connections, c)
	return c
end

function Window:_tween(inst, time, props, style)
	if not self.Settings.Animated then
		for k, v in pairs(props) do inst[k] = v end
		return
	end
	TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

function Window:T(key)
	local dict = TRANSLATIONS[self.Settings.Language]
	return dict and dict[key] or key
end

-- Registra cor, texto e fonte para atualizar ao vivo
function Window:_paint(inst, prop, role)
	table.insert(self.Painted, { inst, prop, role })
	inst[prop] = self.Colors[role]
end

function Window:_label(inst, key)
	table.insert(self.Labels, { inst, key })
	inst.Text = self:T(key)
end

function Window:_text(parent, key, props, class)
	local t = make(class or "TextLabel", {
		BackgroundTransparency = 1,
		TextSize = 14,
		Font = Enum.Font[self.Settings.Font],
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
	for k, v in pairs(props or {}) do t[k] = v end
	table.insert(self.Texts, t)
	self:_paint(t, "TextColor3", "Text")
	if key then self:_label(t, key) end
	return t
end

function Window:_refresh()
	local s = self.Settings
	self.Colors.Bg = hexOf(BG_COLORS, s.Background)
	self.Colors.Text = hexOf(TEXT_COLORS, s.TextColor)
	self.Colors.Accent = hexOf(ACCENTS, s.Accent)
	for _, p in ipairs(self.Painted) do p[1][p[2]] = self.Colors[p[3]] end
	for _, t in ipairs(self.Texts) do t.Font = Enum.Font[s.Font] end
	for _, l in ipairs(self.Labels) do l[1].Text = self:T(l[2]) end
	for _, fn in ipairs(self.Refreshers) do fn() end
	self:_effects()
end

function Window:_effects()
	local on = self.Settings.Effects
	for _, s in ipairs(self.Shadows) do pcall(function() s.Enabled = on end) end
	self:_tween(self.Blur, 0.3, { Size = (on and self.Visible) and 8 or 0 })
end

-- Efeito de brilho no mouse e de "apertar" no clique
function Window:_hover(button)
	local stroke = make("UIStroke", { Thickness = 1.5, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
	self:_paint(stroke, "Color", "Accent")
	local scale = make("UIScale", {}, button)
	self:_connect(button.MouseEnter, function()
		if self.Settings.Effects then self:_tween(stroke, 0.15, { Transparency = 0 }) end
	end)
	self:_connect(button.MouseLeave, function()
		self:_tween(stroke, 0.15, { Transparency = 1 })
		self:_tween(scale, 0.1, { Scale = 1 })
	end)
	self:_connect(button.MouseButton1Down, function()
		if self.Settings.Effects then self:_tween(scale, 0.08, { Scale = 0.97 }) end
	end)
	self:_connect(button.MouseButton1Up, function() self:_tween(scale, 0.1, { Scale = 1 }) end)
end

---------------------------------------------------------------- Configs
function Window:_snapshot()
	local settings, flags = table.clone(self.Settings), table.clone(self.Saved)
	settings.AutoSave, settings.Selected = nil, nil -- ficam fora do config
	for k, v in pairs(self.Flags) do flags[k] = v end
	return { Settings = settings, Flags = flags }
end

function Window:_path(name)
	return FOLDER .. "/" .. name
end

function Window:_write(name)
	if not hasFiles then return false end
	local ok = pcall(function()
		ensureFolder()
		local json = HttpService:JSONEncode(self:_snapshot())
		if name:sub(-4) == ".lua" then json = "return [==[" .. json .. "]==]" end
		writefile(self:_path(name), json)
	end)
	return ok
end

-- O .lua salvo é só texto: ele é lido como JSON, nunca executado
function Window:_read(name)
	if not hasFiles then return nil end
	local ok, data = pcall(function()
		local raw = readfile(self:_path(name))
		raw = raw:match("^return %[==%[(.*)%]==%]%s*$") or raw
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(data) == "table" then return data end
	return nil
end

function Window:_saveMeta()
	if not hasFiles then return end
	pcall(function()
		ensureFolder()
		writefile(META, HttpService:JSONEncode({ Current = self.Current, AutoSave = self.AutoSave }))
	end)
end

function Window:_changed()
	if self.Loading or not self.AutoSave then return end
	self:_write(self.Current)
end

function Window:LoadConfig(name)
	local data = self:_read(name)
	if not data then return false end
	self.Loading = true
	self.Current = name
	for k, v in pairs(data.Settings or {}) do
		if self.Controls["_" .. k] then self.Controls["_" .. k].Set(v) end
	end
	for flag, v in pairs(data.Flags or {}) do
		self.Saved[flag] = v
		if self.Controls[flag] then self.Controls[flag].Set(v) end
	end
	self.Loading = false
	self:_saveMeta()
	return true
end

function Window:ListConfigs()
	local out = {}
	if typeof(listfiles) ~= "function" then return out end
	pcall(function()
		ensureFolder()
		for _, path in ipairs(listfiles(FOLDER)) do
			local name = path:match("([^/\\]+)$")
			if name and name ~= "_meta.json" and (name:match("%.txt$") or name:match("%.lua$")) then
				table.insert(out, name)
			end
		end
	end)
	table.sort(out)
	return out
end

---------------------------------------------------------------- Notificações
function Window:Notify(title, message, duration)
	if not self.Settings.Notifications or self.Destroyed then return end
	duration = duration or self.Settings.NotifyTime
	local mode = self.Settings.NotifyMode

	local holder = make("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1 }, self.Toasts)
	local card = make("Frame", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(1.2, 0), BorderSizePixel = 0 }, holder)
	corner(card, 8)
	local stroke = make("UIStroke", { Thickness = mode == "Super" and 2.5 or 1 }, card)
	local scale = make("UIScale", { Scale = mode == "Super" and 0.6 or 1 }, card)
	local head = make("TextLabel", {
		Text = tostring(title), Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 18),
		BackgroundTransparency = 1, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font[self.Settings.Font],
	}, card)
	local body = make("TextLabel", {
		Text = tostring(message), Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 26),
		BackgroundTransparency = 1, TextSize = 13, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font[self.Settings.Font],
	}, card)
	local bar = make("Frame", { Position = UDim2.new(0, 8, 1, -4), Size = UDim2.new(1, -16, 0, 2), BorderSizePixel = 0 }, card)
	card.BackgroundColor3 = self.Colors.Bg
	stroke.Color = self.Colors.Accent
	head.TextColor3 = self.Colors.Accent
	body.TextColor3 = self.Colors.Text
	bar.BackgroundColor3 = self.Colors.Accent

	local style = mode == "Medium" and Enum.EasingStyle.Quart
		or mode == "Hard" and Enum.EasingStyle.Back
		or Enum.EasingStyle.Elastic
	local enter = mode == "Medium" and 0.3 or mode == "Hard" and 0.45 or 0.8
	self:_tween(card, enter, { Position = UDim2.fromScale(0, 0) }, style)
	self:_tween(scale, enter, { Scale = 1 }, style)
	self:_tween(bar, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

	task.delay(duration, function()
		if not holder.Parent then return end
		self:_tween(card, 0.25, { Position = UDim2.fromScale(1.2, 0) })
		task.delay(0.3, function() holder:Destroy() end)
	end)
end

---------------------------------------------------------------- Componentes
function Tab:_row(height)
	local row = make("Frame", {
		Size = UDim2.new(1, -4, 0, height or 38), BackgroundTransparency = 0.9,
		BorderSizePixel = 0, LayoutOrder = #self.Page:GetChildren(),
	}, self.Page)
	self.Window:_paint(row, "BackgroundColor3", "Text")
	corner(row)
	return row
end

function Tab:_name(row, key, width)
	return self.Window:_text(row, key, {
		Position = UDim2.fromOffset(12, 0), Size = UDim2.new(width or 0.5, -12, 0, 38),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

-- Guarda o valor, aplica o salvo e dispara o AutoSave
function Window:_register(flag, default, apply, callback, isSetting)
	local store = isSetting and self.Settings or self.Flags
	local key = isSetting and flag:sub(2) or flag
	local control = {}
	function control.Set(value)
		if type(value) ~= type(default) then return end
		store[key] = value
		apply(value)
		if callback then task.spawn(callback, value) end
		self:_changed()
	end
	function control.Get() return store[key] end
	self.Controls[flag] = control
	store[key] = default
	apply(default)
	if not isSetting and self.Saved[flag] ~= nil then
		local wasLoading = self.Loading
		self.Loading = true
		control.Set(self.Saved[flag])
		self.Loading = wasLoading
	end
	return control
end

function Tab:CreateButton(opts)
	local window = self.Window
	local row = self:_row()
	local button = window:_text(row, opts.Name or "Button", {
		Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false,
	}, "TextButton")
	corner(button)
	window:_hover(button)
	window:_connect(button.MouseButton1Click, function()
		if opts.Callback then task.spawn(opts.Callback) end
	end)
	return button
end

function Tab:CreateLabel(text)
	local row = self:_row()
	local label = self:_name(row, text, 1)
	return { Set = function(_, value) label.Text = tostring(value) end }
end

-- Linha de informação com botão de copiar
function Tab:CreateInfo(name, value)
	local window = self.Window
	local row = self:_row()
	self:_name(row, name, 0.35)
	local label = window:_text(row, nil, {
		Position = UDim2.fromScale(0.35, 0), Size = UDim2.new(0.65, -84, 1, 0),
		Text = tostring(value), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 13,
	})
	local copy = window:_text(row, "Copiar", {
		Position = UDim2.new(1, -76, 0, 6), Size = UDim2.fromOffset(70, 26),
		BackgroundTransparency = 0.2, TextSize = 12, AutoButtonColor = false,
	}, "TextButton")
	window:_paint(copy, "BackgroundColor3", "Accent")
	corner(copy, 6)
	window:_hover(copy)
	window:_connect(copy.MouseButton1Click, function()
		if typeof(setclipboard) == "function" then
			setclipboard(label.Text)
			window:Notify(window:T("Copiado"), label.Text)
		end
	end)
	return { Set = function(_, v) label.Text = tostring(v) end }
end

function Tab:CreateToggle(opts)
	local window = self.Window
	local row = self:_row()
	self:_name(row, opts.Name or "Toggle", 0.75)
	local track = make("TextButton", {
		Text = "", AutoButtonColor = false, BorderSizePixel = 0,
		Position = UDim2.new(1, -56, 0.5, -11), Size = UDim2.fromOffset(44, 22),
	}, row)
	corner(track, 11)
	local knob = make("Frame", { Size = UDim2.fromOffset(18, 18), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1) }, track)
	corner(knob, 9)
	local value = false
	local function draw()
		track.BackgroundColor3 = value and window.Colors.Accent or Color3.fromRGB(95, 97, 105)
		window:_tween(knob, 0.18, { Position = UDim2.fromOffset(value and 24 or 2, 2) })
	end
	table.insert(window.Refreshers, draw)
	local control = window:_register(opts.Flag or opts.Name, opts.Default == true, function(v)
		value = v
		draw()
	end, opts.Callback, opts.IsSetting)
	window:_connect(track.MouseButton1Click, function() control.Set(not value) end)
	return control
end

function Tab:CreateSlider(opts)
	local window = self.Window
	local min, max, step = opts.Min or 0, opts.Max or 100, opts.Step or 1
	local row = self:_row(52)
	self:_name(row, opts.Name or "Slider", 0.7).Size = UDim2.new(0.7, -12, 0, 32)
	local number = window:_text(row, nil, {
		Position = UDim2.new(0.7, 0, 0, 0), Size = UDim2.new(0.3, -12, 0, 32),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local bar = make("TextButton", {
		Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(95, 97, 105),
		Position = UDim2.new(0, 12, 1, -16), Size = UDim2.new(1, -24, 0, 6),
	}, row)
	corner(bar, 3)
	local fill = make("Frame", { BorderSizePixel = 0 }, bar)
	window:_paint(fill, "BackgroundColor3", "Accent")
	corner(fill, 3)
	local control = window:_register(opts.Flag or opts.Name, math.clamp(opts.Default or min, min, max), function(v)
		number.Text = tostring(v)
		fill.Size = UDim2.fromScale(math.clamp((v - min) / math.max(max - min, 1e-6), 0, 1), 1)
	end, opts.Callback, opts.IsSetting)
	local dragging = false
	local function update(x)
		local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = math.clamp(min + math.floor(alpha * (max - min) / step + 0.5) * step, min, max)
		if v ~= control.Get() then control.Set(v) end
	end
	window:_connect(bar.InputBegan, function(input)
		if isPress(input) then
			dragging = true
			update(input.Position.X)
		end
	end)
	window:_connect(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then update(input.Position.X) end
	end)
	window:_connect(UserInputService.InputEnded, function(input)
		if isPress(input) then dragging = false end
	end)
	return control
end

function Tab:CreateDropdown(opts)
	local window = self.Window
	local options = opts.Options or {}
	local row = self:_row()
	row.ClipsDescendants = true
	self:_name(row, opts.Name or "Dropdown", 0.45)
	local head = window:_text(row, nil, {
		Position = UDim2.new(0.45, 0, 0, 5), Size = UDim2.new(0.55, -8, 0, 28),
		BackgroundTransparency = 0.6, BackgroundColor3 = Color3.new(0, 0, 0),
		AutoButtonColor = false, Text = "", TextSize = 13,
	}, "TextButton")
	corner(head, 6)
	window:_hover(head)
	local list = make("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 40), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, row)
	make("UIListLayout", { Padding = UDim.new(0, 3) }, list)

	local open, current = false, nil
	local function setOpen(state)
		open = state
		list.Visible = state
		local height = math.min(#options * 27, 135)
		list.Size = UDim2.new(1, -16, 0, height)
		window:_tween(row, 0.2, { Size = UDim2.new(1, -4, 0, state and 46 + height or 38) })
	end

	local default = opts.Default or options[1] or ""
	local control = window:_register(opts.Flag or opts.Name, default, function(v)
		current = v
		head.Text = v == "" and "-" or v
	end, opts.Callback, opts.IsSetting)

	local items = {}
	function control.Refresh(newOptions)
		options = newOptions
		for _, item in ipairs(items) do
			local index = table.find(window.Texts, item)
			if index then table.remove(window.Texts, index) end
			for i = #window.Painted, 1, -1 do
				if window.Painted[i][1] == item then table.remove(window.Painted, i) end
			end
			item:Destroy()
		end
		items = {}
		for i, option in ipairs(options) do
			local item = window:_text(list, nil, {
				Size = UDim2.new(1, -6, 0, 24), BackgroundTransparency = 0.7, LayoutOrder = i,
				BackgroundColor3 = Color3.new(0, 0, 0), Text = option, TextSize = 13, AutoButtonColor = false,
			}, "TextButton")
			corner(item, 5)
			item.MouseButton1Click:Connect(function()
				setOpen(false)
				control.Set(option)
			end)
			table.insert(items, item)
		end
		if open then setOpen(true) end
	end
	control.Refresh(options)
	window:_connect(head.MouseButton1Click, function() setOpen(not open) end)
	return control
end

function Tab:CreateInput(opts)
	local window = self.Window
	local row = self:_row()
	self:_name(row, opts.Name or "Input", 0.45)
	local box = window:_text(row, nil, {
		Position = UDim2.new(0.45, 0, 0, 5), Size = UDim2.new(0.55, -8, 0, 28),
		BackgroundTransparency = 0.6, BackgroundColor3 = Color3.new(0, 0, 0),
		PlaceholderText = opts.Placeholder or "...", Text = opts.Default or "",
		ClearTextOnFocus = false, TextSize = 13,
	}, "TextBox")
	corner(box, 6)
	window:_connect(box.FocusLost, function()
		if opts.Callback then task.spawn(opts.Callback, box.Text) end
	end)
	return {
		Get = function() return box.Text end,
		Set = function(v) box.Text = tostring(v) end,
	}
end

---------------------------------------------------------------- Abas
function Window:CreateTab(name, icon)
	local order = #self.Tabs + 1
	local button = make("TextButton", {
		Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 0.75,
	}, self.TabList)
	self:_paint(button, "BackgroundColor3", "Accent")
	corner(button)
	self:_hover(button)
	local indicator = make("Frame", { Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(4, 0), BorderSizePixel = 0 }, button)
	self:_paint(indicator, "BackgroundColor3", "Accent")
	corner(indicator, 2)

	icon = icon or "•"
	if tostring(icon):match("^rbxassetid://") then
		make("ImageLabel", { Image = icon, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(22, 22) }, button)
	else
		self:_text(button, nil, { Text = icon, TextSize = 18, Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(26, 36) })
	end
	self:_text(button, name, { Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -44, 1, 0) })

	local page = make("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), Visible = false,
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, self.Content)
	self:_paint(page, "ScrollBarImageColor3", "Accent")
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)

	local tab = setmetatable({ Window = self, Page = page, Button = button, Indicator = indicator }, Tab)
	table.insert(self.Tabs, tab)
	self:_connect(button.MouseButton1Click, function() self:SelectTab(tab) end)
	if not self.Active then self:SelectTab(tab) end
	return tab
end

function Window:SelectTab(tab)
	if self.Active == tab then return end
	if self.Active then
		self.Active.Page.Visible = false
		self.Active.Button.BackgroundTransparency = 0.75
		self:_tween(self.Active.Indicator, 0.2, { Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(4, 0) })
	end
	self.Active = tab
	tab.Button.BackgroundTransparency = 0.35
	self:_tween(tab.Indicator, 0.25, { Position = UDim2.new(0, 0, 0.5, -11), Size = UDim2.fromOffset(4, 22) })
	tab.Page.Position = UDim2.fromOffset(32, 8)
	tab.Page.Visible = true
	self:_tween(tab.Page, 0.3, { Position = UDim2.fromOffset(8, 8) })
end

---------------------------------------------------------------- Mostrar / fechar
function Window:SetVisible(state)
	self.Visible = state
	if state then
		self.Main.Visible = true
		self:_tween(self.OpenScale, 0.3, { Scale = self.BaseScale }, Enum.EasingStyle.Back)
	else
		self:_tween(self.OpenScale, 0.15, { Scale = 0 })
		task.delay(self.Settings.Animated and 0.15 or 0, function()
			if not self.Visible then self.Main.Visible = false end
		end)
	end
	self:_effects()
end

function Window:Unload()
	if self.Destroyed then return end
	self:_changed()
	self.Destroyed = true
	for _, c in ipairs(self.Connections) do c:Disconnect() end
	self.Blur:Destroy()
	self.Gui:Destroy()
	if Fonum.Current == self then Fonum.Current = nil end
end

---------------------------------------------------------------- Aba Settings
function Window:_buildSettings()
	local tab = self:CreateTab("Settings", "⚙")
	local function setting(method, key, name, opts)
		opts.Name, opts.Flag, opts.IsSetting = name, "_" .. key, true
		return tab[method](tab, opts)
	end
	local function refresh() self:_refresh() end

	setting("CreateDropdown", "Background", "Cor de fundo", { Options = namesOf(BG_COLORS), Default = self.Settings.Background, Callback = refresh })
	setting("CreateDropdown", "TextColor", "Cor das letras", { Options = namesOf(TEXT_COLORS), Default = self.Settings.TextColor, Callback = refresh })
	setting("CreateDropdown", "Accent", "Cor do tema", { Options = namesOf(ACCENTS), Default = self.Settings.Accent, Callback = refresh })
	setting("CreateDropdown", "Font", "Fonte", { Options = FONTS, Default = self.Settings.Font, Callback = refresh })
	setting("CreateDropdown", "Language", "Idioma", { Options = LANGS, Default = self.Settings.Language, Callback = refresh })
	setting("CreateToggle", "Notifications", "Notificação", { Default = self.Settings.Notifications })
	setting("CreateSlider", "NotifyTime", "Tempo de notificação", { Min = 1, Max = 15, Default = self.Settings.NotifyTime })
	setting("CreateDropdown", "NotifyMode", "Animação da notificação", { Options = { "Medium", "Hard", "Super" }, Default = self.Settings.NotifyMode })
	setting("CreateToggle", "Effects", "Efeitos da UI", { Default = self.Settings.Effects, Callback = refresh })
	setting("CreateToggle", "Animated", "Animações da UI", { Default = self.Settings.Animated })
end

---------------------------------------------------------------- Aba Config
function Window:_buildConfig()
	local tab = self:CreateTab("Config", "🔧")
	local function fail(reason) self:Notify(self:T("Erro"), self:T(reason)) end
	local function done(text) self:Notify(self:T("Pronto"), text) end

	local nameBox = tab:CreateInput({ Name = "Nome do config", Default = "untitled_config" })
	local format = ".txt"
	local saved

	local formatRow = tab:_row()
	tab:_name(formatRow, "Formato", 0.45)
	local formatButton = self:_text(formatRow, nil, {
		Position = UDim2.new(0.45, 0, 0, 5), Size = UDim2.new(0.55, -8, 0, 28), Text = format,
		BackgroundTransparency = 0.6, BackgroundColor3 = Color3.new(0, 0, 0), AutoButtonColor = false,
	}, "TextButton")
	corner(formatButton, 6)
	self:_hover(formatButton)
	self:_connect(formatButton.MouseButton1Click, function()
		format = format == ".txt" and ".lua" or ".txt"
		formatButton.Text = format
	end)

	local function reloadList()
		saved.Refresh(self:ListConfigs())
		saved.Set(self.Current)
	end

	tab:CreateButton({ Name = "Criar config", Callback = function()
		if not hasFiles then return fail("Sem funções de arquivo") end
		local base = nameBox.Get():gsub("%.txt$", ""):gsub("%.lua$", "")
		if base == "" or base == "_meta" or base:match("[/\\:*?\"<>|]") or base:match("%.%.") then
			return fail("Nome inválido")
		end
		local name = base .. format
		if isfile(self:_path(name)) then return fail("Esse config já existe") end
		if not self:_write(name) then return fail("Erro") end
		self.Current = name
		self:_saveMeta()
		reloadList()
		done(name)
	end })

	saved = tab:CreateDropdown({ Name = "Configs salvos", Flag = "_Selected", IsSetting = true,
		Options = self:ListConfigs(), Default = self.Current, Callback = function(name)
			if name ~= self.Current and name ~= "" then
				if self:LoadConfig(name) then done(name) end
			end
		end })

	tab:CreateButton({ Name = "Deletar config", Callback = function()
		local name = saved.Get()
		if not hasFiles or typeof(delfile) ~= "function" then return fail("Sem funções de arquivo") end
		if not name or name == "" or not isfile(self:_path(name)) then return fail("Nenhum config selecionado") end
		delfile(self:_path(name))
		self.Current = "untitled_config.txt"
		self:_saveMeta()
		reloadList()
		done(name)
	end })

	tab:CreateButton({ Name = "Atualizar config", Callback = function()
		if not hasFiles then return fail("Sem funções de arquivo") end
		local ok = self:LoadConfig(self.Current)
		reloadList()
		if ok then done(self.Current) else fail("Nenhum config selecionado") end
	end })

	tab:CreateToggle({ Name = "Salvar automático", Flag = "_AutoSave", IsSetting = true, Default = self.AutoSave,
		Callback = function(value)
			self.AutoSave = value
			self:_saveMeta()
			self:_changed()
		end })

	tab:CreateInfo("JobID", game.JobId ~= "" and game.JobId or "-")
	tab:CreateInfo("PlayerID", LocalPlayer.UserId)
	tab:CreateInfo("PlayerName", LocalPlayer.Name)
	tab:CreateInfo("DisplayName", LocalPlayer.DisplayName)
	tab:CreateInfo("GameID", game.GameId)
	tab:CreateInfo("PlaceID", game.PlaceId)
	local gameName = tab:CreateInfo("GameName", "...")
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
		if not self.Destroyed then gameName:Set(ok and info.Name or "-") end
	end)

	local count = tab:CreateInfo("Jogadores no servidor", "")
	local function updateCount(leaving)
		local total = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= leaving then total += 1 end
		end
		count:Set(total .. " / " .. Players.MaxPlayers)
	end
	updateCount()
	self:_connect(Players.PlayerAdded, function() updateCount() end)
	self:_connect(Players.PlayerRemoving, updateCount)

	local jobBox = tab:CreateInput({ Name = "Entrar no JobID", Placeholder = "JobID" })
	tab:CreateButton({ Name = "Entrar", Callback = function()
		local id = jobBox.Get():gsub("%s", "")
		if #id ~= 36 then return fail("ID inválido") end
		local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer) end)
		if not ok then self:Notify(self:T("Erro"), err) end
	end })

	local placeBox = tab:CreateInput({ Name = "Entrar no ID do jogo", Placeholder = "PlaceID" })
	tab:CreateButton({ Name = "Entrar", Callback = function()
		local id = tonumber((placeBox.Get():gsub("%s", "")))
		if not id or id <= 0 or id % 1 ~= 0 then return fail("ID inválido") end
		local ok, err = pcall(function() TeleportService:Teleport(id, LocalPlayer) end)
		if not ok then self:Notify(self:T("Erro"), err) end
	end })

	self:_connect(TeleportService.TeleportInitFailed, function(player, _, message)
		if player == LocalPlayer then self:Notify(self:T("Erro"), message) end
	end)

	tab:CreateButton({ Name = "Destruir UI", Callback = function() self:Unload() end })
end

---------------------------------------------------------------- CreateWindow
function Fonum:CreateWindow(opts)
	opts = opts or {}
	if Fonum.Current then Fonum.Current:Unload() end

	local self = setmetatable({
		Connections = {}, Painted = {}, Texts = {}, Labels = {}, Refreshers = {}, Shadows = {},
		Tabs = {}, Controls = {}, Flags = {}, Saved = {}, Colors = {},
		Loading = true, Visible = true, AutoSave = false, Current = "untitled_config.txt",
		Settings = {
			Background = "Grafite", TextColor = "Branco", Accent = "Laranja", Font = "GothamMedium",
			Language = "Português", Notifications = true, NotifyTime = 4, NotifyMode = "Medium",
			Effects = true, Animated = true,
		},
	}, Window)

	-- Lê o último config usado antes de montar a UI
	if hasFiles then
		pcall(function()
			if isfile(META) then
				local meta = HttpService:JSONDecode(readfile(META))
				self.AutoSave = meta.AutoSave == true
				self.Current = meta.Current or self.Current
			end
		end)
	end

	self.Colors.Bg = hexOf(BG_COLORS, self.Settings.Background)
	self.Colors.Text = hexOf(TEXT_COLORS, self.Settings.TextColor)
	self.Colors.Accent = hexOf(ACCENTS, self.Settings.Accent)

	self.Gui = make("ScreenGui", { Name = "FonumLib", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100 }, guiParent())
	self.Blur = make("BlurEffect", { Name = "FonumBlur", Size = 0 }, Lighting)

	local main = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(688, 558), BorderSizePixel = 0, BackgroundTransparency = 0.08,
	}, self.Gui)
	self.Main = main
	self:_paint(main, "BackgroundColor3", "Bg")
	corner(main, 12)
	local glow = shadow(main, 30, 0.35)
	if glow then
		self:_paint(glow, "Color", "Accent")
		table.insert(self.Shadows, glow)
	end

	-- Diminui em telas pequenas (celular)
	local camera = workspace.CurrentCamera
	local view = camera and camera.ViewportSize or Vector2.new(1280, 720)
	self.BaseScale = math.min(1, (view.X - 20) / 688, (view.Y - 40) / 558)
	self.OpenScale = make("UIScale", { Scale = 0 }, main)

	-- Título
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true }, main)
	self:_text(top, nil, { Text = "🪶", TextSize = 24, Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(32, 36) })
	self:_text(top, nil, {
		Text = opts.Title or "Fonum Lib", TextSize = 18, Position = UDim2.fromOffset(52, 8),
		Size = UDim2.fromOffset(142, 36), TextXAlignment = Enum.TextXAlignment.Left,
	})

	local function topButton(text, x, fn)
		local b = self:_text(top, nil, {
			Text = text, TextSize = 24, Position = UDim2.new(1, x, 0, 4), Size = UDim2.fromOffset(28, 28), AutoButtonColor = false,
		}, "TextButton")
		corner(b, 6)
		self:_hover(b)
		self:_connect(b.MouseButton1Click, fn)
	end

	-- Barra lateral, linha e conteúdo, como na imagem
	local side = make("Frame", { Position = UDim2.fromOffset(10, 58), Size = UDim2.new(0, 181, 1, -74), BackgroundTransparency = 0.92, BorderSizePixel = 0 }, main)
	self:_paint(side, "BackgroundColor3", "Text")
	corner(side, 10)
	self.TabList = make("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -16), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, side)
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, self.TabList)

	local divider = make("Frame", { Position = UDim2.fromOffset(199, 2), Size = UDim2.new(0, 2, 1, -4), BorderSizePixel = 0 }, main)
	self:_paint(divider, "BackgroundColor3", "Accent")

	self.Content = make("Frame", {
		Position = UDim2.fromOffset(211, 52), Size = UDim2.new(1, -221, 1, -62),
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0, ClipsDescendants = true,
	}, main)
	corner(self.Content, 12)

	local minimized = false
	topButton("−", -68, function()
		minimized = not minimized
		if minimized then
			side.Visible, self.Content.Visible, divider.Visible = false, false, false
			self:_tween(main, 0.25, { Size = UDim2.fromOffset(688, 52) })
		else
			self:_tween(main, 0.25, { Size = UDim2.fromOffset(688, 558) })
			side.Visible, self.Content.Visible, divider.Visible = true, true, true
		end
	end)
	topButton("×", -36, function() self:Unload() end)

	self.Toasts = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 280, 1, -32), BackgroundTransparency = 1 }, self.Gui)
	make("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, self.Toasts)

	-- Arrastar pela barra do título
	local dragging, dragStart, startPos = false, nil, nil
	self:_connect(top.InputBegan, function(input)
		if isPress(input) then
			dragging, dragStart, startPos = true, input.Position, main.Position
		end
	end)
	self:_connect(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	self:_connect(UserInputService.InputEnded, function(input)
		if isPress(input) then dragging = false end
	end)

	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightControl
	self:_connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == toggleKey then self:SetVisible(not self.Visible) end
	end)

	self:_buildSettings()
	self:_buildConfig()

	if self.AutoSave then self:LoadConfig(self.Current) end
	self.Loading = false
	self:_refresh()
	self:SetVisible(true)

	Fonum.Current = self
	if not hasFiles then self:Notify(self:T("Erro"), self:T("Sem funções de arquivo")) end
	return self
end

Fonum.CreatedWindow = Fonum.CreateWindow -- o nome que você escreveu também funciona

return Fonum