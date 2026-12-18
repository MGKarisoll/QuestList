-- QuestList localization.
--
-- English (enUS) is the base: any string missing from a translation falls
-- back to English. To add or fix a language, edit its table below; keys
-- must match the enUS table. Keep "|cffffffff...|r" color codes and "%s"
-- placeholders intact.
--
-- Quest, zone, objective and profession names are not translated here:
-- they come from the game in the client's language already.
local _, ns = ...

local translations = {}

translations.enUS = {
    TITLE = "Quests",
    COMPLETE = "Complete",
    COMBAT_BLOCKED = "can't do that during combat.",
    TIP_QUEST_OPEN = "|cffffffffClick|r to open in the quest log",
    TIP_QUEST_TRACK = "|cffffffffShift-click|r to track / untrack",
    TIP_MINIMAP_TOGGLE = "|cffffffffClick|r to show/hide the window",
    TIP_MINIMAP_DRAG = "|cffffffffDrag|r to move this button",
    RESET_DONE = "position and size reset.",
    TRACKER_HIDDEN = "default quest tracker hidden (QuestList replaces it).",
    TRACKER_RESTORED = "default quest tracker restored.",
    MINIMAP_HIDDEN = "minimap button hidden.",
    MINIMAP_SHOWN = "minimap button shown.",
    SETTINGS_TITLE = "QuestList Settings",
    OPT_SHOW_WINDOW = "Show quest list",
    OPT_REPLACE_TRACKER = "Replace the default quest tracker",
    OPT_SHOW_MINIMAP = "Show minimap button",
    OPT_SHOW_OBJECTIVES = "Show quest objectives",
    OPT_SHOW_LEVELS = "Show quest levels",
    OPT_TRACKED_ONLY = "Show only tracked quests",
    OPT_SORT_ZONES = "Sort zones: location, events, professions",
    OPT_LOCK_WINDOW = "Lock window position and size",
    BTN_RESET = "Reset position and size",
    TIP_MINIMAP_SETTINGS = "|cffffffffRight-click|r to open settings",
}

translations.ruRU = {
    TITLE = "Задания",
    COMPLETE = "Выполнено",
    COMBAT_BLOCKED = "нельзя сделать это в бою.",
    TIP_QUEST_OPEN = "|cffffffffЩелчок|r — открыть в журнале заданий",
    TIP_QUEST_TRACK = "|cffffffffShift-щелчок|r — отслеживать / не отслеживать",
    TIP_MINIMAP_TOGGLE = "|cffffffffЩелчок|r — показать/скрыть окно",
    TIP_MINIMAP_DRAG = "|cffffffffПеретащите|r, чтобы переместить кнопку",
    RESET_DONE = "положение и размер сброшены.",
    TRACKER_HIDDEN = "стандартный список заданий скрыт (его заменяет QuestList).",
    TRACKER_RESTORED = "стандартный список заданий восстановлен.",
    MINIMAP_HIDDEN = "кнопка у миникарты скрыта.",
    MINIMAP_SHOWN = "кнопка у миникарты показана.",
    SETTINGS_TITLE = "Настройки QuestList",
    OPT_SHOW_WINDOW = "Показывать список заданий",
    OPT_REPLACE_TRACKER = "Заменить стандартный список отслеживания",
    OPT_SHOW_MINIMAP = "Показывать кнопку у миникарты",
    OPT_SHOW_OBJECTIVES = "Показывать цели заданий",
    OPT_SHOW_LEVELS = "Показывать уровни заданий",
    OPT_TRACKED_ONLY = "Только отслеживаемые задания",
    OPT_SORT_ZONES = "Сортировать: местность, события, профессии",
    OPT_LOCK_WINDOW = "Закрепить положение и размер окна",
    BTN_RESET = "Сбросить положение и размер",
    TIP_MINIMAP_SETTINGS = "|cffffffffПравый щелчок|r — открыть настройки",
}

translations.deDE = {
    TITLE = "Quests",
    COMPLETE = "Abgeschlossen",
    COMBAT_BLOCKED = "das ist im Kampf nicht möglich.",
    TIP_QUEST_OPEN = "|cffffffffKlicken|r, um die Quest im Questlog zu öffnen",
    TIP_QUEST_TRACK = "|cffffffffShift-Klick|r zum Verfolgen / Nicht mehr verfolgen",
    TIP_MINIMAP_TOGGLE = "|cffffffffKlicken|r, um das Fenster ein-/auszublenden",
    TIP_MINIMAP_DRAG = "|cffffffffZiehen|r, um diese Schaltfläche zu verschieben",
    RESET_DONE = "Position und Größe zurückgesetzt.",
    TRACKER_HIDDEN = "Standard-Questverfolgung ausgeblendet (QuestList ersetzt sie).",
    TRACKER_RESTORED = "Standard-Questverfolgung wiederhergestellt.",
    MINIMAP_HIDDEN = "Minikarten-Schaltfläche ausgeblendet.",
    MINIMAP_SHOWN = "Minikarten-Schaltfläche eingeblendet.",
    SETTINGS_TITLE = "QuestList-Einstellungen",
    OPT_SHOW_WINDOW = "Questliste anzeigen",
    OPT_REPLACE_TRACKER = "Standard-Questverfolgung ersetzen",
    OPT_SHOW_MINIMAP = "Minikarten-Schaltfläche anzeigen",
    OPT_SHOW_OBJECTIVES = "Questziele anzeigen",
    OPT_SHOW_LEVELS = "Queststufen anzeigen",
    OPT_TRACKED_ONLY = "Nur verfolgte Quests anzeigen",
    OPT_SORT_ZONES = "Sortieren: Gebiet, Events, Berufe",
    OPT_LOCK_WINDOW = "Fensterposition und -größe sperren",
    BTN_RESET = "Position und Größe zurücksetzen",
    TIP_MINIMAP_SETTINGS = "|cffffffffRechtsklick|r öffnet die Einstellungen",
}

translations.frFR = {
    TITLE = "Quêtes",
    COMPLETE = "Terminée",
    COMBAT_BLOCKED = "impossible pendant un combat.",
    TIP_QUEST_OPEN = "|cffffffffClic|r pour ouvrir dans le journal de quêtes",
    TIP_QUEST_TRACK = "|cffffffffMaj-clic|r pour suivre / ne plus suivre",
    TIP_MINIMAP_TOGGLE = "|cffffffffClic|r pour afficher/masquer la fenêtre",
    TIP_MINIMAP_DRAG = "|cffffffffGlisser|r pour déplacer ce bouton",
    RESET_DONE = "position et taille réinitialisées.",
    TRACKER_HIDDEN = "suivi des quêtes par défaut masqué (remplacé par QuestList).",
    TRACKER_RESTORED = "suivi des quêtes par défaut restauré.",
    MINIMAP_HIDDEN = "bouton de la minicarte masqué.",
    MINIMAP_SHOWN = "bouton de la minicarte affiché.",
    SETTINGS_TITLE = "Options de QuestList",
    OPT_SHOW_WINDOW = "Afficher la liste des quêtes",
    OPT_REPLACE_TRACKER = "Remplacer le suivi des quêtes par défaut",
    OPT_SHOW_MINIMAP = "Afficher le bouton de la minicarte",
    OPT_SHOW_OBJECTIVES = "Afficher les objectifs des quêtes",
    OPT_SHOW_LEVELS = "Afficher le niveau des quêtes",
    OPT_TRACKED_ONLY = "Afficher uniquement les quêtes suivies",
    OPT_SORT_ZONES = "Trier : zone, événements, métiers",
    OPT_LOCK_WINDOW = "Verrouiller la position et la taille",
    BTN_RESET = "Réinitialiser la position et la taille",
    TIP_MINIMAP_SETTINGS = "|cffffffffClic droit|r pour ouvrir les options",
}

translations.esES = {
    TITLE = "Misiones",
    COMPLETE = "Completada",
    COMBAT_BLOCKED = "no se puede hacer durante el combate.",
    TIP_QUEST_OPEN = "|cffffffffClic|r para abrir en el registro de misiones",
    TIP_QUEST_TRACK = "|cffffffffMayús-clic|r para seguir / dejar de seguir",
    TIP_MINIMAP_TOGGLE = "|cffffffffClic|r para mostrar/ocultar la ventana",
    TIP_MINIMAP_DRAG = "|cffffffffArrastra|r para mover este botón",
    RESET_DONE = "posición y tamaño restablecidos.",
    TRACKER_HIDDEN = "seguimiento de misiones predeterminado oculto (QuestList lo reemplaza).",
    TRACKER_RESTORED = "seguimiento de misiones predeterminado restaurado.",
    MINIMAP_HIDDEN = "botón del minimapa oculto.",
    MINIMAP_SHOWN = "botón del minimapa visible.",
    SETTINGS_TITLE = "Opciones de QuestList",
    OPT_SHOW_WINDOW = "Mostrar la lista de misiones",
    OPT_REPLACE_TRACKER = "Sustituir el seguimiento de misiones predeterminado",
    OPT_SHOW_MINIMAP = "Mostrar el botón del minimapa",
    OPT_SHOW_OBJECTIVES = "Mostrar los objetivos de las misiones",
    OPT_SHOW_LEVELS = "Mostrar el nivel de las misiones",
    OPT_TRACKED_ONLY = "Mostrar solo misiones seguidas",
    OPT_SORT_ZONES = "Ordenar: zona, eventos, profesiones",
    OPT_LOCK_WINDOW = "Bloquear posición y tamaño de la ventana",
    BTN_RESET = "Restablecer posición y tamaño",
    TIP_MINIMAP_SETTINGS = "|cffffffffClic derecho|r para abrir las opciones",
}
translations.esMX = translations.esES

translations.ptBR = {
    TITLE = "Missões",
    COMPLETE = "Concluída",
    COMBAT_BLOCKED = "não é possível fazer isso em combate.",
    TIP_QUEST_OPEN = "|cffffffffClique|r para abrir no registro de missões",
    TIP_QUEST_TRACK = "|cffffffffShift-clique|r para rastrear / parar de rastrear",
    TIP_MINIMAP_TOGGLE = "|cffffffffClique|r para mostrar/ocultar a janela",
    TIP_MINIMAP_DRAG = "|cffffffffArraste|r para mover este botão",
    RESET_DONE = "posição e tamanho redefinidos.",
    TRACKER_HIDDEN = "rastreador de missões padrão oculto (substituído pelo QuestList).",
    TRACKER_RESTORED = "rastreador de missões padrão restaurado.",
    MINIMAP_HIDDEN = "botão do minimapa oculto.",
    MINIMAP_SHOWN = "botão do minimapa exibido.",
    SETTINGS_TITLE = "Configurações do QuestList",
    OPT_SHOW_WINDOW = "Mostrar a lista de missões",
    OPT_REPLACE_TRACKER = "Substituir o rastreador de missões padrão",
    OPT_SHOW_MINIMAP = "Mostrar o botão do minimapa",
    OPT_SHOW_OBJECTIVES = "Mostrar os objetivos das missões",
    OPT_SHOW_LEVELS = "Mostrar o nível das missões",
    OPT_TRACKED_ONLY = "Mostrar apenas missões rastreadas",
    OPT_SORT_ZONES = "Ordenar: região, eventos, profissões",
    OPT_LOCK_WINDOW = "Travar posição e tamanho da janela",
    BTN_RESET = "Redefinir posição e tamanho",
    TIP_MINIMAP_SETTINGS = "|cffffffffClique direito|r para abrir as configurações",
}

translations.itIT = {
    TITLE = "Missioni",
    COMPLETE = "Completata",
    COMBAT_BLOCKED = "impossibile durante il combattimento.",
    TIP_QUEST_OPEN = "|cffffffffClic|r per aprire nel registro delle missioni",
    TIP_QUEST_TRACK = "|cffffffffMaiusc-clic|r per seguire / non seguire",
    TIP_MINIMAP_TOGGLE = "|cffffffffClic|r per mostrare/nascondere la finestra",
    TIP_MINIMAP_DRAG = "|cffffffffTrascina|r per spostare questo pulsante",
    RESET_DONE = "posizione e dimensioni ripristinate.",
    TRACKER_HIDDEN = "tracciamento missioni predefinito nascosto (sostituito da QuestList).",
    TRACKER_RESTORED = "tracciamento missioni predefinito ripristinato.",
    MINIMAP_HIDDEN = "pulsante della minimappa nascosto.",
    MINIMAP_SHOWN = "pulsante della minimappa visibile.",
    SETTINGS_TITLE = "Impostazioni di QuestList",
    OPT_SHOW_WINDOW = "Mostra l'elenco delle missioni",
    OPT_REPLACE_TRACKER = "Sostituisci il tracciamento missioni predefinito",
    OPT_SHOW_MINIMAP = "Mostra il pulsante della minimappa",
    OPT_SHOW_OBJECTIVES = "Mostra gli obiettivi delle missioni",
    OPT_SHOW_LEVELS = "Mostra il livello delle missioni",
    OPT_TRACKED_ONLY = "Mostra solo le missioni seguite",
    OPT_SORT_ZONES = "Ordina: zona, eventi, professioni",
    OPT_LOCK_WINDOW = "Blocca posizione e dimensioni della finestra",
    BTN_RESET = "Ripristina posizione e dimensioni",
    TIP_MINIMAP_SETTINGS = "|cffffffffClic destro|r per aprire le impostazioni",
}

translations.koKR = {
    TITLE = "퀘스트",
    COMPLETE = "완료",
    COMBAT_BLOCKED = "전투 중에는 할 수 없습니다.",
    TIP_QUEST_OPEN = "|cffffffff클릭|r: 퀘스트 목록에서 열기",
    TIP_QUEST_TRACK = "|cffffffffShift-클릭|r: 추적 / 추적 해제",
    TIP_MINIMAP_TOGGLE = "|cffffffff클릭|r: 창 표시/숨기기",
    TIP_MINIMAP_DRAG = "|cffffffff드래그|r: 버튼 이동",
    RESET_DONE = "위치와 크기를 초기화했습니다.",
    TRACKER_HIDDEN = "기본 퀘스트 추적기를 숨겼습니다 (QuestList가 대체).",
    TRACKER_RESTORED = "기본 퀘스트 추적기를 복원했습니다.",
    MINIMAP_HIDDEN = "미니맵 버튼을 숨겼습니다.",
    MINIMAP_SHOWN = "미니맵 버튼을 표시합니다.",
    SETTINGS_TITLE = "QuestList 설정",
    OPT_SHOW_WINDOW = "퀘스트 목록 표시",
    OPT_REPLACE_TRACKER = "기본 퀘스트 추적기 대체",
    OPT_SHOW_MINIMAP = "미니맵 버튼 표시",
    OPT_SHOW_OBJECTIVES = "퀘스트 목표 표시",
    OPT_SHOW_LEVELS = "퀘스트 레벨 표시",
    OPT_TRACKED_ONLY = "추적 중인 퀘스트만 표시",
    OPT_SORT_ZONES = "정렬: 지역, 이벤트, 전문 기술",
    OPT_LOCK_WINDOW = "창 위치 및 크기 고정",
    BTN_RESET = "위치 및 크기 초기화",
    TIP_MINIMAP_SETTINGS = "|cffffffff오른쪽 클릭|r: 설정 열기",
}

translations.zhCN = {
    TITLE = "任务",
    COMPLETE = "已完成",
    COMBAT_BLOCKED = "战斗中无法进行此操作。",
    TIP_QUEST_OPEN = "|cffffffff点击|r：在任务日志中打开",
    TIP_QUEST_TRACK = "|cffffffffShift-点击|r：追踪 / 取消追踪",
    TIP_MINIMAP_TOGGLE = "|cffffffff点击|r：显示/隐藏窗口",
    TIP_MINIMAP_DRAG = "|cffffffff拖动|r：移动此按钮",
    RESET_DONE = "位置和大小已重置。",
    TRACKER_HIDDEN = "已隐藏默认任务追踪器（由 QuestList 替代）。",
    TRACKER_RESTORED = "已恢复默认任务追踪器。",
    MINIMAP_HIDDEN = "小地图按钮已隐藏。",
    MINIMAP_SHOWN = "小地图按钮已显示。",
    SETTINGS_TITLE = "QuestList 设置",
    OPT_SHOW_WINDOW = "显示任务列表",
    OPT_REPLACE_TRACKER = "替代默认任务追踪器",
    OPT_SHOW_MINIMAP = "显示小地图按钮",
    OPT_SHOW_OBJECTIVES = "显示任务目标",
    OPT_SHOW_LEVELS = "显示任务等级",
    OPT_TRACKED_ONLY = "仅显示已追踪的任务",
    OPT_SORT_ZONES = "排序：区域、活动、专业",
    OPT_LOCK_WINDOW = "锁定窗口位置和大小",
    BTN_RESET = "重置位置和大小",
    TIP_MINIMAP_SETTINGS = "|cffffffff右键点击|r：打开设置",
}

translations.zhTW = {
    TITLE = "任務",
    COMPLETE = "已完成",
    COMBAT_BLOCKED = "戰鬥中無法進行此操作。",
    TIP_QUEST_OPEN = "|cffffffff點擊|r：在任務日誌中開啟",
    TIP_QUEST_TRACK = "|cffffffffShift-點擊|r：追蹤 / 取消追蹤",
    TIP_MINIMAP_TOGGLE = "|cffffffff點擊|r：顯示/隱藏視窗",
    TIP_MINIMAP_DRAG = "|cffffffff拖曳|r：移動此按鈕",
    RESET_DONE = "位置和大小已重設。",
    TRACKER_HIDDEN = "已隱藏預設任務追蹤器（由 QuestList 取代）。",
    TRACKER_RESTORED = "已恢復預設任務追蹤器。",
    MINIMAP_HIDDEN = "小地圖按鈕已隱藏。",
    MINIMAP_SHOWN = "小地圖按鈕已顯示。",
    SETTINGS_TITLE = "QuestList 設定",
    OPT_SHOW_WINDOW = "顯示任務清單",
    OPT_REPLACE_TRACKER = "取代預設任務追蹤器",
    OPT_SHOW_MINIMAP = "顯示小地圖按鈕",
    OPT_SHOW_OBJECTIVES = "顯示任務目標",
    OPT_SHOW_LEVELS = "顯示任務等級",
    OPT_TRACKED_ONLY = "僅顯示已追蹤的任務",
    OPT_SORT_ZONES = "排序：區域、活動、專業",
    OPT_LOCK_WINDOW = "鎖定視窗位置和大小",
    BTN_RESET = "重設位置和大小",
    TIP_MINIMAP_SETTINGS = "|cffffffff右鍵點擊|r：開啟設定",
}

-- Build ns.L: English, overlaid with the client's language.
local L = {}
for key, text in pairs(translations.enUS) do L[key] = text end
local localeTable = translations[GetLocale()]
if localeTable and localeTable ~= translations.enUS then
    for key, text in pairs(localeTable) do L[key] = text end
end

-- A key with no English text is a typo in the code: show the key itself
-- rather than erroring, so it's easy to spot.
setmetatable(L, { __index = function(_, key) return key end })

ns.L = L
