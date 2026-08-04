# Godot UI Router
A web-style routing system for Godot UI. Instead of hardcoding scene paths on every button, pages emit small **payloads** (route ids). A central router resolves them from a route table and handles scene swapping, fallbacks, caching, and history.
Built as a demo "fake browser". The routing layer is meant to be reusable for menu-heavy games, tools, settings hubs, or any nested UI.
**Godot 4.7**
---
## The idea
Normally, a button knows exactly which scene to open. Here, a button only knows a short id like `cool_fact`. The page doesn't load scenes, doesn't reference the router, and doesn't care whether that route is cached, missing, or remapped.
**Pages send keywords, not scene paths.**
PayloadButton -> payload ("cool_fact") -> Router -> lookup in route table -> SceneFactory -> CacheManager -> cache or destroy previous page

## Status
Prototype / playground — not a polished addon yet.

---
## Features
- **Payload-based navigation** - pages emit route ids. The router resolves them from a route table
- **Graceful fallbacks** - unknown routes show a 404 page. Routes without a linked scene show a default fallback
- **Per-page cache policies** - each route controls what happens when you leave the page
- **State-preserving cache** - cached pages are restored (same node), not recreated
- **Page lifecycle control** - pages can request immediate or delayed self-destruction
- **Back / history stack** - browser-style navigation history
- **Nested routers**
## WIP
- **Route aliases** - multiple payload names can map to the same page
- **Path params / query strings** - pages can receive and use custom parameters
- **DI** - inject dependencies to pages
---
## Project structure
├── main.tscn # Demo shell (browser chrome + wiring)
├── page.gd # Base class for all pages
├── router/ │
├── router.gd # Payload → route resolution
│
├── route.gd # Route resource definition
│
├── routes.tres # ResourceGroup (loads all routes)
│
└── routes/ # Individual route resources (.tres)
├── engine/
│
├── page_manager.gd # CacheManager - scene swap + caching
│
├── scene_factory.gd # Opens scenes via cache manager
│
├── page_stacks.gd # History / back stack
│
└── payload_resolver.gd# Auto-wires new pages to router
├── pages/ # Page scenes (.tscn) ├── utils/
│
├── button_with_payload.gd # PayloadButton
│
└── visit_page.gd # Address bar visit button
└── addons/godot_resource_groups/ # Route table loading

---
## Quick start
1. Open the project in Godot 4.7
2. Run `main.tscn`
3. Click links on the home page, use the address bar, or press back
### Demo pages
| Route | What it demonstrates |
|---|---|
| `main` | Home page with links |
| `cool_fact` | Simple navigation |
| `dvd_godot` | Animated page |
| `cached_page` | `ALWAYS_KEEP` - timer keeps running while you navigate away |
| `progress_bar` | `KEEP_IF_PROCESSING` - cached while progress bar runs |
| `wrong_route` | Route exists but no scene → default fallback |
| `this_link_in_broken` | Unknown route → 404 fallback |
---
## Adding a new page
### 1. Create the page scene
Extend `Page` (`page.gd`) as the root script:
```gdscript
extends Page  # or class_name Page
```
Add child buttons with PayloadButton and set their payload export:

payload = &"my_new_page"
2. Create a route resource
Create router/routes/my_new_page.tres (Route resource):

id = my_new_page
scene = your page scene
cache_policy = pick a policy (see below)
3. Register the route
Add the new .tres path to router/routes.tres (ResourceGroup paths array).

4. Link to it
From any page, add a PayloadButton with payload = &"my_new_page". No router wiring needed - Page auto-connects child payload buttons, and PayloadResolver hooks new pages into the router.

Cache policies
Defined on each Route resource:

Policy	Behavior when leaving the page
ALWAYS_FREE
Destroy immediately
ALWAYS_KEEP
Once leave the page reparent to hidden cache host, restore same node on return.
call directly request_destory() or request_delayed_destory() to destroy the page.
KEEP_IF_PROCESSING
Keep while is_page_processing is true, destroy once processing ends
Marking a page as "processing"
# Start long-running work
start_processing()
# Work finished
finish_processing()
When processing ends, the page requests delayed destruction. If it's already cached, it gets freed immediately.

Manual destruction
request_destory()          # destroy now
request_delayed_destory()  # destroy when navigating away or when it's cached

```gdscript
Route resource
class_name Route extends Resource
@export var id: StringName
@export var scene: PackedScene
@export var deps: Array[StringName] = []      # planned: dependency injection
@export var aliases: Array[StringName] = []   # alternate payload names
@export var cache_policy: CachePolicy
```

## Dependencies
godot_resource_groups - loads route resources from a folder
