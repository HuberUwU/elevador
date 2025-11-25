-- =============================================================================
-- RageUI Framework
-- =============================================================================
-- Este script define un framework de UI llamado RageUI para crear menús
-- interactivos en el juego. Está diseñado para comunicarse con una NUI
-- (interfaz de usuario web) para renderizar los menús.
-- =============================================================================

-- Inicializa el objeto principal de RageUI.
-- Usamos un metatable con __index apuntando a sí mismo para permitir
-- que los métodos definidos en RageUI sean llamados en instancias de menú/ítem.
RageUI = {}
RageUI.__index = RageUI

-- Variables globales para gestionar el estado de los menús.
RageUI.CurrentMenu = nil
RageUI.OpenedMenus = {}


-- =============================================================================
-- Funciones de Ayuda (Helpers)
-- =============================================================================

---
-- Genera un Identificador Único Universal (UUID) v4.
-- Se utiliza para asignar una ID única a cada elemento del menú.
-- @return {string} Un string con formato UUID.
local function uuid()
    local template = 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'
    return string.gsub(template, '[xy]', function(c)
        local v = (c == 'x') and math.random(0, 15) or math.random(8, 11)
        return string.format('%x', v)
    end)
end

---
-- Añade un sistema básico de manejo de eventos a un objeto.
-- Permite registrar (`On`) y disparar (`Trigger`) eventos personalizados.
-- @param {table} object - La tabla a la que se añadirán los manejadores de eventos.
local function AddEventHandling(object)
    object._Events = {}

    ---
    -- Registra una función callback para un nombre de evento específico.
    -- @param {string} eventName - El nombre del evento.
    -- @param {function} callback - La función a ejecutar cuando el evento se dispare.
    function object:On(eventName, callback)
        if not self._Events[eventName] then
            self._Events[eventName] = {}
        end
        table.insert(self._Events[eventName], callback)
    end

    ---
    -- Dispara todos los callbacks registrados para un evento.
    -- @param {string} eventName - El nombre del evento a disparar.
    -- @param {...} ... - Argumentos adicionales para pasar a los callbacks.
    function object:Trigger(eventName, ...)
        if self._Events[eventName] then
            for _, callback in ipairs(self._Events[eventName]) do
                callback(...)
            end
        end
    end
end


-- =============================================================================
-- Constructores de Menú y Componentes
-- =============================================================================

---
-- Crea un nuevo objeto de menú.
-- @param {string} name - Identificador único para el menú.
-- @param {string} title - El título que se mostrará en la cabecera del menú.
-- @param {string} subtitle - El subtítulo o descripción debajo del título.
-- @param {table} [options={}] - Opciones adicionales para el menú.
-- @return {table} El objeto de menú creado.
function RageUI:Create(name, title, subtitle, options)
    local menu = {
        Name = name,
        Title = title,
        Subtitle = subtitle,
        Options = options or {},
        Items = {},
        _Visible = false
    }
    AddEventHandling(menu)
    return setmetatable(menu, RageUI)
end

---
-- Añade un botón a un menú.
-- @param {string} label - El texto que se muestra en el botón.
-- @param {string|nil} description - Texto de ayuda que aparece al seleccionar el botón.
-- @param {string|nil} rightLabel - Texto alineado a la derecha del botón.
-- @param {table|nil} options - Opciones adicionales.
-- @param {any|nil} background - Configuración del fondo del botón.
-- @return {table} El objeto de botón creado.
function RageUI:Button(label, description, rightLabel, options, background)
    local button = {
        type = "button",
        label = label,
        description = description,
        rightLabel = rightLabel,
        options = options,
        background = background,
        uuid = uuid()
    }
    AddEventHandling(button)
    table.insert(self.Items, button)
    return setmetatable(button, RageUI)
end

---
-- Añade una casilla de verificación (checkbox) a un menú.
-- @param {string} label - El texto que se muestra junto a la casilla.
-- @param {string|nil} description - Texto de ayuda.
-- @param {boolean} [checked=false] - El estado inicial de la casilla.
-- @param {table} [options={style="tick"}] - Opciones, como el estilo ('tick' o 'cross').
-- @return {table} El objeto de checkbox creado.
function RageUI:Checkbox(label, description, checked, options)
    local checkbox = {
        type = "checkbox",
        label = label,
        description = description,
        uuid = uuid(),
        options = {
            checked = checked or false,
            style = (options and options.style) or "tick"
        }
    }
    AddEventHandling(checkbox)
    table.insert(self.Items, checkbox)
    return setmetatable(checkbox, RageUI)
end

---
-- Añade un elemento de marcador de posición (placeholder) a un menú.
-- @param {string} label - El texto que se muestra.
-- @return {table} El objeto de placeholder creado.
function RageUI:Placeholder(label)
    local placeholder = {
        type = "placeholder",
        label = label,
        uuid = uuid(),
        _Events = {} -- Aunque no tiene eventos, mantiene la consistencia.
    }
    table.insert(self.Items, placeholder)
    return setmetatable(placeholder, RageUI)
end

---
-- Añade un control deslizante (slider) a un menú.
-- @param {string} label - El texto que se muestra para el slider.
-- @param {string|nil} description - Texto de ayuda.
-- @param {number} [min=0] - El valor mínimo del slider.
-- @param {number} [max=100] - El valor máximo del slider.
-- @param {number} [current=0] - El valor inicial del slider.
-- @return {table} El objeto de slider creado.
function RageUI:Slider(label, description, min, max, current)
    local slider = {
        type = "slider",
        label = label,
        description = description,
        uuid = uuid(),
        options = {
            min = min or 0,
            max = max or 100,
            current = current or 0
        }
    }
    AddEventHandling(slider)
    table.insert(self.Items, slider)
    return setmetatable(slider, RageUI)
end

---
-- Añade un elemento de selección (lista desplegable) a un menú.
-- @param {string} label - El texto que se muestra para el selector.
-- @param {string|nil} description - Texto de ayuda.
-- @param {table} [items={}] - Una tabla de opciones para seleccionar.
-- @param {number} [currentIndex=0] - El índice inicial del elemento seleccionado.
-- @return {table} El objeto de selector creado.
function RageUI:Select(label, description, items, currentIndex)
    local select = {
        type = "select",
        label = label,
        description = description,
        uuid = uuid(),
        options = {
            items = items or {},
            current = currentIndex or 0
        }
    }
    AddEventHandling(select)
    table.insert(self.Items, select)
    return setmetatable(select, RageUI)
end

-- ==== Instructional Buttons integrados ====
local _RUI_INST = { handle = 0, visible = false }

local function _instRequest(movie)
  local sc = RequestScaleformMovie(movie)
  while not HasScaleformMovieLoaded(sc) do Wait(0) end
  return sc
end

local function _instSet(sc, buttons)
  BeginScaleformMovieMethod(sc, "CLEAR_ALL"); EndScaleformMovieMethod()
  BeginScaleformMovieMethod(sc, "SET_CLEAR_SPACE"); ScaleformMovieMethodAddParamInt(200); EndScaleformMovieMethod()
  for i, b in ipairs(buttons) do
    BeginScaleformMovieMethod(sc, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(i - 1)
    PushScaleformMovieMethodParameterButtonName(GetControlInstructionalButton(2, b.control, true))
    PushScaleformMovieMethodParameterString(b.label or "")
    EndScaleformMovieMethod()
  end
  BeginScaleformMovieMethod(sc, "DRAW_INSTRUCTIONAL_BUTTONS"); ScaleformMovieMethodAddParamInt(-1); EndScaleformMovieMethod()
end

local function _instShow(buttons)
  if _RUI_INST.visible and _RUI_INST.handle ~= 0 then
    _instSet(_RUI_INST.handle, buttons); return
  end
  _RUI_INST.handle = _instRequest("INSTRUCTIONAL_BUTTONS")
  _instSet(_RUI_INST.handle, buttons or {})
  _RUI_INST.visible = true
  CreateThread(function()
    while _RUI_INST.visible do
      -- Dibuja por detrás del pause/NUI para no bloquear cierres
      SetScriptGfxDrawBehindPausemenu(true)
      DrawScaleformMovieFullscreen(_RUI_INST.handle, 255, 255, 255, 255, 0)
      Wait(0)
    end
  end)
end

local function _instHide()
  if not _RUI_INST.visible then return end
  _RUI_INST.visible = false
  if _RUI_INST.handle ~= 0 then
    SetScaleformMovieAsNoLongerNeeded(_RUI_INST.handle)
    _RUI_INST.handle = 0
  end
end

RageUI.Instructionals = { Show = _instShow, Hide = _instHide }

AddEventHandler('onResourceStop', function(res)
  if res == GetCurrentResourceName() then _instHide() end
end)

-- =============================================================================
-- Métodos de Control del Menú
-- =============================================================================

---
-- Obtiene el nombre del menú.
-- @return {string} El nombre del menú.
function RageUI:Name()
    return self.Name
end

---
-- Establece la visibilidad del menú, enviando un mensaje a la NUI.
-- @param {boolean} isVisible - True para mostrar el menú, false para ocultarlo.
function RageUI:Visible(isVisible)
    self._Visible = isVisible
    if isVisible then
        SendNUIMessage({
            action = "toggle",
            data = {
                component = "rageui",
                bool = true,
                data = {
                    name = self.Name,
                    title = self.Title,
                    subtitle = self.Subtitle,
                    maxItems = 12, -- Esto podría ser configurable
                    items = RageUI:SerializeItems(self.Items)
                }
            }
        })
        local buttons = self.instructionalButtons or {
            { control = 174, label = (Locale and (Locale["menu-back"] or Locale["rageui-back"])) or "Back"   },
            { control = 175, label = (Locale and (Locale["menu-select"] or Locale["rageui-select"])) or "Select" }
        }
        if self.showInstructionals ~= false then
            RageUI.Instructionals.Show(buttons)
        end
    else
        RageUI.Instructionals.Hide()
        SendNUIMessage({
            action = "toggle",
            data = {
                component = "rageui",
                bool = false
            }
        })
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end

---
-- Abre el menú, lo hace visible y le da el foco.
function RageUI:Open()
    local menuCount = #RageUI.OpenedMenus
    
    -- Si hay otros menús abiertos, envía un mensaje de actualización.
    -- Si no, el método Visible se encargará de mostrarlo.
    if menuCount > 0 then
        SendNUIMessage({
            action = "rageui:update",
            data = {
                name = self.Name,
                title = self.Title,
                subtitle = self.Subtitle,
                maxItems = 12,
                items = RageUI:SerializeItems(self.Items)
            }
        })
    else
        self:Visible(true)
    end

    table.insert(RageUI.OpenedMenus, self)
    SetNuiFocus(true, false)
    SetNuiFocusKeepInput(true)
    RageUI.CurrentMenu = self
    self:Trigger("visible", true)
end

---
-- Cierra el menú actual y vuelve al anterior en la pila, si existe.
function RageUI:Back()
    local openMenus = RageUI.OpenedMenus
    local menuCount = #openMenus

    if menuCount <= 1 then
        -- Si es el último menú, ciérralo todo.
        RageUI:Close()
    else
        table.remove(openMenus, menuCount)
        local previousMenu = openMenus[menuCount - 1]
        if previousMenu then
            -- Abre el menú anterior.
            previousMenu:Open()
        end
    end
end

---
-- Cierra todos los menús abiertos y quita el foco.
function RageUI:Close()
    if RageUI.CurrentMenu then
        RageUI.CurrentMenu:Trigger("visible", false)
        RageUI.CurrentMenu:Visible(false)
        RageUI.Instructionals.Hide()
    end
    RageUI.OpenedMenus = {}
    RageUI.CurrentMenu = nil
end


-- =============================================================================
-- Funciones de Utilidad Interna
-- =============================================================================

---
-- Serializa los ítems de un menú a un formato simple (tabla sin funciones)
-- para ser enviado de forma segura a la NUI a través de JSON.
-- @param {table} items - La lista de ítems del menú a serializar.
-- @return {table} Una nueva tabla con los ítems serializados.
function RageUI:SerializeItems(items)
    local serializedItems = {}
    for _, item in ipairs(items) do
        table.insert(serializedItems, {
            type = item.type,
            label = item.label,
            description = item.description,
            rightLabel = item.rightLabel,
            background = item.background,
            uuid = item.uuid,
            options = item.options
        })
    end
    return serializedItems
end


-- =============================================================================
-- Exportación
-- =============================================================================

-- Exporta el objeto RageUI para que otros recursos puedan utilizarlo.
exports("GetRageUI", function()
    return RageUI
end)