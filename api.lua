--[[ EqDB :: public API

  Everything another addon is allowed to ask of the database goes through this
  table. Reaching into EqUI.modules.itemdatabase works today and is nobody's
  contract; this is.

    EqDB.apiVersion                      1
    EqDB.IsReady()                       true once the database module is bound
    EqDB.ItemInfo(item)                  name, link, quality, texture, id
    EqDB.SearchItems(text [, filter])    rows { id, name, quality, providers }
    EqDB.SearchSources(text)             what an enemy or boss drops, by name
    EqDB.LootForUnit(unitId [, name])    source { name, items = { {id, chance} } }, state
    EqDB.LootForName(name)               the same, found by name
    EqDB.SourcesForItem(itemId)          who drops an item
    EqDB.IsRetiredDrop(itemId)           a mount: no pool lists these
    EqDB.IsMount(itemId)                 the same question, by its honest name
    EqDB.OpenLootFor(unitId, name)       open the browser on a creature's drop pool
    EqDB.OpenBrowser([source, name])     open the item browser
    EqDB.SearchFor(text)                 open the browser on a search

  Every call is safe before the database is up: a read answers nil (or an empty
  list) and an action answers false. `item` is an id, a "|Hitem:..|h" link or an
  exact item name.
]]--

EqDB = EqDB or {}
local API = EqDB

API.apiVersion = 1
API.version = "1.0.0"

local function module()
    local OB = EqUI
    local m = OB and OB.modules and OB.modules.itemdatabase
    if m and m.SearchItems then return m end
    return nil
end

-- the module, for callers that need more than the contract
function API.Module() return module() end

function API.IsReady()
    return module() ~= nil
end

local function toId(item)
    if type(item) == "number" then return item end
    if type(item) ~= "string" then return nil end

    local id
    local _, _, found = string.find(item, "item:(%d+)")
    if found then return tonumber(found) end

    id = tonumber(item)
    if id then return id end

    local m = module()
    if not m then return nil end

    local want = string.lower(item)
    local rows = m:SearchItems(item)
    for i = 1, table.getn(rows or {}) do
        if rows[i].name and string.lower(rows[i].name) == want then return rows[i].id end
    end
    return nil
end

function API.ItemInfo(item)
    local m = module()
    local id = toId(item)
    if not m or not id then return nil end
    local name, link, quality, texture = m:ItemInfo(id)
    return name, link, quality, texture, id
end

function API.SearchItems(text, filter)
    local m = module()
    if not m then return {} end
    return m:SearchItems(text, filter) or {}
end

function API.SearchSources(text)
    local m = module()
    if not m then return {} end
    return m:SearchBySource(text) or {}
end

function API.LootForUnit(unitId, name)
    local m = module()
    if not m then return nil end
    return m:GetSourceByUnitId(unitId, name)
end

function API.LootForName(name)
    local m = module()
    if not m then return nil end
    return m:GetSourceByName(name)
end

function API.SourcesForItem(itemId)
    local m = module()
    if not m then return {} end
    return m:GetItemSources(itemId) or {}
end

function API.IsRetiredDrop(itemId)
    local m = module()
    if m and m.IsRetiredDrop then return m.IsRetiredDrop(itemId) end
    return false
end

-- a mount item; no drop pool lists these
function API.IsMount(itemId)
    return API.IsRetiredDrop(itemId)
end

function API.OpenBrowser(source, name)
    local m = module()
    if not m then return false end
    return m:OpenBrowser(source, name) and true or false
end

function API.SearchFor(text)
    local m = module()
    if not m or type(m.SearchFor) ~= "function" then return false end
    return m:SearchFor(text) and true or false
end

-- A creature's whole drop pool, by id first and name second. Falls back to a
-- plain search when nothing is known about it, so the window is never empty.
function API.OpenLootFor(unitId, name)
    local m = module()
    if not m then return false end
    local source
    if unitId then source = m:GetSourceByUnitId(unitId, name) end
    if not source and name then source = m:GetSourceByName(name) end
    if source then return m:OpenBrowser(source, name) and true or false end
    if name and m.SearchFor then return m:SearchFor(name) and true or false end
    return m:OpenBrowser(nil, name) and true or false
end
